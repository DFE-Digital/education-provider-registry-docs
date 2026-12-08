-- Development-only group address projection. Blank blocks are not turned into
-- address associations; source dates are unknown and are not inferred.
BEGIN;
CREATE TEMP TABLE development_group_address_source (
    group_uid text NOT NULL,
    scope_urn integer NOT NULL,
    source_address_block text NOT NULL,
    address_purpose_code text NOT NULL,
    address_line_1 text,
    address_line_2 text,
    address_line_3 text,
    address_town text,
    address_county text,
    address_postcode text,
    source_county_code text
) ON COMMIT DROP;
\copy development_group_address_source FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')
DELETE FROM development_group_address_source staged
WHERE NOT EXISTS (
    SELECT 1
    FROM education_provider.group_identifier identifier
    JOIN education_provider.group_identifier_type identifier_type USING (group_identifier_type_id)
    JOIN education_provider.group_identifier_issuer issuer USING (group_identifier_issuer_id)
    WHERE identifier_type.name = 'Group UID'
      AND issuer.name = 'GIAS'
      AND identifier.value = staged.group_uid
);
CREATE UNIQUE INDEX ON development_group_address_source (group_uid, address_purpose_code);
ANALYZE development_group_address_source;

DO $$
DECLARE
    src record;
    run_id uuid := NULLIF(current_setting('epr.migration_run_id', true), '')::uuid;
    snapshot_id uuid;
    source_database_name text;
    entity_id uuid;
    group_owner_id uuid;
    purpose_id integer;
    address_id uuid;
    address_use_id uuid;
    source_record_id uuid;
    existing record;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM migration.migration_run
        WHERE migration_run_id = run_id
          AND run_type = 'development-provider-seed'
          AND source_system = 'GIAS BAU'
          AND status = 'running'
    ) THEN
        RAISE EXCEPTION 'Development group address load requires a running development seed run';
    END IF;

    IF EXISTS (SELECT 1 FROM development_group_address_source) THEN
        SELECT source_database INTO STRICT source_database_name
        FROM migration.migration_run WHERE migration_run_id = run_id;
        INSERT INTO migration.source_snapshot (
            migration_run_id, source_system, source_database, snapshot_date, extract_name
        ) VALUES (
            run_id, 'GIAS BAU', source_database_name, CURRENT_DATE, 'development-group-addresses'
        ) RETURNING source_snapshot_id INTO snapshot_id;
    END IF;

    FOR src IN
        SELECT * FROM development_group_address_source
        ORDER BY group_uid, address_purpose_code
    LOOP
        BEGIN
            IF src.source_address_block NOT IN ('primary', 'contact')
               OR (src.source_address_block = 'primary' AND src.address_purpose_code <> 'administrative')
               OR (src.source_address_block = 'contact' AND src.address_purpose_code <> 'contact')
               OR (src.address_line_1 IS NULL AND src.address_line_2 IS NULL
                   AND src.address_line_3 IS NULL AND src.address_town IS NULL
                   AND src.address_county IS NULL AND src.address_postcode IS NULL) THEN
                RAISE EXCEPTION 'Invalid or blank group address block';
            END IF;

            SELECT address_purpose_id INTO STRICT purpose_id
            FROM education_provider.address_purpose
            WHERE code = src.address_purpose_code;

            SELECT role.legal_entity_id, identifier.organisation_group_id
            INTO entity_id, group_owner_id
            FROM education_provider.group_identifier identifier
            JOIN education_provider.group_identifier_type identifier_type USING (group_identifier_type_id)
            JOIN education_provider.group_identifier_issuer issuer USING (group_identifier_issuer_id)
            LEFT JOIN education_provider.provider_party_role role
              ON role.provider_party_role_id = identifier.provider_party_role_id
            WHERE identifier_type.name = 'Group UID'
              AND issuer.name = 'GIAS'
              AND identifier.is_current
              AND identifier.value = src.group_uid;

            IF NOT FOUND OR (entity_id IS NULL AND group_owner_id IS NULL)
               OR (entity_id IS NOT NULL AND group_owner_id IS NOT NULL) THEN
                RAISE EXCEPTION 'Group UID % has no single current model owner', src.group_uid;
            END IF;

            IF entity_id IS NOT NULL THEN
                SELECT link.legal_entity_address_id AS use_id, address.address_id,
                       address.address_line_1, address.address_line_2, address.address_line_3,
                       address.town, address.county, address.postcode
                INTO existing
                FROM education_provider.legal_entity_address link
                JOIN education_provider.address address USING (address_id)
                WHERE link.legal_entity_id = entity_id
                  AND link.address_purpose_id = purpose_id
                  AND link.is_current;

                IF FOUND THEN
                    IF ROW(existing.address_line_1, existing.address_line_2, existing.address_line_3,
                           existing.town, existing.county, existing.postcode)
                       IS DISTINCT FROM
                       ROW(src.address_line_1, src.address_line_2, src.address_line_3,
                           src.address_town, src.address_county, src.address_postcode) THEN
                        RAISE EXCEPTION 'Conflicting current % address for legal entity owned by group UID %',
                            src.address_purpose_code, src.group_uid;
                    END IF;
                    address_id := existing.address_id;
                    address_use_id := existing.use_id;
                ELSE
                    INSERT INTO education_provider.address AS inserted_address (
                        address_line_1, address_line_2, address_line_3, town, county, postcode
                    ) VALUES (
                        src.address_line_1, src.address_line_2, src.address_line_3,
                        src.address_town, src.address_county, src.address_postcode
                    ) RETURNING inserted_address.address_id INTO address_id;
                    INSERT INTO education_provider.legal_entity_address (
                        legal_entity_id, address_id, address_purpose_id, is_current
                    ) VALUES (entity_id, address_id, purpose_id, true)
                    RETURNING legal_entity_address_id INTO address_use_id;
                END IF;
            ELSE
                SELECT link.organisation_group_address_id AS use_id, address.address_id,
                       address.address_line_1, address.address_line_2, address.address_line_3,
                       address.town, address.county, address.postcode
                INTO existing
                FROM education_provider.organisation_group_address link
                JOIN education_provider.address address USING (address_id)
                WHERE link.organisation_group_id = group_owner_id
                  AND link.address_purpose_id = purpose_id
                  AND link.is_current;

                IF FOUND THEN
                    IF ROW(existing.address_line_1, existing.address_line_2, existing.address_line_3,
                           existing.town, existing.county, existing.postcode)
                       IS DISTINCT FROM
                       ROW(src.address_line_1, src.address_line_2, src.address_line_3,
                           src.address_town, src.address_county, src.address_postcode) THEN
                        RAISE EXCEPTION 'Conflicting current % address for organisation group UID %',
                            src.address_purpose_code, src.group_uid;
                    END IF;
                    address_id := existing.address_id;
                    address_use_id := existing.use_id;
                ELSE
                    INSERT INTO education_provider.address AS inserted_address (
                        address_line_1, address_line_2, address_line_3, town, county, postcode
                    ) VALUES (
                        src.address_line_1, src.address_line_2, src.address_line_3,
                        src.address_town, src.address_county, src.address_postcode
                    ) RETURNING inserted_address.address_id INTO address_id;
                    INSERT INTO education_provider.organisation_group_address (
                        organisation_group_id, address_id, address_purpose_id, is_current
                    ) VALUES (group_owner_id, address_id, purpose_id, true)
                    RETURNING organisation_group_address_id INTO address_use_id;
                END IF;
            END IF;

            INSERT INTO migration.source_record (
                source_snapshot_id, source_table, source_key, source_group_id, source_urn
            ) VALUES (
                snapshot_id, 'dbo.EstablishmentGroup',
                src.group_uid || ':' || src.source_address_block, src.group_uid, src.scope_urn
            ) ON CONFLICT DO NOTHING;
            SELECT source_record.source_record_id INTO STRICT source_record_id
            FROM migration.source_record source_record
            WHERE source_record.source_snapshot_id = snapshot_id
              AND source_record.source_table = 'dbo.EstablishmentGroup'
              AND source_record.source_key = src.group_uid || ':' || src.source_address_block;

            IF entity_id IS NOT NULL THEN
                INSERT INTO migration.group_address_evidence (
                    source_record_id, legal_entity_id, legal_entity_address_id,
                    source_address_block, raw_source_values, mapping_decision, notes
                ) VALUES (
                    source_record_id, entity_id, address_use_id, src.source_address_block,
                    to_jsonb(src),
                    CASE src.source_address_block
                        WHEN 'primary' THEN 'primary-mapped-to-administrative'
                        ELSE 'contact-mapped-to-contact'
                    END,
                    'BAU address dates are unknown; no dates were inferred.'
                ) ON CONFLICT DO NOTHING;
            ELSE
                INSERT INTO migration.organisation_group_address_evidence (
                    source_record_id, organisation_group_id, organisation_group_address_id,
                    source_address_block, raw_source_values, mapping_decision, notes
                ) VALUES (
                    source_record_id, group_owner_id, address_use_id, src.source_address_block,
                    to_jsonb(src),
                    CASE src.source_address_block
                        WHEN 'primary' THEN 'primary-mapped-to-administrative'
                        ELSE 'contact-mapped-to-contact'
                    END,
                    'BAU address dates are unknown; no dates were inferred.'
                ) ON CONFLICT DO NOTHING;
            END IF;
        EXCEPTION WHEN data_exception OR integrity_constraint_violation OR raise_exception THEN
            INSERT INTO migration.relationship_load_error (
                migration_run_id, urn, relationship_kind, error_message, source_row
            ) VALUES (
                run_id, src.scope_urn, 'group-address', '[' || SQLSTATE || '] ' || SQLERRM, to_jsonb(src)
            );
        END;
    END LOOP;

    UPDATE migration.migration_run
    SET notes = (coalesce(notes::jsonb, '{}'::jsonb) || jsonb_build_object('group_addresses',
        jsonb_build_object(
            'attempted', (SELECT count(*) FROM development_group_address_source),
            'loaded', CASE WHEN snapshot_id IS NULL THEN 0 ELSE
                (SELECT count(*) FROM migration.group_address_evidence evidence
                 JOIN migration.source_record source_record USING (source_record_id)
                 WHERE source_record.source_snapshot_id = snapshot_id)
                + (SELECT count(*) FROM migration.organisation_group_address_evidence evidence
                   JOIN migration.source_record source_record USING (source_record_id)
                   WHERE source_record.source_snapshot_id = snapshot_id)
                END,
            'skipped', (SELECT count(*) FROM migration.relationship_load_error
                        WHERE migration_run_id = run_id AND relationship_kind = 'group-address')
        )))::text
    WHERE migration_run_id = run_id;
END $$;
COMMIT;
