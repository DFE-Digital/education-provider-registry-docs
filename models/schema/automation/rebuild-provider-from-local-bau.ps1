<#
.SYNOPSIS
Seeds the disposable local target with BAU providers for development.
.DESCRIPTION
Imports Open, Closed and Open-but-proposed-to-close providers and their
core geography, contact, lifecycle, site, measure and provision rows, followed
by development party, group-address, maintenance and SEN data.
Failed batches are rolled back and split. Failed individual providers
are skipped and recorded in migration.provider_load_error.
It does not migrate governance. Relationship rows that do not fit the model are
logged and skipped; this is a development seed, not an identity migration.
#>
[CmdletBinding()]
param(
    [string]$SqlServer='localhost',
    [string]$SourceDatabase='gias_bau_test_local',
    [string]$SqlUser='reader',
    [securestring]$SqlPassword,
    [switch]$UseWindowsAuthentication,
    [string]$SelectionFile,
    [ValidateNotNullOrEmpty()][Alias('Urns')][string[]]$Urn,
    [string]$PostgresHost='127.0.0.1',
    [int]$PostgresPort=5433,
    [string]$PostgresDatabase='education_provider',
    [string]$PostgresUser='postgres',
    [string]$PostgresPassword=$env:PGPASSWORD,
    [ValidateRange(1,10000)][int]$BatchSize=1000,
    [string]$FixtureDirectory=[IO.Path]::GetTempPath(),
    [string]$ExportDirectory,
    # Optional selected, self-validating offline fixture (53 schools by default).
    [string]$ExportFixtureDirectory,
    [switch]$KeepFixture,
    [switch]$RetryExcluded,
    [switch]$SkipReplication
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'EprLocalAutomation/EprLocalAutomation.psm1') -Force
if ($PSBoundParameters.ContainsKey('Urn') -and $SelectionFile) { throw 'Supply either -Urn or -SelectionFile, not both.' }
$requestedUrns=@()
if ($PSBoundParameters.ContainsKey('Urn')) {
    $requestedUrns=@($Urn | ForEach-Object {
        foreach ($part in ($_ -split ',')) {
            if ($part.Trim() -notmatch '^[0-9]+$') { throw 'Supply URNs as integers or a comma-separated list of integers.' }
            [int]$part.Trim()
        }
    })
    $requestedUrns=(Get-FixtureSelection -Urn $requestedUrns).Urns
} elseif ($SelectionFile) {
    $manifest=Get-Content -LiteralPath $SelectionFile -Raw | ConvertFrom-Json
    $requestedUrns=(Get-FixtureSelection -Urn @($manifest.urns)).Urns
}
$source=New-BauSource -SqlServer $SqlServer -Database $SourceDatabase -SqlUser $SqlUser -SqlPassword $SqlPassword -UseWindowsAuthentication:$UseWindowsAuthentication
$target=New-PostgresTarget -PostgresHost $PostgresHost -Port $PostgresPort -Database $PostgresDatabase -User $PostgresUser -Password $PostgresPassword
$workspace=New-RunWorkspace -ParentDirectory $FixtureDirectory
$migrationRunId=[guid]::Empty
$replication=$null
try {
    Assert-PostgresConnection -Target $target
    # Resolve the complete linked selection before resetting the target. An
    # empty selection means all education providers and needs no graph expansion.
    $resolvedUrns=@(Resolve-LinkedProviderSelection -Source $source -WorkingDirectory $workspace -Urn $requestedUrns)
    $referenceCsv=Export-BauReferenceData -Source $source -WorkingDirectory $workspace
    $replication=Start-LocalReplicationRefresh -Target $target -SkipReplication:$SkipReplication
    Initialize-ProviderDatabase -Target $target -FromBau
    Import-BauReferenceData -Target $target -CsvPath $referenceCsv -SourceDatabase $source.Database -WorkingDirectory $workspace
    Import-GeographicReferenceData -Source $source -Target $target -WorkingDirectory $workspace
    $migrationRunId=Start-DevelopmentSeedRun -Source $source -Target $target
    $result=Import-DevelopmentProviderSeed -Source $source -Target $target -WorkingDirectory $workspace -Urn $resolvedUrns -BatchSize $BatchSize -MigrationRunId $migrationRunId -RetryExcluded:$RetryExcluded
    Import-SiteLocations -Source $source -Target $target -WorkingDirectory $workspace
    Import-ProviderInspections -Source $source -Target $target -WorkingDirectory $workspace
    Import-SpecialPupilCounts -Source $source -Target $target -WorkingDirectory $workspace
    Import-ProviderProprietorReferences -Source $source -Target $target -WorkingDirectory $workspace
    Import-DevelopmentRelationships -Source $source -Target $target -WorkingDirectory $workspace -MigrationRunId $migrationRunId
    Import-ProviderReorganisations -Source $source -Target $target -WorkingDirectory $workspace -Urn $resolvedUrns -MigrationRunId $migrationRunId
    Complete-DevelopmentSeedRun -Target $target -MigrationRunId $migrationRunId
    Write-Host "Development seed completed: $($result.source_candidates) source candidates, $($result.known_bad_excluded) cached exclusions, $($result.loaded) loaded, $($result.skipped) new rejections, $($result.attempted) attempted."
    Write-Host 'Skipped education providers: SELECT urn, sqlstate, error_message FROM migration.provider_load_error ORDER BY urn;'
    if ($ExportDirectory) { Export-ProviderFixture -Target $target -OutputDirectory $ExportDirectory }
    if ($ExportFixtureDirectory) { Export-SelectedProviderFixture -Target $target -OutputDirectory $ExportFixtureDirectory }
    Complete-LocalReplicationRefresh -Context $replication
} catch {
    if($replication.Enabled){Write-Warning 'Migration or replication recovery failed. Subscriptions may remain paused; correct the failure before rerunning local replication recovery.'}
    if ($migrationRunId -ne [guid]::Empty) {
        try {Complete-DevelopmentSeedRun -Target $target -MigrationRunId $migrationRunId -Failed}
        catch {Write-Warning 'Could not record migration failure status.'}
    }
    throw
} finally {
    Remove-RunWorkspace -Path $workspace -Keep:$KeepFixture
}
