BEGIN;
CREATE TEMP TABLE source_site_location (
    urn integer NOT NULL,site_kind text NOT NULL CHECK(site_kind IN ('main','additional')),
    source_record_key text NOT NULL CHECK(btrim(source_record_key)<>''),record_number integer,
    site_name text,address_line_1 text,address_line_2 text,address_line_3 text,
    town text,county text,postcode text,uprn text,easting integer,northing integer,
    PRIMARY KEY(site_kind,source_record_key)
) ON COMMIT DROP;
\copy source_site_location FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')

-- The provider loader owns main-site identity and postal values.
UPDATE education_provider.site site SET easting=s.easting,northing=s.northing
FROM source_site_location s JOIN education_provider.provider p USING(urn)
JOIN education_provider.provider_to_site link ON link.provider_id=p.provider_id AND link.is_main_site
WHERE s.site_kind='main' AND site.site_id=link.site_id;

DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM source_site_location s JOIN education_provider.provider p USING(urn)
           JOIN migration.site_source_mapping m ON m.source_table='dbo.EstablishmentAdditionalAddresses'
            AND m.source_record_key=s.source_record_key
           WHERE s.site_kind='additional' AND m.provider_id<>p.provider_id) THEN
   RAISE EXCEPTION 'Additional source site changed provider; review its identity before importing';
 END IF;
END $$;

CREATE TEMP TABLE additional_site ON COMMIT DROP AS
SELECT s.*,p.provider_id,coalesce(m.site_id,gen_random_uuid()) AS site_id,
       coalesce(site.address_id,gen_random_uuid()) AS address_id
FROM source_site_location s JOIN education_provider.provider p USING(urn)
LEFT JOIN migration.site_source_mapping m ON m.source_table='dbo.EstablishmentAdditionalAddresses'
 AND m.source_record_key=s.source_record_key
LEFT JOIN education_provider.site site ON site.site_id=m.site_id
WHERE s.site_kind='additional';

INSERT INTO education_provider.address(address_id,address_line_1,address_line_2,address_line_3,town,county,postcode)
SELECT address_id,address_line_1,address_line_2,address_line_3,town,county,postcode FROM additional_site
ON CONFLICT(address_id) DO UPDATE SET
 address_line_1=excluded.address_line_1,address_line_2=excluded.address_line_2,address_line_3=excluded.address_line_3,
 town=excluded.town,county=excluded.county,postcode=excluded.postcode;
INSERT INTO education_provider.site(site_id,address_id,site_name,uprn,easting,northing)
SELECT site_id,address_id,site_name,
 CASE WHEN btrim(uprn) ~ '^[0-9]{1,19}$' THEN
   CASE WHEN btrim(uprn)::numeric<=9223372036854775807 THEN btrim(uprn)::bigint END
 END,easting,northing FROM additional_site
ON CONFLICT(site_id) DO UPDATE SET address_id=excluded.address_id,site_name=excluded.site_name,
 uprn=excluded.uprn,easting=excluded.easting,northing=excluded.northing;
INSERT INTO education_provider.provider_to_site(provider_id,site_id,is_main_site)
SELECT provider_id,site_id,false FROM additional_site
ON CONFLICT(provider_id,site_id) DO NOTHING;
INSERT INTO migration.site_source_mapping(source_table,source_record_key,provider_id,site_id,record_number,source_uprn)
SELECT 'dbo.EstablishmentAdditionalAddresses',source_record_key,provider_id,site_id,record_number,uprn FROM additional_site
ON CONFLICT(source_table,source_record_key) DO UPDATE SET record_number=excluded.record_number,source_uprn=excluded.source_uprn,is_current=true;

DO $$ DECLARE missing_count integer; BEGIN
 SELECT count(*) INTO missing_count FROM additional_site s JOIN education_provider.site site USING(site_id)
 WHERE nullif(btrim(s.uprn),'') IS NOT NULL AND site.uprn IS NULL;
 IF missing_count>0 THEN
   RAISE NOTICE '% additional-site UPRNs are not representable as numeric IDs; raw values retained in migration.site_source_mapping.source_uprn',missing_count;
 END IF;
END $$;

-- Retain source identity if a removed row later reappears; do not delete a physical site.
DELETE FROM education_provider.provider_to_site link USING migration.site_source_mapping m
WHERE m.source_table='dbo.EstablishmentAdditionalAddresses' AND link.provider_id=m.provider_id
 AND link.site_id=m.site_id AND NOT link.is_main_site
 AND NOT EXISTS(SELECT 1 FROM additional_site s WHERE s.source_record_key=m.source_record_key);
UPDATE migration.site_source_mapping m SET is_current=false
WHERE m.source_table='dbo.EstablishmentAdditionalAddresses'
 AND NOT EXISTS(SELECT 1 FROM additional_site s WHERE s.source_record_key=m.source_record_key);
COMMIT;
