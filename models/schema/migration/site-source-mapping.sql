-- Import identity only: do not infer shared physical sites from names or coordinates.
CREATE TABLE migration.site_source_mapping (
    source_table text NOT NULL,
    source_record_key text NOT NULL,
    provider_id uuid NOT NULL REFERENCES education_provider.provider(provider_id),
    site_id uuid NOT NULL REFERENCES education_provider.site(site_id),
    record_number integer,
    source_uprn text,
    is_current boolean NOT NULL DEFAULT true,
    PRIMARY KEY(source_table,source_record_key)
);
