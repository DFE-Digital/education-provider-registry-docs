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
    $overrideFile=Get-SchemaPath 'migration/reorganisation-accepted-overrides.json'
    $overrides=(Get-Content -LiteralPath $overrideFile -Raw|ConvertFrom-Json).cases
    $reserved=@(foreach($override in $overrides){
        if(-not $override.migration_enabled){continue}
        foreach($pair in $override.succession_pairs){[ordered]@{a=[int]$pair.predecessor_urn;b=[int]$pair.successor_urn}}
        foreach($pair in $override.provision_transfer_pairs){[ordered]@{a=[int]$pair.origin_urn;b=[int]$pair.recipient_urn}}
    })
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/reorganisation-discovery-schema.sql') -FailureMessage 'Discovery evidence schema failed' -Quiet
    $values=@{
        '__RUN_ID__'=[string]$MigrationRunId; '__URNS__'=($Urn -join ',')
        '__LINKS_PATH__'=$paths.links.Replace('\','/').Replace("'","''")
        '__PARTICIPANTS_PATH__'=$paths.participants.Replace('\','/').Replace("'","''")
        '__RESERVED_PAIRS__'=(ConvertTo-Json -InputObject $reserved -Compress).Replace("'","''")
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
    Write-Step 'Loading reviewed reorganisation cases'
    Import-ConfiguredReorganisations -Source $Source -Target $Target -WorkingDirectory $WorkingDirectory -Urn $Urn -MigrationRunId $MigrationRunId -CaseFile $overrideFile
    Write-Step 'Reconciling reorganisation observations and totals'
    Invoke-Psql -Target $Target -Quiet -FailureMessage 'Reorganisation reconciliation failed' -Command @"
UPDATE migration.reorganisation_link_observation o SET disposition='migrated_override',reason='Accepted local test assumption; see migration run evidence',
 establishment_reorganisation_id=x.event_id FROM (
 SELECT (link->>'source_link_id')::integer AS source_link_id,min(c.value->>'event_id')::uuid AS event_id
 FROM migration.migration_run r CROSS JOIN LATERAL jsonb_each(r.notes::jsonb->'reorganisations') c
 CROSS JOIN LATERAL jsonb_array_elements(c.value->'evidence'->'source_links') link
 WHERE r.migration_run_id='$MigrationRunId' AND c.value->>'status'='loaded' GROUP BY 1
) x WHERE o.migration_run_id='$MigrationRunId' AND o.source_link_id=x.source_link_id AND o.disposition='override_pending';
UPDATE migration.reorganisation_link_observation SET disposition='unresolved',reason='Accepted override could not load; inspect dependency errors'
 WHERE migration_run_id='$MigrationRunId' AND disposition='override_pending';
UPDATE migration.migration_run SET notes=jsonb_set(notes::jsonb,'{reorganisation_discovery}',
 (SELECT jsonb_build_object('rule_version','bau-succession-v5','source_links',count(*),
 'migrated',count(*) FILTER(WHERE disposition='migrated'),'migrated_override',count(*) FILTER(WHERE disposition='migrated_override'),
 'unresolved',count(*) FILTER(WHERE disposition='unresolved'),'associations',count(*) FILTER(WHERE disposition='association'),
 'not_applicable',count(*) FILTER(WHERE disposition='not_applicable'),'archived',count(*) FILTER(WHERE disposition='excluded_archived'),
 'dq_warnings',(SELECT count(*) FROM migration.reorganisation_dq_warning WHERE migration_run_id='$MigrationRunId'))
 FROM migration.reorganisation_link_observation WHERE migration_run_id='$MigrationRunId'))::text WHERE migration_run_id='$MigrationRunId';
"@
    Invoke-Psql -Target $Target -FailureMessage 'Reorganisation totals failed' -Command "SELECT disposition,count(*) AS source_links FROM migration.reorganisation_link_observation WHERE migration_run_id='$MigrationRunId' GROUP BY disposition ORDER BY disposition; SELECT disposition,pattern,count(*) AS events FROM migration.reorganisation_discovery_event WHERE migration_run_id='$MigrationRunId' GROUP BY disposition,pattern ORDER BY disposition,pattern; SELECT issue_code,count(*) AS warnings FROM migration.reorganisation_dq_warning WHERE migration_run_id='$MigrationRunId' GROUP BY issue_code ORDER BY issue_code;"
}
