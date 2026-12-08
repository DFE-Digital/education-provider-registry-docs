BEGIN;

CREATE TEMP TABLE source_local_authority_gss_mapping_fixture (
    local_authority_code text,
    gss_code text
) ON COMMIT DROP;

\copy source_local_authority_gss_mapping_fixture FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')

UPDATE education_provider.local_authority_area AS la
SET gss_local_authority_code_id = gss.id
FROM source_local_authority_gss_mapping_fixture AS s
JOIN education_provider.gss_local_authority_code AS gss
  ON gss.code = NULLIF(BTRIM(s.gss_code), '')
WHERE la.code = NULLIF(BTRIM(s.local_authority_code), '')::integer
;

COMMIT;
