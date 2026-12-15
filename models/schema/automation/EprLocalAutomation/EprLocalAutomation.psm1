<#
.SYNOPSIS
Shared functions for rebuilding, loading, testing and exporting the local
Education Provider Registry databases.

.DESCRIPTION
Import this module to run any single step on its own, for example only the
tests. The entry-point scripts in the parent folder import it and run the steps
in order.

    Import-Module ./models/schema/automation/EprLocalAutomation/EprLocalAutomation.psm1
    $target = New-PostgresTarget
    Invoke-ProviderTests -Target $target -Selection (Get-FixtureSelection)

Private/ holds internal helpers. Public/ holds the exported functions, one file
per area. See ../README.md for the full list.
#>

$ErrorActionPreference = 'Stop'

# The schema folder (models/schema) is two levels above this module folder.
$script:SchemaRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

foreach ($folder in @('Private', 'Public')) {
    $folderPath = Join-Path $PSScriptRoot $folder
    foreach ($file in (Get-ChildItem -LiteralPath $folderPath -Filter '*.ps1' | Sort-Object Name)) {
        . $file.FullName
    }
}

Export-ModuleMember -Function @(
    # Connections and run settings
    'New-BauSource'
    'New-PostgresTarget'
    'Assert-PostgresConnection'
    'Start-LocalReplicationRefresh'
    'Complete-LocalReplicationRefresh'
    'Get-FixtureSelection'
    'New-RunWorkspace'
    'Remove-RunWorkspace'

    # Database build
    'Assert-ProviderBuildInputs'
    'Reset-ProviderSchema'
    'Import-ReferenceSeed'
    'Initialize-ProviderDatabase'
    'Resolve-LinkedProviderSelection'
    'Import-ProviderReorganisations'
    'Import-ConfiguredReorganisations'

    # Loading from the local BAU copy
    'Import-BauGovernanceSeed'
    'Import-GovernanceFixture'
    'Import-GeographicReferenceData'
    'Export-BauReferenceData'
    'Import-BauReferenceData'
    'Import-SenReferenceData'
    'Import-LocalAuthorityCouncilFixture'
    'Import-MaintenanceObservationFixture'
    'Import-ProprietorReviewQueue'
    'Import-DevelopmentProviderSeed'
    'Import-ProviderInspections'
    'Import-SpecialPupilCounts'
    'Import-ProviderProprietorReferences'
    'Import-SiteLocations'
    'Import-DevelopmentRelationships'
    'Start-DevelopmentSeedRun'
    'Complete-DevelopmentSeedRun'

    # Checked-in fixtures
    'Import-CheckedInProviderFixture'
    'Import-CheckedInReorganisationExamples'
    'Export-ProviderFixture'
    'Export-SelectedProviderFixture'
    'Get-SelectedProviderFixtureManifest'
    'Import-SelectedProviderFixture'

    # Tests and reports
    'Test-ProviderUrnValidation'
    'Test-ProviderCoreValidation'
    'Test-ProviderApproval'
    'Test-ProviderScope'
    'Invoke-ProviderTests'
    'Invoke-ProviderToolingTests'
)
