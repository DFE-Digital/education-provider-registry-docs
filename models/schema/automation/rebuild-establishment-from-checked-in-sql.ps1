<#
.SYNOPSIS
Rebuilds the transactional Establishment database from checked-in fixtures. No
SQL Server or BAU copy is needed.

.DESCRIPTION
Steps:
  1. Preflight the captured projection and recreate the domain schemas.
  2. Restore accepted schools, associated entities, dictionaries and evidence.
  3. Validate exact table contents, school scope and core model checks.
  4. Explicit -SeedFile runs retain the earlier fixture/discovery workflow.
  5. Restore logical replication to the shared read projection.

To run one step on its own, import EprLocalAutomation and call that step's
function (see README.md).
#>
[CmdletBinding()]
param(
    [string]$PostgresHost = '127.0.0.1',
    [int]$PostgresPort = 5433,
    [string]$PostgresDatabase = 'establishment',
    [string]$PostgresUser = 'postgres',
    [string]$PostgresPassword = $env:PGPASSWORD,
    # Keep the full sanity fixture and add the timeline-focused examples.
    [ValidateNotNullOrEmpty()][string[]]$SeedFile = @('seed-establishment-fixture.sql','seed-reorganisation-fixture.sql'),
    [string]$SnapshotFile,
    [switch]$SkipReplication
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path (Join-Path $PSScriptRoot 'EprLocalAutomation') 'EprLocalAutomation.psm1') -Force

$target = New-PostgresTarget -PostgresHost $PostgresHost -Port $PostgresPort -Database $PostgresDatabase -User $PostgresUser -Password $PostgresPassword
# A captured projection supersedes the older hand-built fixture and derivations.
# Explicit -SeedFile retains the original fixture/approval workflow.
if(-not $SnapshotFile -and -not $PSBoundParameters.ContainsKey('SeedFile')){
    $candidate=Join-Path (Split-Path $PSScriptRoot) 'seed/seed-selected-establishment-fixture.sql'
    if(Test-Path -LiteralPath $candidate){$SnapshotFile=$candidate}
}
if($SnapshotFile){
    if($PSBoundParameters.ContainsKey('SeedFile')){throw 'Supply either -SnapshotFile or -SeedFile.'}
    $manifest=Get-SelectedEstablishmentFixtureManifest -Path $SnapshotFile
    Assert-EstablishmentBuildInputs
    Assert-PostgresConnection -Target $target
    $replication=$null
    try {
        $replication=Start-LocalReplicationRefresh -Target $target -SkipReplication:$SkipReplication
        Reset-EstablishmentSchema -Target $target
        Import-SelectedEstablishmentFixture -Target $target -Path $SnapshotFile
        Test-EstablishmentCoreValidation -Target $target
        Complete-LocalReplicationRefresh -Context $replication
    } catch {
        if($replication.Enabled){Write-Warning 'Static snapshot load or replication recovery failed. Subscriptions may remain paused; correct the failure before rerunning local replication recovery.'}
        throw
    }
    Write-Host "Transactional Establishment rebuilt from accepted migration snapshot: $($manifest.urns.Count) establishments; source-equivalence checks passed." -ForegroundColor Green
    return
}
$sanitySelection = Get-FixtureSelection
$includeExamples=@($SeedFile | Where-Object {[IO.Path]::GetFileName($_) -eq 'seed-reorganisation-fixture.sql'}).Count -gt 0
$selection=$sanitySelection
if($includeExamples){
    $schemaRoot=Split-Path $PSScriptRoot
    foreach($relativePath in @('seed/reorganisation-fixture-selection.json','seed/fixtures/reorganisation-examples-links.csv','seed/fixtures/reorganisation-examples-participants.csv','migration/validate-scripts/validate-static-reorganisation-fixture.sql')){
        if(-not (Test-Path -LiteralPath (Join-Path $schemaRoot $relativePath))){throw "Static reorganisation input missing: $relativePath"}
    }
    $examples=Get-FixtureSelection -Path (Join-Path $schemaRoot 'seed/reorganisation-fixture-selection.json')
    $selection=Get-FixtureSelection -Urn @((@($sanitySelection.Urns)+@($examples.Urns))|Sort-Object -Unique)
}
Assert-EstablishmentBuildInputs -IncludeReferenceSeed -FixtureSeedFile $SeedFile
Assert-PostgresConnection -Target $target
$replication=$null
try {
    $replication=Start-LocalReplicationRefresh -Target $target -SkipReplication:$SkipReplication
    Initialize-EstablishmentDatabase -Target $target -FixtureSeedFile $SeedFile
    Import-CheckedInEstablishmentFixture -Target $target -SeedFile $SeedFile
    if($includeExamples){Import-CheckedInReorganisationExamples -Target $target}
    Invoke-EstablishmentTests -Target $target -Selection $selection -ApprovalUrn $sanitySelection.Urns
    Complete-LocalReplicationRefresh -Context $replication
} catch {
    if($replication.Enabled){Write-Warning 'Static migration or replication recovery failed. Subscriptions may remain paused; correct the failure before rerunning local replication recovery.'}
    throw
}

Write-Host "Transactional Establishment schema rebuilt from static inputs: $($selection.Urns.Count) establishments; sanity approvals and fixture checks passed." -ForegroundColor Green
