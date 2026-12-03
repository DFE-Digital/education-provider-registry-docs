[CmdletBinding()]
param(
    [int]$Port = 5433,
    [string]$Database = 'establishment'
)
$ErrorActionPreference = 'Stop'
$schema = Split-Path (Split-Path $PSScriptRoot)
Import-Module (Join-Path $schema 'automation/EprLocalAutomation/EprLocalAutomation.psm1') -Force
$target = New-PostgresTarget -Port $Port -Database $Database
$work = Join-Path ([IO.Path]::GetTempPath()) ('epr-group-address-loader-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)
$domain = 'epr_group_address_' + [guid]::NewGuid().ToString('N')
$evidence = $domain + '_migration'
$runId = [guid]::NewGuid()
$initialFixture = Join-Path $work 'group-addresses.csv'
$conflictFixture = Join-Path $work 'group-address-conflict.csv'
$testSql = Join-Path $work 'test.sql'

try {
    [IO.File]::WriteAllText($initialFixture, @'
group_uid|scope_urn|source_address_block|address_purpose_code|address_line_1|address_line_2|address_line_3|address_town|address_county|address_postcode|source_county_code
900001|136481|primary|administrative|Wymondham College Golf Links Road|Morley|NULL|Wymondham|NULL|NR18 9SZ|099
900001|136481|contact|contact|Trust House|High Street|NULL|Norwich|Norfolk|NR1 1AA|001
900002|136481|primary|administrative|Federation House|School Road|NULL|Norwich|Norfolk|NR2 2BB|001
'@, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($conflictFixture, @'
group_uid|scope_urn|source_address_block|address_purpose_code|address_line_1|address_line_2|address_line_3|address_town|address_county|address_postcode|source_county_code
900001|136481|primary|administrative|Changed Address|Morley|NULL|Wymondham|NULL|NR18 9SZ|099
'@, [Text.UTF8Encoding]::new($false))

    $loaderTemplate = Get-Content -LiteralPath (Join-Path $schema 'migration/load-development-group-addresses.sql') -Raw
    $loaderTemplate = [regex]::Replace($loaderTemplate, '(?m)^BEGIN;\s*$|^COMMIT;\s*$', '')
    $loaderTemplate = $loaderTemplate.Replace('establishment.', ($domain + '.')).Replace('migration.', ($evidence + '.'))
    $buildLoader = {
        param([string]$Fixture)
        $path = $Fixture.Replace('\', '/').Replace("'", "''")
        $loaderTemplate.Replace('__FIXTURE_PATH__', $path)
    }

    $setup = @"
BEGIN;
CREATE SCHEMA $domain;
CREATE SCHEMA $evidence;
CREATE TABLE $domain.establishment (urn integer PRIMARY KEY);
INSERT INTO $domain.establishment VALUES (136481);
CREATE TABLE $domain.address_purpose (address_purpose_id integer PRIMARY KEY, code text UNIQUE);
INSERT INTO $domain.address_purpose VALUES (2, 'contact'), (3, 'administrative');
CREATE TABLE $domain.group_identifier_type (group_identifier_type_id integer PRIMARY KEY, name text UNIQUE);
INSERT INTO $domain.group_identifier_type VALUES (1, 'Group UID');
CREATE TABLE $domain.group_identifier_issuer (group_identifier_issuer_id integer PRIMARY KEY, name text UNIQUE);
INSERT INTO $domain.group_identifier_issuer VALUES (1, 'GIAS');
CREATE TABLE $domain.legal_entity (legal_entity_id uuid PRIMARY KEY);
CREATE TABLE $domain.establishment_party_role (establishment_party_role_id uuid PRIMARY KEY, legal_entity_id uuid);
CREATE TABLE $domain.organisation_group (organisation_group_id uuid PRIMARY KEY);
CREATE TABLE $domain.group_identifier (
    establishment_party_role_id uuid, organisation_group_id uuid,
    group_identifier_type_id integer, group_identifier_issuer_id integer,
    value text UNIQUE, is_current boolean
);
INSERT INTO $domain.legal_entity VALUES ('00000000-0000-0000-0000-000000000001');
INSERT INTO $domain.establishment_party_role VALUES
    ('00000000-0000-0000-0000-000000000011', '00000000-0000-0000-0000-000000000001');
INSERT INTO $domain.organisation_group VALUES ('00000000-0000-0000-0000-000000000002');
INSERT INTO $domain.group_identifier VALUES
    ('00000000-0000-0000-0000-000000000011', NULL, 1, 1, '900001', true),
    (NULL, '00000000-0000-0000-0000-000000000002', 1, 1, '900002', true);
CREATE TABLE $domain.address (
    address_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    address_line_1 text, address_line_2 text, address_line_3 text,
    town text, county text, postcode text
);
CREATE TABLE $domain.legal_entity_address (
    legal_entity_address_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    legal_entity_id uuid, address_id uuid, address_purpose_id integer, is_current boolean
);
CREATE UNIQUE INDEX test_legal_entity_address_one_current
    ON $domain.legal_entity_address (legal_entity_id, address_purpose_id) WHERE is_current;
CREATE TABLE $domain.organisation_group_address (
    organisation_group_address_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_group_id uuid, address_id uuid, address_purpose_id integer, is_current boolean
);
CREATE UNIQUE INDEX test_organisation_group_address_one_current
    ON $domain.organisation_group_address (organisation_group_id, address_purpose_id) WHERE is_current;
CREATE TABLE $evidence.migration_run (
    migration_run_id uuid PRIMARY KEY, run_type text, source_system text,
    status text, source_database text, notes text
);
INSERT INTO $evidence.migration_run
VALUES ('$runId', 'development-establishment-seed', 'GIAS BAU', 'running', 'gias_bau_test_local', NULL);
CREATE TABLE $evidence.source_snapshot (
    source_snapshot_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    migration_run_id uuid, source_system text, source_database text,
    snapshot_date date, extract_name text
);
CREATE TABLE $evidence.source_record (
    source_record_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_snapshot_id uuid, source_table text, source_key text, source_group_id text, source_urn integer,
    UNIQUE (source_snapshot_id, source_table, source_key)
);
CREATE TABLE $evidence.group_address_evidence (
    source_record_id uuid UNIQUE, legal_entity_id uuid, legal_entity_address_id uuid,
    source_address_block text, raw_source_values jsonb, mapping_decision text, notes text
);
CREATE TABLE $evidence.organisation_group_address_evidence (
    source_record_id uuid UNIQUE, organisation_group_id uuid, organisation_group_address_id uuid,
    source_address_block text, raw_source_values jsonb, mapping_decision text, notes text
);
CREATE TABLE $evidence.relationship_load_error (
    migration_run_id uuid, urn integer, relationship_kind text, error_message text, source_row jsonb
);
SET epr.migration_run_id = '$runId';
"@

    $assertInitial = @'
DO $test$
BEGIN
    IF (SELECT count(*) FROM __DOMAIN__.legal_entity_address WHERE is_current) <> 2
       OR (SELECT count(*) FROM __DOMAIN__.organisation_group_address WHERE is_current) <> 1 THEN
        RAISE EXCEPTION 'Primary/contact blocks did not create the expected legal-entity and group associations';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM __DOMAIN__.legal_entity_address link
        JOIN __DOMAIN__.address address USING (address_id)
        WHERE link.address_purpose_id = 3
          AND address.address_line_1 = 'Wymondham College Golf Links Road'
          AND address.town = 'Wymondham'
          AND address.county IS NULL
          AND address.postcode = 'NR18 9SZ'
    ) THEN
        RAISE EXCEPTION 'Primary block or unresolved county sentinel was mapped incorrectly';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM __EVIDENCE__.group_address_evidence
        WHERE raw_source_values->>'source_county_code' = '099'
          AND mapping_decision = 'primary-mapped-to-administrative'
    ) THEN
        RAISE EXCEPTION 'Source county code or administrative mapping was not retained as evidence';
    END IF;
END
$test$;
'@
    $assertIdempotent = @'
DO $test$
BEGIN
    IF (SELECT count(*) FROM __DOMAIN__.legal_entity_address WHERE is_current) <> 2
       OR (SELECT count(*) FROM __DOMAIN__.organisation_group_address WHERE is_current) <> 1 THEN
        RAISE EXCEPTION 'Replaying identical address data created duplicate current associations';
    END IF;
END
$test$;
'@
    $assertConflict = @'
DO $test$
BEGIN
    IF (SELECT count(*) FROM __DOMAIN__.legal_entity_address WHERE is_current AND address_purpose_id = 3) <> 1
       OR (SELECT address.address_line_1
           FROM __DOMAIN__.legal_entity_address link JOIN __DOMAIN__.address address USING (address_id)
           WHERE link.is_current AND link.address_purpose_id = 3) <> 'Wymondham College Golf Links Road'
       OR (SELECT count(*) FROM __EVIDENCE__.relationship_load_error WHERE relationship_kind = 'group-address') <> 1 THEN
        RAISE EXCEPTION 'Conflicting address was not logged without replacing the current address';
    END IF;
END
$test$;
'@
    $assertInitial = $assertInitial.Replace('__DOMAIN__', $domain).Replace('__EVIDENCE__', $evidence)
    $assertIdempotent = $assertIdempotent.Replace('__DOMAIN__', $domain)
    $assertConflict = $assertConflict.Replace('__DOMAIN__', $domain).Replace('__EVIDENCE__', $evidence)
    $script = $setup +
        "`n" + (& $buildLoader $initialFixture) +
        "`n" + $assertInitial +
        "`nDROP TABLE development_group_address_source;`n" +
        (& $buildLoader $initialFixture) +
        "`n" + $assertIdempotent +
        "`nDROP TABLE development_group_address_source;`n" +
        (& $buildLoader $conflictFixture) +
        "`n" + $assertConflict +
        "`nROLLBACK;`n"
    [IO.File]::WriteAllText($testSql, $script, [Text.UTF8Encoding]::new($false))
    $module = Get-Module EprLocalAutomation
    & $module {
        param($Target, $File)
        Invoke-Psql -Target $Target -File $File -FailureMessage 'Development group address loader test failed'
    } $target $testSql
    'PASS: legal-entity and organisation-group addresses, contact purpose, idempotency and conflict handling; all database writes rolled back.'
}
finally {
    foreach ($path in @($initialFixture, $conflictFixture, $testSql)) {
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
    }
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Force }
}
