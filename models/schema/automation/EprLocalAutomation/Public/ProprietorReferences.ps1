function Import-ProviderProprietorReferences {
    param([Parameter(Mandatory)]$Source,[Parameter(Mandatory)]$Target,
          [Parameter(Mandatory)][string]$WorkingDirectory)
    Write-Step 'Loading reported proprietor names'
    $csv=Join-Path $WorkingDirectory 'provider-proprietors.csv'
    Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath 'education-provider/transforms/provider-proprietors-from-bau.sql') `
        -CsvPath $csv -RowCount Any -Description 'reported proprietor names' | Out-Null
    Invoke-FixtureLoad -Target $Target -LoadSqlFile (Get-SchemaPath 'education-provider/load/load-provider-proprietors.sql') `
        -CsvPath $csv -WorkingDirectory $WorkingDirectory -Description 'reported proprietor names'
}
