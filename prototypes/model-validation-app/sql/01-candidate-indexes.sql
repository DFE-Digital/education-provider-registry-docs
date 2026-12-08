-- Candidate indexes for searching and filtering the new model directly.
--
-- Apply to the Read Projection only (read_projection on 5432), after taking a
-- baseline with: dotnet run -- --benchmark --out baseline.csv --explain plans-baseline
-- Indexes on a logical-replication subscriber are local to it. They don't change
-- the publication or the transactional schema.
--
-- Run as a user that can create indexes, outside the app's read-only connection:
--   psql -h 127.0.0.1 -p 5432 -U postgres -d read_projection -f sql/01-candidate-indexes.sql
-- Remove them again with 01-candidate-indexes-drop.sql to compare like for like.

\set ON_ERROR_STOP on

-- Tier 1: lookups with no index today. These paths run on every record page.

-- "Part of group" and group member lists. The only index on membership leads
-- with the membership key, so finding an education provider's groups scans the table.
CREATE INDEX IF NOT EXISTS demo_organisation_group_member_provider
    ON education_provider.organisation_group_member (provider_id);
CREATE INDEX IF NOT EXISTS demo_organisation_group_member_group
    ON education_provider.organisation_group_member (organisation_group_id);

-- A trust's current academies. Existing responsibility indexes lead with the education provider.
CREATE INDEX IF NOT EXISTS demo_provider_responsibility_holder_current
    ON education_provider.provider_responsibility (legal_entity_id, responsibility_type_id)
    WHERE is_current;

-- Governance tab: appointments are found by URN.
CREATE INDEX IF NOT EXISTS demo_governance_appointment_urn
    ON governance.governance_appointment (provider_urn);
CREATE INDEX IF NOT EXISTS demo_office_holder_assignment_appointment
    ON governance.office_holder_assignment (governance_appointment_id);

-- Tier 2: the search box. Name and place searches use ILIKE '%word%', which a
-- B-tree can't serve. Trigram GIN indexes can.
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX IF NOT EXISTS demo_provider_name_trgm
    ON education_provider.provider USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS demo_legal_entity_name_trgm
    ON education_provider.legal_entity USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS demo_organisation_group_name_trgm
    ON education_provider.organisation_group USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS demo_address_town_trgm
    ON education_provider.address USING gin (town gin_trgm_ops);

-- Postcode search compares postcodes without spaces, in upper case.
CREATE INDEX IF NOT EXISTS demo_address_postcode_compact
    ON education_provider.address (upper(replace(postcode, ' ', '')) text_pattern_ops);

-- Identifier searches.
CREATE INDEX IF NOT EXISTS demo_provider_ukprn
    ON education_provider.provider (ukprn);
CREATE INDEX IF NOT EXISTS demo_group_identifier_value_upper
    ON education_provider.group_identifier (upper(value));

-- Sorting A to Z with a page limit.
CREATE INDEX IF NOT EXISTS demo_provider_name_lower
    ON education_provider.provider (lower(name));

-- Tier 3: filter columns. With around 55,000 education providers, PostgreSQL will
-- often prefer a sequential scan and hash joins, so keep these only if the
-- plans show them used for selective filters.
CREATE INDEX IF NOT EXISTS demo_provider_type
    ON education_provider.provider (provider_type_id);
CREATE INDEX IF NOT EXISTS demo_provider_phase
    ON education_provider.provider (education_phase_id);
CREATE INDEX IF NOT EXISTS demo_lifecycle_status
    ON education_provider.provider_lifecycle (provider_status_id);
CREATE INDEX IF NOT EXISTS demo_lifecycle_open_date
    ON education_provider.provider_lifecycle (open_date);
CREATE INDEX IF NOT EXISTS demo_lifecycle_close_date
    ON education_provider.provider_lifecycle (close_date);
CREATE INDEX IF NOT EXISTS demo_geography_local_authority
    ON education_provider.provider_geography (local_authority_area_id);
CREATE INDEX IF NOT EXISTS demo_geography_region
    ON education_provider.provider_geography (government_office_region_id);

ANALYZE education_provider.provider, education_provider.provider_lifecycle, education_provider.provider_geography,
        education_provider.address, education_provider.legal_entity, education_provider.organisation_group,
        education_provider.organisation_group_member, education_provider.provider_responsibility,
        education_provider.group_identifier, governance.governance_appointment, governance.office_holder_assignment;
