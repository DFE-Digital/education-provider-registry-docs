-- Removes the candidate indexes, to compare timings with and without them.
-- The pg_trgm extension is left in place.
\set ON_ERROR_STOP on
DROP INDEX IF EXISTS education_provider.demo_organisation_group_member_provider;
DROP INDEX IF EXISTS education_provider.demo_organisation_group_member_group;
DROP INDEX IF EXISTS education_provider.demo_provider_responsibility_holder_current;
DROP INDEX IF EXISTS governance.demo_governance_appointment_urn;
DROP INDEX IF EXISTS governance.demo_office_holder_assignment_appointment;
DROP INDEX IF EXISTS education_provider.demo_provider_name_trgm;
DROP INDEX IF EXISTS education_provider.demo_legal_entity_name_trgm;
DROP INDEX IF EXISTS education_provider.demo_organisation_group_name_trgm;
DROP INDEX IF EXISTS education_provider.demo_address_town_trgm;
DROP INDEX IF EXISTS education_provider.demo_address_postcode_compact;
DROP INDEX IF EXISTS education_provider.demo_provider_ukprn;
DROP INDEX IF EXISTS education_provider.demo_group_identifier_value_upper;
DROP INDEX IF EXISTS education_provider.demo_provider_name_lower;
DROP INDEX IF EXISTS education_provider.demo_provider_type;
DROP INDEX IF EXISTS education_provider.demo_provider_phase;
DROP INDEX IF EXISTS education_provider.demo_lifecycle_status;
DROP INDEX IF EXISTS education_provider.demo_lifecycle_open_date;
DROP INDEX IF EXISTS education_provider.demo_lifecycle_close_date;
DROP INDEX IF EXISTS education_provider.demo_geography_local_authority;
DROP INDEX IF EXISTS education_provider.demo_geography_region;
