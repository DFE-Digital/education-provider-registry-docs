[CmdletBinding()]
param([int]$PostgresPort=5434,[switch]$UseLocalBau)
$ErrorActionPreference='Stop'
$schemaRoot=Split-Path (Split-Path $PSScriptRoot)
$psql='C:\Program Files\PostgreSQL\18\bin\psql.exe'
$database='epr_site_test_'+[guid]::NewGuid().ToString('N')
$working=Join-Path ([IO.Path]::GetTempPath()) $database
[void][IO.Directory]::CreateDirectory($working)
$created=$false
function Invoke-TestSql {
    param($Sql,$File,[switch]$Admin,[switch]$ExpectFailure)
    $argsList=@('-X','-w','-qAt','-h','127.0.0.1','-p',"$PostgresPort",'-U','postgres','-d',$(if($Admin){'postgres'}else{$database}),'-v','ON_ERROR_STOP=1')
    if($File){$argsList+=@('-f',$File)}else{$argsList+=@('-c',$Sql)}
    $before=$ErrorActionPreference
    try{$ErrorActionPreference='Continue';$result=& $psql @argsList 2>&1;$code=$LASTEXITCODE}finally{$ErrorActionPreference=$before}
    if($ExpectFailure){if($code -eq 0){throw 'Invalid site import was accepted'};return}
    if($code -ne 0){throw ($result -join "`n")}
    return ($result -join "`n").Trim()
}
function Assert-Sql($Sql,$Expected,$Description){
    $actual=Invoke-TestSql -Sql $Sql
    if($actual -cne $Expected){throw "$Description : expected '$Expected', got '$actual'"}
    Write-Host "PASS: $Description"
}
function Load-Sites($Rows,[switch]$ExpectFailure){
    $csv=Join-Path $working 'sites.csv'
    $content="urn|site_kind|source_record_key|record_number|site_name|address_line_1|address_line_2|address_line_3|town|county|postcode|uprn|easting|northing`n"
    if($Rows){$content+="$Rows`n"}
    [IO.File]::WriteAllText($csv,$content,[Text.UTF8Encoding]::new($false))
    $load=[IO.File]::ReadAllText((Join-Path $schemaRoot 'education-provider/load/load-site-locations.sql'))
    $load=$load.Replace('__FIXTURE_PATH__',$csv.Replace('\','/').Replace("'","''"))
    $file=Join-Path $working 'load.sql'
    [IO.File]::WriteAllText($file,$load,[Text.UTF8Encoding]::new($false))
    Invoke-TestSql -File $file -ExpectFailure:$ExpectFailure | Out-Null
}
try{
    Invoke-TestSql -Admin -Sql "CREATE DATABASE $database" | Out-Null
    $created=$true
    Invoke-TestSql -File (Join-Path $schemaRoot 'education-provider/education-provider-schema.sql') | Out-Null
    Invoke-TestSql -Sql 'CREATE SCHEMA migration;' | Out-Null
    Invoke-TestSql -File (Join-Path $schemaRoot 'migration/site-source-mapping.sql') | Out-Null
    Invoke-TestSql -Sql @'
INSERT INTO education_provider.provider_type_category(code,name) VALUES(1,'Fixture category');
INSERT INTO education_provider.provider_type(code,name,provider_type_category_id) SELECT '01','Fixture type',provider_type_category_id FROM education_provider.provider_type_category;
INSERT INTO education_provider.provider(urn,name,provider_type_id) SELECT u,'Fixture school',provider_type_id FROM education_provider.provider_type CROSS JOIN (VALUES(106080),(106081)) v(u);
DO $$ DECLARE p record; address_key uuid; site_key uuid; BEGIN
 FOR p IN SELECT provider_id FROM education_provider.provider LOOP
  INSERT INTO education_provider.address(postcode) VALUES('Fixture') RETURNING address_id INTO address_key;
  INSERT INTO education_provider.site(address_id,site_name) VALUES(address_key,'Main fixture') RETURNING site_id INTO site_key;
  INSERT INTO education_provider.provider_to_site(provider_id,site_id,is_main_site) VALUES(p.provider_id,site_key,true);
 END LOOP;
END $$;
'@ | Out-Null
    $main='106080|main|106080|NULL|Main|NULL|NULL|NULL|NULL|NULL|NULL|100012782044|387006|391506'
    $additional='106080|additional|extra-1|1|Additional|Street|NULL|NULL|Town|County|AA1 1AA|100000000001|123456|654321'
    $incomplete='106081|additional|extra-2|2|Incomplete|NULL|NULL|NULL|NULL|NULL|NULL|NULL|0|NULL'
    $unknown='999999|additional|unknown|1|Unloaded|NULL|NULL|NULL|NULL|NULL|NULL|NULL|1|2'
    $rows=$main+"`n"+$additional+"`n"+$incomplete+"`n"+$unknown
    Load-Sites $rows
    Assert-Sql "SELECT site.easting||'|'||site.northing FROM education_provider.site site JOIN education_provider.provider_to_site link USING(site_id) JOIN education_provider.provider p USING(provider_id) WHERE p.urn=106080 AND link.is_main_site" '387006|391506' 'Main site retains the source grid coordinates'
    Assert-Sql "SELECT site.easting||'|'||site.northing||'|'||site.uprn FROM education_provider.site site JOIN migration.site_source_mapping m USING(site_id) WHERE m.source_record_key='extra-1'" '123456|654321|100000000001' 'Additional site has its own coordinates and UPRN'
    Assert-Sql "SELECT site.easting||'|'||(site.northing IS NULL)::text FROM education_provider.site site JOIN migration.site_source_mapping m USING(site_id) WHERE m.source_record_key='extra-2'" '0|true' 'Zero is retained and a missing companion coordinate remains null'
    Assert-Sql 'SELECT count(*) FROM migration.site_source_mapping' '2' 'Additional sites scoped to successfully loaded providers'
    Load-Sites ($rows.Replace('100000000001','uprn_anonymised'))
    Assert-Sql "SELECT (site.uprn IS NULL)::text||'|'||m.source_uprn||'|'||site.easting FROM education_provider.site site JOIN migration.site_source_mapping m USING(site_id) WHERE m.source_record_key='extra-1'" 'true|uprn_anonymised|123456' 'Unrepresentable UPRNs retained as evidence without losing coordinates'
    Invoke-TestSql -Sql 'CREATE TABLE public.original_sites AS SELECT site_id,address_id FROM education_provider.site;' | Out-Null
    Load-Sites ($rows.Replace('Additional|Street','Renamed|New Street'))
    Assert-Sql 'SELECT count(*) FROM education_provider.site s JOIN public.original_sites o USING(site_id,address_id)' '4' 'Site and address identities survive replay'
    Assert-Sql "SELECT site.site_name||'|'||address.address_line_1 FROM migration.site_source_mapping m JOIN education_provider.site site USING(site_id) JOIN education_provider.address address USING(address_id) WHERE m.source_record_key='extra-1'" 'Renamed|New Street' 'Replay updates additional-site descriptive values'
    Load-Sites ($main.Replace('387006','NULL')+"`n"+$incomplete)
    Assert-Sql "SELECT (site.easting IS NULL)::text||'|'||site.northing FROM education_provider.site site JOIN education_provider.provider_to_site link USING(site_id) JOIN education_provider.provider p USING(provider_id) WHERE p.urn=106080 AND link.is_main_site" 'true|391506' 'Main coordinate clearing does not invent its missing value'
    Assert-Sql "SELECT count(*) FROM migration.site_source_mapping m JOIN education_provider.provider_to_site link USING(provider_id,site_id) WHERE m.source_record_key='extra-1'" '0' 'Removed additional source rows no longer describe operating sites'
    Load-Sites $rows
    Assert-Sql 'SELECT count(*) FROM education_provider.site s JOIN public.original_sites o USING(site_id,address_id)' '4' 'Reappearing source rows reuse the original physical site'
    Load-Sites ($rows.Replace('387006','2147483648')) -ExpectFailure
    Load-Sites ($rows.Replace('106080|additional|extra-1','106081|additional|extra-1')) -ExpectFailure
    Assert-Sql "SELECT site.easting||'|'||site.northing FROM education_provider.site site JOIN education_provider.provider_to_site link USING(site_id) JOIN education_provider.provider p USING(provider_id) WHERE p.urn=106080 AND link.is_main_site" '387006|391506' 'Invalid coordinates or source reassignment roll back without partial changes'
    $repoRoot=Split-Path (Split-Path $schemaRoot)
    $querySource=[IO.File]::ReadAllText((Join-Path $repoRoot 'prototypes/model-validation-app/Records/RecordQueries.cs'))
    $queryMatch=[regex]::Match($querySource,'ProviderSql = """\r?\n(?<sql>[\s\S]*?)""";')
    if(-not $queryMatch.Success){throw 'Prototype provider SQL not found'}
    Assert-Sql ("SET search_path TO education_provider,public; SELECT easting||'|'||northing FROM ("+$queryMatch.Groups['sql'].Value+' WHERE e.urn=106080) location;') '387006|391506' 'Prototype reads main-site coordinate columns directly'
    if($UseLocalBau){
        Import-Module (Join-Path $schemaRoot 'automation/EprLocalAutomation/EprLocalAutomation.psm1') -Force
        $source=New-BauSource
        $target=[pscustomobject]@{PostgresHost='127.0.0.1';Port=$PostgresPort;Database=$database;User='postgres';Password=$env:PGPASSWORD}
        # Make every actual source provider an isolated fixture owner. This
        # exercises additional sites and anonymised UPRNs across the real extract.
        $bauConnection=[System.Data.SqlClient.SqlConnection]::new("Server=localhost;Database=gias_bau_test_local;User ID=reader;Password=$env:EPR_BAU_SQL_PASSWORD;Encrypt=False;TrustServerCertificate=True")
        try{
            $bauConnection.Open()
            $bauCommand=$bauConnection.CreateCommand()
            $bauCommand.CommandText="SELECT DISTINCT CONVERT(integer,a.urn) AS urn FROM dbo.EstablishmentAdditionalAddresses a JOIN dbo.Establishment e ON e.URN=a.urn WHERE e.status_code IN ('1','2','3')"
            $bauReader=$bauCommand.ExecuteReader()
            $ownerUrns=[Collections.Generic.List[int]]::new()
            while($bauReader.Read()){[void]$ownerUrns.Add($bauReader.GetInt32(0))}
            $bauReader.Dispose()
        }finally{$bauConnection.Dispose()}
        if($ownerUrns.Count){
            Invoke-TestSql -Sql ("INSERT INTO education_provider.provider(urn,name,provider_type_id) SELECT u,'BAU fixture',t.provider_type_id FROM unnest(ARRAY["+($ownerUrns -join ',')+"]) u CROSS JOIN education_provider.provider_type t ON CONFLICT(urn) DO NOTHING;") | Out-Null
        }
        Import-SiteLocations -Source $source -Target $target -WorkingDirectory $working
        Assert-Sql "SELECT site.easting||'|'||site.northing FROM education_provider.site site JOIN education_provider.provider_to_site link USING(site_id) JOIN education_provider.provider p USING(provider_id) WHERE p.urn=106080 AND link.is_main_site" '387006|391506' 'Actual local BAU transform and loader preserve URN 106080 coordinates'
    }
}finally{
    if($created){Invoke-TestSql -Admin -Sql "DROP DATABASE $database" | Out-Null}
    $resolved=[IO.Path]::GetFullPath($working)
    $tempRoot=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    if($resolved.StartsWith($tempRoot,[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $resolved -Leaf) -like 'epr_site_test_*'){
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
