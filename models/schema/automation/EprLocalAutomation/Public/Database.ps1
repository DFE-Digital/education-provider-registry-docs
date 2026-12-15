# Building the local databases: schemas and reference seed data.

function Assert-ProviderBuildInputs {
    # Resolve and check every requested input before any destructive reset.
    param([switch]$IncludeReferenceSeed, [string[]]$FixtureSeedFile = @())

    $paths = @(
        (Get-SchemaPath 'education-provider/education-provider-schema.sql'),
        (Get-SchemaPath 'education-provider/transforms/inspectorates-from-bau.sql'),
        (Get-SchemaPath 'education-provider/transforms/provider-inspections-from-bau.sql'),
        (Get-SchemaPath 'education-provider/load/load-provider-inspections.sql'),
        (Get-SchemaPath 'education-provider/transforms/special-pupil-counts-from-bau.sql'),
        (Get-SchemaPath 'education-provider/load/load-special-pupil-counts.sql'),
        (Get-SchemaPath 'education-provider/transforms/provider-proprietors-from-bau.sql'),
        (Get-SchemaPath 'education-provider/load/load-provider-proprietors.sql'),
        (Get-SchemaPath 'education-provider/transforms/site-locations-from-bau.sql'),
        (Get-SchemaPath 'education-provider/load/load-site-locations.sql'),
        (Get-SchemaPath 'migration/site-source-mapping.sql'),
        (Get-SchemaPath 'education-provider/transforms/reference-data-from-bau.sql'),
        (Get-SchemaPath 'education-provider/load/load-reference-data-fixture.sql'),
        (Get-SchemaPath 'seed/seed-target-reference-data.sql'),
        (Get-SchemaPath 'seed/seed-academy-trust-reference-data.sql'),
        (Get-SchemaPath 'seed/seed-address-purposes.sql'),
        (Get-SchemaPath 'seed/seed-reorganisation-reference-data.sql'),
        (Get-SchemaPath 'migration/reorganisation-discovery-schema.sql'),
        (Get-SchemaPath 'migration/discover-provider-reorganisations.sql'),
        (Get-SchemaPath 'education-provider/transforms/all-reorganisation-links-from-bau.sql'),
        (Get-SchemaPath 'education-provider/transforms/all-reorganisation-participants-from-bau.sql'),
        (Get-SchemaPath 'migration/load-reviewed-reorganisation.sql'),
        (Get-SchemaPath 'education-provider/transforms/reorganisation-links-from-bau.sql'),
        (Get-SchemaPath 'education-provider/transforms/reorganisation-participants-from-bau.sql'),
        (Get-SchemaPath 'education-provider/transforms/linked-provider-selection-from-bau.sql'),
        (Get-SchemaPath 'migration/migration-schema.sql'),
        (Get-SchemaPath 'migration/load-development-provider-seed.sql'),
        (Get-SchemaPath 'migration/prepare-development-providers.sql'),
        (Get-SchemaPath 'migration/apply-development-provider-batch.sql'),
        (Get-SchemaPath 'education-provider/transforms/development-provider-counts-from-bau.sql'),
        (Get-SchemaPath 'migration/load-development-party-relationships.sql'),
        (Get-SchemaPath 'education-provider/transforms/development-group-addresses-from-bau.sql'),
        (Get-SchemaPath 'migration/load-development-group-addresses.sql'),
        (Get-SchemaPath 'migration/load-development-provider-sen.sql'),
        (Get-SchemaPath 'migration/load-development-organisation-groups.sql'),
        (Get-SchemaPath 'migration/load-development-maintenance-observations.sql'),
        (Get-SchemaPath 'migration/maintenance-derivation.sql'),
        (Get-SchemaPath 'migration/proprietor-extensions.sql'),
        (Get-SchemaPath 'migration/council-reorganisation.sql'),
        (Get-SchemaPath 'migration/group-address-evidence-schema.sql')
    )
        $paths+=@((Get-SchemaPath 'seed/seed-stage-4-proprietor-review.sql'),
            (Get-SchemaPath 'education-provider/load/load-maintenance-responsibility-fixture.sql'),
            (Get-SchemaPath 'education-provider/transforms/maintenance-responsibility-from-bau.sql'))
    if ($IncludeReferenceSeed) {
        $paths += @(
            (Get-SchemaPath 'seed/seed-reference-data.sql'),
            (Get-SchemaPath 'seed/seed-sen-reference-data.sql')
        )
    }
    if ($FixtureSeedFile.Count -gt 0) {
        foreach ($file in $FixtureSeedFile) {
            $paths += if ([System.IO.Path]::IsPathRooted($file)) { $file } else { Get-SchemaPath "seed/$file" }
        }
        $paths += Get-SchemaPath 'seed/seed-migration-evidence.sql'
        $paths += Get-SchemaPath 'seed/fixtures/maintenance-source-observations.csv'
    }
    Assert-FileExists -Path $paths
    Assert-LocalAuthorityCouncilSeed
}

