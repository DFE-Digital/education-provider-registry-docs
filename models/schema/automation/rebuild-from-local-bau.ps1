<#
.SYNOPSIS
Runs both Establishment and Governance local development seeds by default.
.DESCRIPTION
Omit domain switches to run both. Use -Establishment or -Governance to restrict
the run to one domain. Establishment runs first when both are selected.
Each domain owns its schema, SQL and transaction boundaries.
#>
[CmdletBinding()]
param(
    [switch]$Establishment,
    [switch]$Governance,
    [string]$SqlServer = 'localhost',
    [string]$SourceDatabase = 'gias_bau_test_local',
    [string]$SqlUser = 'reader',
    [securestring]$SqlPassword,
    [switch]$UseWindowsAuthentication,
    [string]$PostgresHost = '127.0.0.1',
    [string]$PostgresUser = 'postgres',
    [ValidateRange(1,65535)][int]$EstablishmentPort = 5433,
    [ValidateSet('establishment_local','epr_establishment','establishment')][string]$EstablishmentDatabase = 'establishment',
    [string]$EstablishmentPassword = $env:PGPASSWORD,
    [ValidateRange(1,65535)][int]$GovernancePort = 5433,
    [ValidateSet('governance_local','epr_governance','governance')][string]$GovernanceDatabase = 'governance',
    [string]$GovernancePassword = $env:PGPASSWORD,
    [ValidateRange(1,999999)][int]$Urn,
    [string]$FixtureDirectory = [IO.Path]::GetTempPath(),
    [switch]$KeepFixture,
    [string]$ExportFixtureDirectory,
    [switch]$SkipReplication,
    [switch]$RetryExcluded
)
$ErrorActionPreference = 'Stop'
if (-not $PSBoundParameters.ContainsKey('Establishment') -and -not $PSBoundParameters.ContainsKey('Governance')) {
    $Establishment=$true
    $Governance=$true
}
if (-not $Establishment -and -not $Governance) {
    throw 'At least one domain must be enabled when domain switches are explicitly supplied.'
}
if ($ExportFixtureDirectory -and -not $Establishment) {throw 'Fixture export requires the Establishment migration.'}
Import-Module (Join-Path $PSScriptRoot 'EprLocalAutomation/EprLocalAutomation.psm1') -Force
# Resolve the shared source credential once. Domain scripts retain their own
# connection guards and can also be called independently.
$source = New-BauSource -SqlServer $SqlServer -Database $SourceDatabase -SqlUser $SqlUser `
    -SqlPassword $SqlPassword -UseWindowsAuthentication:$UseWindowsAuthentication
$common = @{
    SqlServer=$SqlServer; SourceDatabase=$SourceDatabase; SqlUser=$SqlUser
    SqlPassword=$source.SqlPassword; UseWindowsAuthentication=$UseWindowsAuthentication
    PostgresHost=$PostgresHost; PostgresUser=$PostgresUser
    FixtureDirectory=$FixtureDirectory; KeepFixture=$KeepFixture; SkipReplication=$true
}
if ($PSBoundParameters.ContainsKey('Urn')) { $common.Urn = $Urn }

$replication=$null
try {
    $replicationTarget=$null
    if($Establishment -and $EstablishmentPort -eq 5433 -and $EstablishmentDatabase -eq 'establishment'){
        $replicationTarget=New-PostgresTarget -PostgresHost $PostgresHost -Port $EstablishmentPort -Database $EstablishmentDatabase -User $PostgresUser
    }elseif($Governance -and $GovernancePort -eq 5433 -and $GovernanceDatabase -eq 'governance'){
        $replicationTarget=New-PostgresTarget -PostgresHost $PostgresHost -Port $GovernancePort -Database $GovernanceDatabase -User $PostgresUser
    }
    if($replicationTarget){$replication=Start-LocalReplicationRefresh -Target $replicationTarget -SkipReplication:$SkipReplication}
if ($Establishment) {
    Write-Host '==> Establishment migration'
    $exportOptions=@{}
    if($ExportFixtureDirectory){$exportOptions.ExportFixtureDirectory=$ExportFixtureDirectory}
    & (Join-Path $PSScriptRoot 'rebuild-establishment-from-local-bau.ps1') @common `
        -PostgresPort $EstablishmentPort -PostgresDatabase $EstablishmentDatabase -PostgresPassword $EstablishmentPassword -RetryExcluded:$RetryExcluded @exportOptions
}

if ($Governance) {
    Write-Host '==> Governance migration'
    & (Join-Path $PSScriptRoot 'rebuild-governance-from-local-bau.ps1') @common `
        -PostgresPort $GovernancePort -PostgresDatabase $GovernanceDatabase -PostgresPassword $GovernancePassword
}
    Complete-LocalReplicationRefresh -Context $replication
}catch{
    if($replication.Enabled){Write-Warning 'Migration or replication recovery failed. Subscriptions may remain paused; correct the failure before rerunning local replication recovery.'}
    throw
}
