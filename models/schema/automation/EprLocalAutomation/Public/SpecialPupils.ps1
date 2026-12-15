function Import-SpecialPupilCounts {
    param([Parameter(Mandatory)]$Source,[Parameter(Mandatory)]$Target,
          [Parameter(Mandatory)][string]$WorkingDirectory)
    Write-Step 'Loading special pupil counts'
    $csv=Join-Path $WorkingDirectory 'special-pupil-counts.csv'
    Export-BauQueryToCsv -Source $Source -SqlFile (Get-SchemaPath 'education-provider/transforms/special-pupil-counts-from-bau.sql') `
        -CsvPath $csv -RowCount Any -Description 'special pupil counts' | Out-Null
    Invoke-FixtureLoad -Target $Target -LoadSqlFile (Get-SchemaPath 'education-provider/load/load-special-pupil-counts.sql') `
        -CsvPath $csv -WorkingDirectory $WorkingDirectory -Description 'special pupil counts'
}