function Reset-ProviderSchema {
    <#
    .SYNOPSIS
    Drops and recreates the provider and migration schemas. All data in
    them is lost.
    #>
    param([Parameter(Mandatory)]$Target,
          [switch]$IncludeReferenceSeed, [string[]]$FixtureSeedFile = @())

    Assert-ProviderBuildInputs -IncludeReferenceSeed:$IncludeReferenceSeed -FixtureSeedFile $FixtureSeedFile
    Assert-CouncilEventResetAllowed -Target $Target
    Write-Step 'Recreating the education provider schema'
    Invoke-Psql -Target $Target -Command 'DROP SCHEMA IF EXISTS education_provider CASCADE;' -FailureMessage 'Provider schema reset failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'education-provider/education-provider-schema.sql') -FailureMessage 'Provider schema creation failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-reorganisation-reference-data.sql') -FailureMessage 'Reorganisation reference seed failed'

    Write-Step 'Recreating the migration schema'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/migration-schema.sql') -FailureMessage 'Migration schema rebuild failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/reorganisation-discovery-schema.sql') -FailureMessage 'Discovery evidence schema failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/site-source-mapping.sql') -FailureMessage 'Site source mapping schema failed'
}

function Import-ReferenceSeed {
    <#
    .SYNOPSIS
    Loads the checked-in reference data: the shared reference seed and the
    academy-trust controlled values.
    #>
    param([Parameter(Mandatory)]$Target,[switch]$TargetOwnedOnly)

    if ($TargetOwnedOnly) {
        Write-Step 'Loading target-owned reference values'
    } else {
        Write-Step 'Loading the checked-in reference seed'
        Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-reference-data.sql') -FailureMessage 'Reference-data seed failed'
        Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-sen-reference-data.sql') -FailureMessage 'SEN reference-data seed failed'
    }

    Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-target-reference-data.sql') -FailureMessage 'Target-owned reference seed failed'

    Write-Step 'Loading the academy-trust reference seed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-academy-trust-reference-data.sql') -FailureMessage 'Academy-trust reference-data seed failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-address-purposes.sql') -FailureMessage 'Address-purpose seed failed'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/sync-reference-sequences.sql') -FailureMessage 'Reference sequence synchronisation failed'
}

function Initialize-ProviderDatabase {
    <#
    .SYNOPSIS
    Recreates the provider and migration schemas and loads reference data,
    ready for provider data to be loaded.
    #>
    param([Parameter(Mandatory)]$Target,[switch]$FromBau,
          [string[]]$FixtureSeedFile = @())

    Reset-ProviderSchema -Target $Target -IncludeReferenceSeed:(-not $FromBau) -FixtureSeedFile $FixtureSeedFile
    Import-ReferenceSeed -Target $Target -TargetOwnedOnly:$FromBau
}
