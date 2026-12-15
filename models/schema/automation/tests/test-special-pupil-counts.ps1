param([int]$PostgresPort=5434)
$ErrorActionPreference='Stop'
$schemaRoot=Split-Path (Split-Path $PSScriptRoot)
$psql='C:\Program Files\PostgreSQL\18\bin\psql.exe'
$database='epr_special_pupil_test_'+[guid]::NewGuid().ToString('N')
$working=Join-Path ([IO.Path]::GetTempPath()) $database
[void][IO.Directory]::CreateDirectory($working)
$created=$false
function Invoke-TestSql {
    param($Sql,$File,[switch]$Admin,[switch]$ExpectFailure)
    $argsList=@('-X','-w','-qAt','-h','127.0.0.1','-p',"$PostgresPort",'-U','postgres','-d',$(if($Admin){'postgres'}else{$database}),'-v','ON_ERROR_STOP=1')
    if($File){$argsList+=@('-f',$File)}else{$argsList+=@('-c',$Sql)}
    $before=$ErrorActionPreference
    try{$ErrorActionPreference='Continue';$result=& $psql @argsList 2>&1;$code=$LASTEXITCODE}finally{$ErrorActionPreference=$before}
    if($ExpectFailure){if($code -eq 0){throw 'Invalid count was accepted'};return}
    if($code -ne 0){throw ($result -join "`n")}
    return ($result -join "`n").Trim()
}
function Assert-Sql($Sql,$Expected,$Description){
    if((Invoke-TestSql -Sql $Sql) -cne $Expected){throw $Description}
    Write-Host "PASS: $Description"
}
function Load-Counts($Rows,[switch]$ExpectFailure){
    $csv=Join-Path $working 'counts.csv'
    $content="urn|with_statement_or_ehc_plan|without_statement_or_ehc_plan|census_date`n"
    if($Rows){$content+="$Rows`n"}
    [IO.File]::WriteAllText($csv,$content,[Text.UTF8Encoding]::new($false))
    $load=[IO.File]::ReadAllText((Join-Path $schemaRoot 'education-provider/load/load-special-pupil-counts.sql'))
    $load=$load.Replace('__FIXTURE_PATH__',$csv.Replace('\','/').Replace("'","''"))
    $file=Join-Path $working 'load.sql'
    [IO.File]::WriteAllText($file,$load,[Text.UTF8Encoding]::new($false))
    Invoke-TestSql -File $file -ExpectFailure:$ExpectFailure | Out-Null
}
try{
    Invoke-TestSql -Admin -Sql "CREATE DATABASE $database" | Out-Null
    $created=$true
    Invoke-TestSql -File (Join-Path $schemaRoot 'education-provider/education-provider-schema.sql') | Out-Null
    Invoke-TestSql -Sql @'
INSERT INTO education_provider.provider_type_category(code,name) VALUES(3,'Independent schools');
INSERT INTO education_provider.provider_type(code,name,provider_type_category_id) SELECT '11','Other independent school',provider_type_category_id FROM education_provider.provider_type_category;
INSERT INTO education_provider.provider(urn,name,provider_type_id) SELECT u,'Fixture',provider_type_id FROM education_provider.provider_type CROSS JOIN (VALUES(134469),(134470)) v(u);
INSERT INTO education_provider.capacity_and_pupil_measures(provider_id,pupil_count,census_date) SELECT provider_id,123,'2024-01-01' FROM education_provider.provider WHERE urn=134469;
CREATE TABLE public.original_id AS SELECT capacity_and_pupil_measures_id FROM education_provider.capacity_and_pupil_measures;
'@ | Out-Null
    $rows="134469|1|27|2025-01-01`n134470|0|NULL|NULL`n999999|9|9|NULL"
    Load-Counts $rows
    Assert-Sql 'SELECT special_pupils_with_statement_or_ehc_plan||''|''||special_pupils_without_statement_or_ehc_plan||''|''||pupil_count||''|''||census_date||''|''||special_pupil_census_date FROM education_provider.capacity_and_pupil_measures JOIN education_provider.provider USING(provider_id) WHERE urn=134469' '1|27|123|2024-01-01|2025-01-01' 'Special counts and their date do not overwrite general pupil measures'
    Assert-Sql 'SELECT special_pupils_with_statement_or_ehc_plan||''|''||(special_pupils_without_statement_or_ehc_plan IS NULL)::text FROM education_provider.capacity_and_pupil_measures JOIN education_provider.provider USING(provider_id) WHERE urn=134470' '0|true' 'Zero retained and missing count not invented'
    Load-Counts $rows
    Assert-Sql 'SELECT count(*) FROM education_provider.capacity_and_pupil_measures JOIN public.original_id USING(capacity_and_pupil_measures_id)' '1' 'Measure identity survives replay'
    Load-Counts '134469|-1|27|NULL' -ExpectFailure
    Assert-Sql 'SELECT special_pupils_with_statement_or_ehc_plan FROM education_provider.capacity_and_pupil_measures JOIN education_provider.provider USING(provider_id) WHERE urn=134469' '1' 'Invalid counts roll back without changing accepted measures'
    Load-Counts ''
    Assert-Sql 'SELECT count(*) FROM education_provider.capacity_and_pupil_measures' '1' 'Clearing the source removes only special-only measure rows'
    Assert-Sql 'SELECT pupil_count||''|''||(special_pupils_with_statement_or_ehc_plan IS NULL)::text FROM education_provider.capacity_and_pupil_measures' '123|true' 'Clearing special counts preserves general pupil count'
}finally{
    if($created){Invoke-TestSql -Admin -Sql "DROP DATABASE $database" | Out-Null}
}
