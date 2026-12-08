-- Source evidence stays outside the replicated service schemas.
CREATE TABLE IF NOT EXISTS migration.provider_load_reconciliation (
    migration_run_id uuid NOT NULL REFERENCES migration.migration_run,
    urn integer NOT NULL,status_code text,disposition text NOT NULL,reason text,
    PRIMARY KEY(migration_run_id,urn)
);
CREATE TABLE IF NOT EXISTS migration.reorganisation_link_observation (
    migration_run_id uuid NOT NULL REFERENCES migration.migration_run,
    source_link_id integer NOT NULL,urn integer,linked_urn integer,link_type text,
    link_date date,archived integer,source_label text,
    disposition text NOT NULL DEFAULT 'unresolved',reason text,
    provider_reorganisation_id uuid REFERENCES education_provider.provider_reorganisation,
    PRIMARY KEY(migration_run_id,source_link_id)
);
ALTER TABLE migration.reorganisation_link_observation ADD COLUMN IF NOT EXISTS source_label text;
ALTER TABLE migration.reorganisation_link_observation ADD COLUMN IF NOT EXISTS
    provider_association_id uuid REFERENCES education_provider.provider_association;
CREATE INDEX IF NOT EXISTS reorganisation_observation_disposition_idx
ON migration.reorganisation_link_observation(migration_run_id,disposition);
CREATE TABLE IF NOT EXISTS migration.reorganisation_discovery_event (
    migration_run_id uuid NOT NULL REFERENCES migration.migration_run,
    event_key text NOT NULL,pattern text NOT NULL,disposition text NOT NULL,reason text,
    provider_reorganisation_id uuid REFERENCES education_provider.provider_reorganisation,
    evidence jsonb NOT NULL,PRIMARY KEY(migration_run_id,event_key)
);
-- Warnings do not turn a successfully migrated observation into a rejection.
CREATE TABLE IF NOT EXISTS migration.reorganisation_dq_warning (
    migration_run_id uuid NOT NULL REFERENCES migration.migration_run,
    source_link_id integer NOT NULL,
    issue_code text NOT NULL,
    message text NOT NULL,
    provider_reorganisation_id uuid REFERENCES education_provider.provider_reorganisation,
    details jsonb NOT NULL,
    PRIMARY KEY(migration_run_id,source_link_id,issue_code)
);
