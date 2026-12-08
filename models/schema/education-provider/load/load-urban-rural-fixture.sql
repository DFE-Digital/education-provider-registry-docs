BEGIN;
CREATE TEMP TABLE source_urban_rural_fixture (code text, name text) ON COMMIT DROP;
\copy source_urban_rural_fixture FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM source_urban_rural_fixture WHERE NULLIF(BTRIM(code), '') IS NOT NULL AND NULLIF(BTRIM(name), '') IS NULL) THEN
        RAISE EXCEPTION 'Urban/rural fixture contains a code without a name';
    END IF;
END;
$$;
INSERT INTO education_provider.urban_rural (code, name)
SELECT BTRIM(code), BTRIM(name)
FROM source_urban_rural_fixture
WHERE NULLIF(BTRIM(code), '') IS NOT NULL
ORDER BY BTRIM(code)
ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name;
COMMIT;
