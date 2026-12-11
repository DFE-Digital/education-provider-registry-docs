# Separate inspection import keeps the existing provider fixture format compatible.
function Import-ProviderInspections {
    param([Parameter(Mandatory)]$Source, [Parameter(Mandatory)]$Target,
          [Parameter(Mandatory)][string]$WorkingDirectory)
    Write-Step 'Loading source inspectorates and provider inspection references'
    $referencePath=Join-Path $WorkingDirectory 'inspectorates.csv'
    $inspectionPath=Join-Path $WorkingDirectory 'provider-inspections.csv'
    Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath 'education-provider/transforms/inspectorates-from-bau.sql') `
        -CsvPath $referencePath -RowCount AtLeastOne -Description 'both inspectorate dictionaries' | Out-Null
    Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath 'education-provider/transforms/provider-inspections-from-bau.sql') `
        -CsvPath $inspectionPath -RowCount Any -Description 'provider inspection references' | Out-Null
    Invoke-FixtureLoad -Target $Target -LoadSqlFile (Get-SchemaPath 'education-provider/load/load-provider-inspections.sql') `
        -CsvPath $inspectionPath -WorkingDirectory $WorkingDirectory -Description 'provider inspection references' `
        -TemplateValues @{REFERENCE_PATH=$referencePath.Replace('\','/')}
}
