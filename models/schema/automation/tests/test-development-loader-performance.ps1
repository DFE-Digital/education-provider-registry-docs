# Compare real batch loaders in isolated schemas; all database writes roll back.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$SourceCsv,
    [string]$BaselineDirectory,
    [ValidateRange(100,60000)][int]$SampleSize=5000,
    [int]$Port=5433,[string]$Database='establishment',
    [string]$Psql='C:\Program Files\PostgreSQL\18\bin\psql.exe'
)
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot)
$work=Join-Path ([IO.Path]::GetTempPath()) ('epr-loader-check-'+[guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)
try {
    $data=Join-Path $work 'sample.csv'
    # A consistent input, independent of source CSV ordering, plus controlled failures.
    Import-Csv -LiteralPath $SourceCsv -Delimiter '|' | Sort-Object {[int]$_.urn} |
        Select-Object -First $SampleSize | ConvertTo-Csv -NoTypeInformation -Delimiter '|' |
        ForEach-Object {$_.Replace('"NULL"','NULL')} |
        Set-Content -LiteralPath $data -Encoding UTF8
    $ddl=[IO.File]::ReadAllText((Join-Path $root 'establishment/establishment-schema.sql'))
    $ddl=[regex]::Replace($ddl,'(?m)^BEGIN;\s*$|^COMMIT;\s*$','')
    $referenceTables=@('academy_route','establishment_type_category','establishment_type',
        'education_phase','further_education_type','section_41_approval_status','gender_of_entry_type',
        'religious_character','religious_ethos','diocese','admissions_policy','boarding_provision',
        'nursery_provision','sixth_form_provision','specialist_provision_type','local_authority_jurisdiction',
        'gss_local_authority_code','local_authority_area','government_office_region',
        'district_administrative','administrative_ward','parliamentary_constituency','lsoa','msoa',
        'urban_rural','establishment_status','reason_establishment_opened','reason_establishment_closed')
    $variants=@('current')
    if($BaselineDirectory){$variants=@('baseline','current')}
    $sql="BEGIN;`nCREATE TEMP TABLE loader_results(variant text,elapsed_seconds numeric,summary jsonb);`n"
    foreach($variant in $variants){
        $domain='epr_loader_'+[guid]::NewGuid().ToString('N')
        $evidence=$domain+'_evidence'
        $run=[guid]::NewGuid()
        if($variant -eq 'baseline'){
            $prepare=[IO.File]::ReadAllText((Join-Path $BaselineDirectory 'loader-baseline-prepare.sql'))
            $batch=[IO.File]::ReadAllText((Join-Path $BaselineDirectory 'loader-baseline-batch.sql'))
            $runner=[IO.File]::ReadAllText((Join-Path $BaselineDirectory 'loader-baseline-runner.sql'))
        }else{
            $prepare=[IO.File]::ReadAllText((Join-Path $root 'migration/prepare-development-establishments.sql'))
            $batch=[IO.File]::ReadAllText((Join-Path $root 'migration/apply-development-establishment-batch.sql'))
            $runner=[IO.File]::ReadAllText((Join-Path $root 'migration/load-development-establishment-seed.sql'))
        }
        $setup=$ddl.Replace('CREATE SCHEMA establishment;',"CREATE SCHEMA $domain;").Replace('establishment.',"$domain.")
        foreach($table in $referenceTables){$setup+="`nINSERT INTO $domain.$table SELECT * FROM establishment.$table;"}
        $setup+=@"

CREATE SCHEMA $evidence;
CREATE TABLE $evidence.migration_run (LIKE migration.migration_run INCLUDING ALL);
CREATE TABLE $evidence.establishment_load_error (LIKE migration.establishment_load_error INCLUDING ALL);
INSERT INTO $evidence.migration_run SELECT * FROM migration.migration_run WHERE run_type='reference-data' AND status='completed';
INSERT INTO $evidence.migration_run(migration_run_id,run_type,source_system) VALUES('$run','loader-test','controlled');
"@
        $prepare=$prepare.Replace('__FIXTURE_PATH__',$data.Replace('\','/').Replace("'","''")).Replace('establishment.',"$domain.").Replace('migration.',"$evidence.")
        # Establish a known-good control using the first successfully loaded source URN.
        $controls=@'
CREATE TEMP TABLE loader_template AS
SELECT s.* FROM establishment_seed_stage s JOIN establishment.establishment e ON e.urn=s.urn
ORDER BY s.urn LIMIT 1;
DO $$ BEGIN IF NOT EXISTS(SELECT 1 FROM loader_template) THEN RAISE EXCEPTION 'No loaded source row available for controls'; END IF; END $$;
INSERT INTO establishment_seed_stage SELECT * FROM loader_template;
'@
        # Reuse the row shape without repeating its many columns.
        $controls=$controls.Replace('INSERT INTO establishment_seed_stage SELECT * FROM loader_template;',@'
DO $$
DECLARE n integer;
BEGIN
 FOR n IN 900001..900006 LOOP
  INSERT INTO establishment_seed_stage SELECT (jsonb_populate_record(NULL::establishment_seed_stage,to_jsonb(t)||jsonb_build_object('urn',n))).* FROM loader_template t;
 END LOOP;
END $$;
UPDATE establishment_seed_stage SET source_admissions_policy_code='__missing__' WHERE urn=900001;
UPDATE establishment_seed_stage SET government_office_region_code='__missing__' WHERE urn=900002;
UPDATE establishment_seed_stage SET open_date='2020-01-02',close_date='2020-01-01' WHERE urn=900003;
UPDATE establishment_seed_stage SET lower_statutory_age='not-an-integer' WHERE urn=900004;
UPDATE establishment_seed_stage SET local_authority_code='0',government_office_region_code='0',district_administrative_code='0',administrative_ward_code='0',parliamentary_constituency_code='0',lsoa_code='0',msoa_code='0',urban_rural_code='0' WHERE urn=900005;
UPDATE establishment_seed_stage SET source_admissions_policy_code='0',admissions_policy_id='999999' WHERE urn=900006;
ANALYZE establishment_seed_stage;
'@)
        $runner=$runner.Replace('__BATCH_SIZE__','1000').Replace('__RUN_ID__',"$run").Replace('__KNOWN_BAD_COUNT__','0').Replace('__CANDIDATES__',"$($SampleSize+6)").Replace('__LOAD_SQL__',$batch.Replace("'","''"))
        $runner=[regex]::Replace($runner,'(?m)^\s*COMMIT;\s*$','')
        $runner=$runner.Replace('establishment.',"$domain.").Replace('migration.',"$evidence.")
        $snapshot=@"
DO `$check`$
BEGIN
 IF (SELECT count(*) FROM $evidence.establishment_load_error WHERE urn BETWEEN 900001 AND 900004)<>4 THEN RAISE EXCEPTION 'Controls were not rejected'; END IF;
 IF EXISTS(SELECT 1 FROM $domain.establishment WHERE urn BETWEEN 900001 AND 900004) THEN RAISE EXCEPTION 'Rejected control left a partial establishment'; END IF;
 IF EXISTS(SELECT 1 FROM $domain.establishment_geography g JOIN $domain.establishment e USING(establishment_id) WHERE e.urn=900005) THEN RAISE EXCEPTION 'Zero geography codes created a relationship'; END IF;
 IF NOT EXISTS(SELECT 1 FROM $domain.education_admissions_and_provision a JOIN $domain.establishment e USING(establishment_id) WHERE e.urn=900006 AND a.admissions_policy_id IS NULL) THEN RAISE EXCEPTION 'Excluded reference was not null; integer hint became authoritative'; END IF;
END `$check`$;
CREATE TEMP TABLE loader_snapshot(urn integer,part text,payload jsonb);
"@
        $parts=@(
            @('establishment','e','',@('establishment_id')),
            @('establishment_geography','g','',@('establishment_geography_id','establishment_id')),
            @('establishment_contact','g','',@('establishment_contact_id','establishment_id')),
            @('establishment_lifecycle','g','',@('establishment_lifecycle_id','establishment_id')),
            @('capacity_and_pupil_measures','g','',@('capacity_and_pupil_measures_id','establishment_id')),
            @('education_admissions_and_provision','g','',@('education_admissions_and_provision_id','establishment_id')),
            @('specialist_provision','g','',@('specialist_provision_id','establishment_id')),
            @('statutory_age_range','g','JOIN __DOMAIN__.education_admissions_and_provision p ON p.education_admissions_and_provision_id=g.education_admissions_and_provision_id',@('statutory_age_range_id','education_admissions_and_provision_id')),
            @('resourced_provision','g','JOIN __DOMAIN__.specialist_provision p ON p.specialist_provision_id=g.specialist_provision_id',@('resourced_provision_id','specialist_provision_id')),
            @('sen_unit_provision','g','JOIN __DOMAIN__.specialist_provision p ON p.specialist_provision_id=g.specialist_provision_id',@('sen_unit_provision_id','specialist_provision_id')),
            @('site','g','JOIN __DOMAIN__.establishment_to_site p ON p.site_id=g.site_id',@('site_id','address_id')),
            @('address','g','JOIN __DOMAIN__.site s ON s.address_id=g.address_id JOIN __DOMAIN__.establishment_to_site p ON p.site_id=s.site_id',@('address_id'))
        )
        foreach($part in $parts){
            $table,$alias,$join,$remove=$part
            $payload="to_jsonb($alias)"+(@($remove)|ForEach-Object {"-'$_'"}) -join ''
            if($table -eq 'establishment'){$from="$domain.establishment e"}
            elseif($join){$from="$domain.$table g $($join.Replace('__DOMAIN__',$domain)) JOIN $domain.establishment e ON e.establishment_id=p.establishment_id"}
            else{$from="$domain.$table g JOIN $domain.establishment e USING(establishment_id)"}
            $snapshot+="`nINSERT INTO loader_snapshot SELECT e.urn,'$table',$payload FROM $from;"
        }
        $snapshot+=@"

INSERT INTO loader_results SELECT '$variant',extract(epoch FROM clock_timestamp()-started),jsonb_build_object(
 'rows',(SELECT jsonb_agg(to_jsonb(s) ORDER BY urn,part) FROM loader_snapshot s),
 'errors',(SELECT jsonb_agg(jsonb_build_object('urn',urn,'state',sqlstate,'message',replace(error_message,'$domain','establishment')) ORDER BY urn) FROM $evidence.establishment_load_error)) FROM loader_clock;
DROP TABLE loader_clock,loader_snapshot,loader_template,source_main_site_fixture,source_establishment_fixture,establishment_seed_stage,imported_reference_mapping;
DROP TABLE IF EXISTS establishment_reference_cache,source_geography_fixture,source_establishment_identity;
DROP FUNCTION pg_temp.load_development_establishments(integer[],uuid,text);
DROP FUNCTION pg_temp.reject_failed_establishment_check(integer[],uuid,text,text,text,text,text);
"@
        $sql+=$setup+"`nCREATE TEMP TABLE loader_clock AS SELECT clock_timestamp() AS started;`n"+$prepare+"`n"+$controls+"`n"+$runner+"`n"+$snapshot+"`n"
    }
    $sql+=@'
DO $$ BEGIN
 IF (SELECT count(*) FROM loader_results)=2 AND (SELECT summary FROM loader_results WHERE variant='baseline') IS DISTINCT FROM (SELECT summary FROM loader_results WHERE variant='current') THEN RAISE EXCEPTION 'Baseline and optimised data/rejections differ'; END IF;
END $$;
SELECT variant,round(elapsed_seconds,3) AS seconds,jsonb_array_length(summary->'rows') AS compared_rows,jsonb_array_length(summary->'errors') AS rejections FROM loader_results;
SELECT 'PASS: real loader, reference exclusions, missing references/geography, constraint/cast failures and zero geography; all writes roll back' AS result;
ROLLBACK;
'@
    $file=Join-Path $work 'check.sql'
    [IO.File]::WriteAllText($file,$sql,[Text.UTF8Encoding]::new($false))
    & $Psql -X -w -q -h 127.0.0.1 -p $Port -U postgres -d $Database -v ON_ERROR_STOP=1 -f $file
    if($LASTEXITCODE -ne 0){throw 'Development loader comparison failed'}
}finally{
    Get-ChildItem -LiteralPath $work -File | ForEach-Object {Remove-Item -LiteralPath $_.FullName}
    Remove-Item -LiteralPath $work
}
