function Import-SiteLocations {
    param([Parameter(Mandatory)]$Source,[Parameter(Mandatory)]$Target,
          [Parameter(Mandatory)][string]$WorkingDirectory)
    Write-Step 'Loading main and additional site locations'
    $csv=Join-Path $WorkingDirectory 'site-locations.csv'
    Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath 'education-provider/transforms/site-locations-from-bau.sql') `
        -CsvPath $csv -RowCount Any -Description 'main and additional site locations' | Out-Null
    Invoke-FixtureLoad -Target $Target -LoadSqlFile (Get-SchemaPath 'education-provider/load/load-site-locations.sql') `
        -CsvPath $csv -WorkingDirectory $WorkingDirectory -Description 'main and additional site locations'
}
