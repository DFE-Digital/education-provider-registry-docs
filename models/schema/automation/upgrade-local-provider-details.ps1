<# Add and populate proprietor references and special pupil counts without a full rebuild. #>
[CmdletBinding()]
param([int]$PublisherPort=5434,[int]$ReadPort=5432,[securestring]$SqlPassword)
$ErrorActionPreference='Stop'
if($PublisherPort -eq $ReadPort){throw 'Publisher and read instance must use different ports.'}
Import-Module (Join-Path $PSScriptRoot 'EprLocalAutomation/EprLocalAutomation.psm1') -Force
$schemaRoot=Split-Path $PSScriptRoot
$pgBin='C:\Program Files\PostgreSQL\18\bin'
function Invoke-UpgradeSql {
    param([int]$Port,[string]$Database,[string]$Sql)
    $previous=$ErrorActionPreference
    try {
        $ErrorActionPreference='Continue'
        $output=@($Sql | & (Join-Path $pgBin 'psql.exe') -X -w -qAt -h 127.0.0.1 -p $Port -U postgres -d $Database -v ON_ERROR_STOP=1 2>&1)
        $code=$LASTEXITCODE
    } finally {$ErrorActionPreference=$previous}
    if($code -ne 0){throw ($output -join "`n")}
    return ($output -join "`n").Trim()
}
$source=New-BauSource -SqlPassword $SqlPassword
$target=New-PostgresTarget -Port $PublisherPort -Database education_provider
$subscriptionPort=Invoke-UpgradeSql $ReadPort read_projection "SELECT substring(subconninfo from 'port=[0-9]+') FROM pg_subscription WHERE subname='education_provider_subscription' AND subenabled;"
if($subscriptionPort -ne "port=$PublisherPort"){throw 'Active Education Provider subscription must already point to the selected publisher.'}
$schema=[IO.File]::ReadAllText((Join-Path $schemaRoot 'education-provider/education-provider-schema.sql'))
$table=[regex]::Match($schema,'CREATE TABLE education_provider\.provider_proprietor_reference \([\s\S]*?\r?\n\);')
if(-not $table.Success){throw 'Proprietor reference table definition not found.'}
$ddl=@'
BEGIN;
SET lock_timeout='10s';
ALTER TABLE education_provider.capacity_and_pupil_measures
 ADD COLUMN IF NOT EXISTS special_pupils_with_statement_or_ehc_plan integer CHECK(special_pupils_with_statement_or_ehc_plan>=0),
 ADD COLUMN IF NOT EXISTS special_pupils_without_statement_or_ehc_plan integer CHECK(special_pupils_without_statement_or_ehc_plan>=0),
 ADD COLUMN IF NOT EXISTS special_pupil_census_date date;
DO $$ DECLARE c record; BEGIN
 FOR c IN SELECT conname FROM pg_constraint WHERE conrelid='education_provider.capacity_and_pupil_measures'::regclass
 AND contype='c' AND pg_get_constraintdef(oid) LIKE '%school_capacity IS NOT NULL%'
 AND pg_get_constraintdef(oid) NOT LIKE '%special_pupils_with_statement_or_ehc_plan%' LOOP
   EXECUTE format('ALTER TABLE education_provider.capacity_and_pupil_measures DROP CONSTRAINT %I',c.conname);
 END LOOP;
 IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='education_provider.capacity_and_pupil_measures'::regclass
 AND contype='c' AND pg_get_constraintdef(oid) LIKE '%school_capacity IS NOT NULL%'
 AND pg_get_constraintdef(oid) LIKE '%special_pupils_with_statement_or_ehc_plan%') THEN
   ALTER TABLE education_provider.capacity_and_pupil_measures ADD CONSTRAINT capacity_and_pupil_measures_any_count
   CHECK(school_capacity IS NOT NULL OR pupil_count IS NOT NULL OR free_school_meal_measure IS NOT NULL
    OR special_pupils_with_statement_or_ehc_plan IS NOT NULL OR special_pupils_without_statement_or_ehc_plan IS NOT NULL);
 END IF;
END $$;
'@
$ddl+="`n"+$table.Value.Replace('CREATE TABLE ','CREATE TABLE IF NOT EXISTS ')+"`nCOMMIT;"
# Subscriber-first changes keep existing logical replication compatible.
Invoke-UpgradeSql $ReadPort read_projection $ddl | Out-Null
Invoke-UpgradeSql $PublisherPort education_provider $ddl | Out-Null
Invoke-UpgradeSql $ReadPort read_projection 'GRANT SELECT ON education_provider.provider_proprietor_reference TO epr_proof_reader;' | Out-Null
Invoke-UpgradeSql $PublisherPort education_provider 'GRANT SELECT ON education_provider.provider_proprietor_reference TO epr_proof_education_provider_repl;' | Out-Null
$workspace=New-RunWorkspace
try {
    Import-SpecialPupilCounts -Source $source -Target $target -WorkingDirectory $workspace
    Import-ProviderProprietorReferences -Source $source -Target $target -WorkingDirectory $workspace
} finally {Remove-RunWorkspace -Path $workspace}
Invoke-UpgradeSql $ReadPort read_projection 'ALTER SUBSCRIPTION education_provider_subscription REFRESH PUBLICATION WITH(copy_data=true);' | Out-Null
$digest=@'
SELECT md5(coalesce(string_agg(row_value,E'\n' ORDER BY row_value COLLATE "C"),'')) FROM (
 SELECT to_jsonb(r)::text AS row_value FROM education_provider.provider_proprietor_reference r
 UNION ALL
 SELECT jsonb_build_array(provider_id,special_pupils_with_statement_or_ehc_plan,special_pupils_without_statement_or_ehc_plan,special_pupil_census_date)::text
 FROM education_provider.capacity_and_pupil_measures
) rows;
'@
$expected=Invoke-UpgradeSql $PublisherPort education_provider $digest
$deadline=[DateTime]::UtcNow.AddSeconds(60)
do {
    if((Invoke-UpgradeSql $ReadPort read_projection $digest) -eq $expected){
        Write-Host 'PASS: proprietor names and special pupil counts match the read replica. No full rebuild required.'
        return
    }
    Start-Sleep -Milliseconds 500
}while([DateTime]::UtcNow -lt $deadline)
throw 'Replication has not reconciled the details upgrade within 60 seconds.'
