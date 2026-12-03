# Offline replay of the same source-driven discovery used for the local BAU load.
function Import-CheckedInReorganisationExamples {
    param([Parameter(Mandatory)]$Target)
    $workspace=New-RunWorkspace
    $run=[guid]::Empty
    try {
        $manifest=Get-Content -Encoding UTF8 -Raw (Get-SchemaPath 'seed/reorganisation-fixture-selection.json')|ConvertFrom-Json
        $run=[guid](Invoke-Psql -Target $Target -Output Scalar -FailureMessage 'Static reorganisation run creation failed' -Command "INSERT INTO migration.migration_run(run_type,source_system,source_database,source_snapshot_date,transform_version,notes) VALUES('checked-in-reorganisation-fixture','BAU checked-in CSV','checked-in fixtures','$($manifest.capturedOn)','bau-succession-v9','{}') RETURNING migration_run_id;")
        $values=@{
            '__RUN_ID__'=[string]$run; '__URNS__'=($manifest.urns -join ',')
            '__LINKS_PATH__'=(Get-SchemaPath 'seed/fixtures/reorganisation-examples-links.csv').Replace('\','/').Replace("'","''")
            '__PARTICIPANTS_PATH__'=(Get-SchemaPath 'seed/fixtures/reorganisation-examples-participants.csv').Replace('\','/').Replace("'","''")
        }
        $sql=Get-Content -Encoding UTF8 -Raw (Get-SchemaPath 'migration/discover-establishment-reorganisations.sql')
        foreach($key in $values.Keys){$sql=$sql.Replace($key,$values[$key])}
        $path=Join-Path $workspace 'discover-static-reorganisations.sql'
        [IO.File]::WriteAllText($path,$sql,[Text.UTF8Encoding]::new($false))
        Write-Step 'Discovering reorganisations from checked-in BAU examples (offline)'
        Invoke-Psql -Target $Target -File $path -FailureMessage 'Static reorganisation discovery failed'
        $validation=Get-Content -Encoding UTF8 -Raw (Get-SchemaPath 'migration/validate-scripts/validate-static-reorganisation-fixture.sql')
        $json=(ConvertTo-Json -InputObject $manifest.examples -Depth 8 -Compress).Replace("'","''")
        $validation=$validation.Replace('__EXAMPLES__',$json).Replace('__RUN_ID__',[string]$run)
        $unresolved=ConvertTo-Json -InputObject ([int[]]$manifest.expectedUnresolvedLinkIds) -Compress
        $validation=$validation.Replace('__EXPECTED_UNRESOLVED__',$unresolved)
        $path=Join-Path $workspace 'validate-static-reorganisations.sql'
        [IO.File]::WriteAllText($path,$validation,[Text.UTF8Encoding]::new($false))
        Invoke-Psql -Target $Target -File $path -FailureMessage 'Static reorganisation example validation failed'
        Complete-DevelopmentSeedRun -Target $Target -MigrationRunId $run
    } catch {
        if($run -ne [guid]::Empty){Complete-DevelopmentSeedRun -Target $Target -MigrationRunId $run -Failed}
        throw
    } finally { Remove-RunWorkspace -Path $workspace }
}
