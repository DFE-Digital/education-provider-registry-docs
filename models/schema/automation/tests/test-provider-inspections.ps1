[CmdletBinding()]
param(
    [string]$PsqlPath='C:\Program Files\PostgreSQL\18\bin\psql.exe',
    [int]$PostgresPort=5432,
    [switch]$UseLocalBau
)
$ErrorActionPreference='Stop'
$schemaRoot=Split-Path (Split-Path $PSScriptRoot)
$database='epr_inspection_test_'+[guid]::NewGuid().ToString('N')
$working=Join-Path ([IO.Path]::GetTempPath()) $database
[void][IO.Directory]::CreateDirectory($working)
$created=$false
function Invoke-TestSql {
    param([string]$Sql,[string]$File,[switch]$Admin,[switch]$ExpectFailure)
    $arguments=@('-h','127.0.0.1','-p',"$PostgresPort",'-U','postgres','-w','-X','-qAt','-v','ON_ERROR_STOP=1','-d',$(if($Admin){'postgres'}else{$database}))
    if($File){$arguments+=@('-f',$File)}else{$arguments+=@('-c',$Sql)}
    $previous=$ErrorActionPreference
    try { $ErrorActionPreference='Continue'; $result=& $PsqlPath @arguments 2>&1; $code=$LASTEXITCODE }
    finally { $ErrorActionPreference=$previous }
    if($ExpectFailure){if($code -eq 0){throw 'Expected SQL rejection.'};return}
    if($code -ne 0){throw ($result -join "`n")}
    return ($result -join "`n").Trim()
}
function Assert-Sql {
    param([string]$Sql,[string]$Expected,[string]$Description)
    $actual=Invoke-TestSql -Sql $Sql
    if($actual -ne $Expected){throw "$Description - expected '$Expected', got '$actual'"}
    Write-Host "PASS: $Description"
}
$reference=@'
category|source_code|name|archived
Overseas|00|Not applicable|NULL
Overseas|01|Independent Schools Inspectorate|NULL
Overseas|02|Penta International|NULL
Overseas|03|Education Development Trust|NULL
Overseas|04|Cambridge Education|NULL
Overseas|05|G2G Education Ltd|NULL
Overseas|06|Tribal Education Ltd|NULL
Overseas|07|School Inspection Service|NULL
Overseas|99|Unknown|NULL
Independent|0|Not applicable|NULL
Independent|1|Ofsted|NULL
Independent|2|ISI|NULL
Independent|3|SIS|NULL
Independent|4|Unknown|NULL
Independent|5|Bridge Schools' Inspectorate|NULL
'@
$inspection=@'
urn|provider_type_code|category|source_code|report_url|last_inspection_visit_date|next_inspection_visit_date
900001|37|Overseas|03|https://example.test/report.pdf|2024-10-17|NULL
900002|11|Independent|2|NULL|NULL|NULL
900003|37|Overseas|99|https://example.test/unknown-inspectorate.pdf|NULL|NULL
900004|37|Overseas|00|NULL|NULL|NULL
900005|11|Independent|4|NULL|NULL|NULL
900006|37|Overseas|01|NULL|NULL|NULL
'@
function Invoke-InspectionFixture {
    param([string]$Records=$inspection,[string]$References=$reference,[switch]$ExpectFailure)
    $referencePath=Join-Path $working 'inspectorates.csv'
    $recordsPath=Join-Path $working 'inspections.csv'
    [IO.File]::WriteAllText($referencePath,$References+"`n",[Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($recordsPath,$Records+"`n",[Text.UTF8Encoding]::new($false))
    $load=[IO.File]::ReadAllText((Join-Path $schemaRoot 'education-provider/load/load-provider-inspections.sql'))
    $load=$load.Replace('__REFERENCE_PATH__',$referencePath.Replace('\','/').Replace("'","''")).Replace('__FIXTURE_PATH__',$recordsPath.Replace('\','/').Replace("'","''"))
    $loadPath=Join-Path $working 'load-inspections.sql'
    [IO.File]::WriteAllText($loadPath,$load,[Text.UTF8Encoding]::new($false))
    Invoke-TestSql -File $loadPath -ExpectFailure:$ExpectFailure | Out-Null
}
try {
    Invoke-TestSql -Admin -Sql "CREATE DATABASE $database" | Out-Null
    $created=$true
    Invoke-TestSql -File (Join-Path $schemaRoot 'education-provider/education-provider-schema.sql') | Out-Null
    Invoke-TestSql -File (Join-Path $schemaRoot 'seed/seed-target-reference-data.sql') | Out-Null
    # Resolve by code even when category IDs differ from an initial seed.
    Invoke-TestSql -Sql 'UPDATE education_provider.inspectorate_category SET inspectorate_category_id=inspectorate_category_id+100;' | Out-Null
    Invoke-TestSql -File (Join-Path $schemaRoot 'seed/seed-target-reference-data.sql') | Out-Null
    Invoke-TestSql -Sql @'
INSERT INTO education_provider.provider_type_category(code,name) VALUES (7,'Other types'),(3,'Independent schools');
INSERT INTO education_provider.provider_type(code,name,provider_type_category_id)
SELECT v.code,v.name,c.provider_type_category_id
FROM (VALUES ('37','British schools overseas',7),('11','Other independent school',3),('01','Community school',7)) v(code,name,category)
JOIN education_provider.provider_type_category c ON c.code=v.category;
INSERT INTO education_provider.provider(urn,name,provider_type_id)
SELECT v.urn,v.name,t.provider_type_id FROM (VALUES
 (900001,'Overseas report','37'),(900002,'Independent inspectorate','11'),
 (900003,'Report without inspectorate','37'),(900004,'Not applicable','37'),
 (900005,'Unknown','11'),(900006,'Cross-category code','37'),
 (130892,'Dubai British School','37')) v(urn,name,code)
JOIN education_provider.provider_type t ON t.code=v.code;
'@ | Out-Null
    Invoke-InspectionFixture
    Assert-Sql 'SELECT count(*) FROM education_provider.inspectorate' '11' 'Complete dictionaries; absence values excluded'
    Assert-Sql 'SELECT count(*) FROM education_provider.provider_inspection' '4' 'Only meaningful inspection rows retained'
    Assert-Sql 'SELECT count(*) FROM education_provider.inspectorate_category' '2' 'Both inspectorate categories are normalized reference rows'
    Assert-Sql 'SELECT min(inspectorate_category_id) FROM education_provider.inspectorate_category' '101' 'Category replay preserves existing IDs; migration resolves categories by code'
    Assert-Sql "SELECT count(*) FROM information_schema.columns WHERE table_schema='education_provider' AND table_name='inspectorate' AND column_name='category'" '0' 'Inspectorate has no duplicated category text'
    Assert-Sql "SELECT i.name||'|'||c.name||'|'||i.source_code FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) JOIN education_provider.inspectorate i USING(inspectorate_id) JOIN education_provider.inspectorate_category c USING(inspectorate_category_id) WHERE p.urn=900006" 'Independent Schools Inspectorate|Overseas|01' 'Category relationship and leading-zero source code preserved'
    $repoRoot=Split-Path (Split-Path $schemaRoot)
    $queryFile=Join-Path $repoRoot 'prototypes/model-validation-app/Records/RecordQueries.cs'
    $querySource=[IO.File]::ReadAllText($queryFile)
    $queryMatch=[regex]::Match($querySource,'ProviderSql = """\r?\n(?<sql>[\s\S]*?)""";')
    if(-not $queryMatch.Success){throw 'Prototype provider SQL not found'}
    $prototypeQuery=$queryMatch.Groups['sql'].Value
    Assert-Sql ("SET search_path TO education_provider,public; SELECT inspectorate,inspectorate_category FROM ("+$prototypeQuery+" WHERE e.urn=900006) record;") 'Independent Schools Inspectorate|Overseas' 'Prototype record query reads the normalized category label'
    Assert-Sql "SELECT (inspectorate_id IS NULL)::text FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=900003" 'true' 'Unknown inspectorate does not discard a report'
    Assert-Sql "SELECT last_inspection_visit_date||'|'||(next_inspection_visit_date IS NULL)::text FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=900001" '2024-10-17|true' 'Dates preserved without inventing a next visit'
    Invoke-TestSql -Sql 'CREATE TABLE public.original_inspections AS SELECT provider_inspection_id,provider_id FROM education_provider.provider_inspection; CREATE TABLE public.original_inspectorates AS SELECT inspectorate_id,inspectorate_category_id,source_code FROM education_provider.inspectorate;' | Out-Null
    Invoke-InspectionFixture
    Assert-Sql 'SELECT count(*) FROM public.original_inspections o JOIN education_provider.provider_inspection pi USING(provider_id) WHERE o.provider_inspection_id<>pi.provider_inspection_id' '0' 'Provider inspection IDs survive replay'
    Assert-Sql 'SELECT count(*) FROM public.original_inspectorates o JOIN education_provider.inspectorate i USING(inspectorate_category_id,source_code) WHERE o.inspectorate_id<>i.inspectorate_id' '0' 'Inspectorate IDs survive replay'
    Invoke-TestSql -Sql "INSERT INTO education_provider.inspectorate(inspectorate_category_id,source_code,name) VALUES (-1,'invalid','Invalid category')" -ExpectFailure
    Write-Host 'PASS: missing inspectorate category rejected by foreign key'
    Invoke-TestSql -Sql "INSERT INTO education_provider.inspectorate(inspectorate_category_id,source_code,name) SELECT inspectorate_category_id,source_code,name FROM education_provider.inspectorate LIMIT 1" -ExpectFailure
    Write-Host 'PASS: duplicate source code within a category rejected'
    Invoke-InspectionFixture -Records ($inspection.Replace('900002|11|Independent|2|','900002|11|Independent|4|'))
    Assert-Sql 'SELECT count(*) FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=900002' '0' 'Clearing an inspectorate removes an otherwise empty record'
    Invoke-InspectionFixture -Records ($inspection.Replace('900001|37|Overseas|03|','900001|37|Overseas|98|')) -ExpectFailure
    Assert-Sql 'SELECT count(*) FROM education_provider.provider_inspection' '3' 'Broken code rejected without partial load'
    Invoke-InspectionFixture -Records ($inspection.Replace('900001|37|Overseas|','900001|37|Independent|')) -ExpectFailure
    Write-Host 'PASS: provider category mismatch rejected'
    Invoke-InspectionFixture -References ($reference.Replace('Overseas|03|Education Development Trust|NULL','Overseas|03|Education Development Trust|1'))
    Assert-Sql "SELECT (inspectorate_id IS NULL)::text FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=900001" 'true' 'Archived relationship cleared while retaining its report'
    Assert-Sql 'SELECT count(*) FROM education_provider.inspectorate' '10' 'Archived reference excluded'
    Invoke-TestSql -Sql "UPDATE education_provider.provider SET provider_type_id=(SELECT provider_type_id FROM education_provider.provider_type WHERE code='01') WHERE urn=900001" | Out-Null
    Invoke-InspectionFixture -Records (($inspection -split '\r?\n' | Where-Object {$_ -notmatch '^900001\|'}) -join "`n")
    Assert-Sql 'SELECT count(*) FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=900001' '0' 'Inspection cleared after provider becomes inapplicable'
    if($UseLocalBau){
        Import-Module (Join-Path $schemaRoot 'automation/EprLocalAutomation/EprLocalAutomation.psm1') -Force
        $source=New-BauSource
        $target=[pscustomobject]@{PostgresHost='127.0.0.1';Port=$PostgresPort;Database=$database;User='postgres';Password=$env:PGPASSWORD}
        Import-ProviderInspections -Source $source -Target $target -WorkingDirectory $working
        Assert-Sql 'SELECT count(*) FROM education_provider.inspectorate' '11' 'Live local BAU dictionaries imported through automation'
        $sourceRows=Import-Csv (Join-Path $working 'provider-inspections.csv') -Delimiter '|'
        $example=$sourceRows | Where-Object urn -eq '130892'
        if(-not $example){throw '130892 missing from local BAU inspection extract'}
        Assert-Sql 'SELECT count(*) FROM education_provider.provider_inspection pi JOIN education_provider.provider p USING(provider_id) WHERE p.urn=130892' '1' 'Dubai British School inspection migrated from local BAU'
        Write-Host ('Local BAU 130892: code '+$example.source_code+', last visit '+$example.last_inspection_visit_date+', next visit '+$example.next_inspection_visit_date)
    }
} finally {
    if($created){Invoke-TestSql -Admin -Sql "DROP DATABASE $database" | Out-Null}
    # Extracted data is kept in the OS temporary directory for troubleshooting.
    Write-Host "Test extracts: $working"
}
