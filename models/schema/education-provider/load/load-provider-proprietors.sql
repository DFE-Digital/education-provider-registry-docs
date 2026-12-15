BEGIN;
CREATE TEMP TABLE source_proprietor (
    source_record_key text PRIMARY KEY,urn integer NOT NULL,
    name text NOT NULL CHECK (btrim(name)<>''),source_observed_date date NOT NULL
) ON COMMIT DROP;
\copy source_proprietor FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')
INSERT INTO education_provider.provider_proprietor_reference(provider_id,source_record_key,name,source_observed_date)
SELECT p.provider_id,s.source_record_key,s.name,s.source_observed_date
FROM source_proprietor s JOIN education_provider.provider p USING(urn)
ON CONFLICT(source_record_key) DO UPDATE SET
    provider_id=excluded.provider_id,name=excluded.name,source_observed_date=excluded.source_observed_date;
DELETE FROM education_provider.provider_proprietor_reference r
WHERE NOT EXISTS (SELECT 1 FROM source_proprietor s JOIN education_provider.provider p USING(urn)
                  WHERE s.source_record_key=r.source_record_key AND p.provider_id=r.provider_id);
COMMIT;
