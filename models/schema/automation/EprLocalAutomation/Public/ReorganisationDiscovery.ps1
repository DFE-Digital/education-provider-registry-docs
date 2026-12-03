# Full and selected runs share bulk discovery; the test catalogue is never read.
function Import-EstablishmentReorganisations {
    param([Parameter(Mandatory)]$Source,[Parameter(Mandatory)]$Target,
          [Parameter(Mandatory)][string]$WorkingDirectory,[int[]]$Urn=@(),
          [Parameter(Mandatory)][guid]$MigrationRunId)
    $elapsed=[Diagnostics.Stopwatch]::StartNew()
    $paths=@{}
    foreach($dataset in @('links','participants')){
        $paths[$dataset]=Join-Path $WorkingDirectory ('all-reorganisation-'+$dataset+'.csv')
        Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath ('establishment/transforms/all-reorganisation-'+$dataset+'-from-bau.sql')) `
            -CsvPath $paths[$dataset] -RowCount Any -Description ('all reorganisation '+$dataset) | Out-Null
    }
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/reorganisation-discovery-schema.sql') -FailureMessage 'Discovery evidence schema failed' -Quiet
    $values=@{
        '__RUN_ID__'=[string]$MigrationRunId; '__URNS__'=($Urn -join ',')
        '__LINKS_PATH__'=$paths.links.Replace('\','/').Replace("'","''")
        '__PARTICIPANTS_PATH__'=$paths.participants.Replace('\','/').Replace("'","''")
    }
    $sql=Get-Content -LiteralPath (Get-SchemaPath 'migration/discover-establishment-reorganisations.sql') -Raw
    foreach($key in $values.Keys){$sql=$sql.Replace($key,$values[$key])}
    $file=Join-Path $WorkingDirectory 'discover-reorganisations.sql'
    [IO.File]::WriteAllText($file,$sql,[Text.UTF8Encoding]::new($false))
    # Quiet suppresses SQL command tags; stream stage messages and diagnostics live.
    Invoke-Psql -Target $Target -File $file -Quiet -OnOutputLine {
        param($line)
        if($line -match 'INFO:\s*(Reorganisation.*)$'){Write-Host $Matches[1]}
        elseif($line.Trim()){Write-Host $line}
    } -FailureMessage 'Bulk reorganisation discovery failed'
    Write-Host "Bulk reorganisation discovery: $([math]::Round($elapsed.Elapsed.TotalSeconds,1)) seconds including extraction."
    Invoke-Psql -Target $Target -FailureMessage 'Reorganisation totals failed' -Command "SELECT disposition,count(*) AS source_links FROM migration.reorganisation_link_observation WHERE migration_run_id='$MigrationRunId' GROUP BY disposition ORDER BY disposition; SELECT disposition,pattern,count(*) AS events FROM migration.reorganisation_discovery_event WHERE migration_run_id='$MigrationRunId' GROUP BY disposition,pattern ORDER BY disposition,pattern; SELECT issue_code,count(*) AS warnings FROM migration.reorganisation_dq_warning WHERE migration_run_id='$MigrationRunId' GROUP BY issue_code ORDER BY issue_code;"
}
