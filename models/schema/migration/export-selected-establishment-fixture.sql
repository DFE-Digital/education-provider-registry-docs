-- Read-only, consistent capture of the accepted (potentially lossy) projection.
-- urns is a validated comma-separated integer list supplied by the automation.
CREATE TEMP TABLE fixture_urn(urn integer PRIMARY KEY);
CREATE TEMP TABLE fixture_row(rel oid, tid tid, PRIMARY KEY(rel,tid));
CREATE TEMP TABLE fixture_table AS
SELECT c.oid rel, n.nspname, c.relname, false emitted
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname IN ('establishment','migration') AND c.relkind='r';
CREATE TEMP TABLE fixture_fk AS
SELECT f.conrelid child, f.confrelid parent, f.condeferrable,
       string_agg(format('c.%I = p.%I',ca.attname,pa.attname),' AND ' ORDER BY k.i) predicate
FROM pg_constraint f
JOIN fixture_table ch ON ch.rel=f.conrelid
JOIN fixture_table pr ON pr.rel=f.confrelid
CROSS JOIN LATERAL generate_subscripts(f.conkey,1) k(i)
JOIN pg_attribute ca ON ca.attrelid=f.conrelid AND ca.attnum=f.conkey[k.i]
JOIN pg_attribute pa ON pa.attrelid=f.confrelid AND pa.attnum=f.confkey[k.i]
WHERE f.contype='f'
GROUP BY f.oid,f.conrelid,f.confrelid,f.condeferrable;
CREATE TEMP TABLE fixture_output(seq bigint GENERATED ALWAYS AS IDENTITY,line text);
CREATE TEMP TABLE fixture_counts(name text,rows bigint,digest text);

BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL timezone = 'UTC';
SET LOCAL datestyle = 'ISO, YMD';
INSERT INTO fixture_urn SELECT unnest(string_to_array(:'urns', ',')::integer[]);

INSERT INTO fixture_row
SELECT e.tableoid,e.ctid FROM establishment.establishment e JOIN fixture_urn u USING(urn);
DO $$
DECLARE edge record; t record; delta integer; added integer; missing text;
BEGIN
 SELECT string_agg(u.urn::text,', ' ORDER BY u.urn) INTO missing
 FROM fixture_urn u LEFT JOIN establishment.establishment e USING(urn) WHERE e.urn IS NULL;
 IF missing IS NOT NULL THEN RAISE EXCEPTION 'Fixture establishments missing from migrated output: %',missing; END IF;

 LOOP
   added:=0;
   FOR edge IN SELECT fk.*,ch.nspname child_schema,ch.relname child_name,
                          pr.nspname parent_schema,pr.relname parent_name
     FROM fixture_fk fk JOIN fixture_table ch ON ch.rel=fk.child JOIN fixture_table pr ON pr.rel=fk.parent LOOP
     -- All referenced parents: identities, reference values and audit lineage.
     EXECUTE format('INSERT INTO fixture_row SELECT p.tableoid,p.ctid FROM %s c JOIN fixture_row r ON r.rel=c.tableoid AND r.tid=c.ctid JOIN %s p ON %s ON CONFLICT DO NOTHING',
         edge.child::regclass,edge.parent::regclass,edge.predicate);
     GET DIAGNOSTICS delta=ROW_COUNT; added:=added+delta;

     -- Reverse only ownership edges. In particular, never expand a shared
     -- trust/group to its other establishments or an audit run to all its rows.
     IF edge.parent_name='establishment' AND edge.parent_schema='establishment'
       OR edge.child_schema='establishment' AND (
         edge.parent_name IN ('legal_entity','person','establishment_party_role','organisation_group')
           AND edge.child_name IN ('organisation_identifier','legal_entity_sole_trader','legal_entity_partner',
             'establishment_party_role','academy_trust_classification','group_identifier',
             'legal_entity_address','organisation_group_address')
         OR edge.parent_name='education_admissions_and_provision' AND edge.child_name='statutory_age_range'
         OR edge.parent_name='specialist_provision' AND edge.child_name IN ('resourced_provision','sen_unit_provision')
         OR edge.parent_name='organisation_group_member' AND edge.child_name='organisation_group_member_lead_period'
         OR edge.parent_name='establishment_reorganisation' AND edge.child_name='reorganisation_participant'
         OR edge.parent_name='reorganisation_participant' AND edge.child_name='reorganisation_effect'
         OR edge.parent_name='local_authority_area' AND edge.child_name IN ('local_authority_area_contact','local_authority_area_government_office_region','local_authority_area_council_period')
       )
       OR edge.child_schema='migration' AND edge.parent_schema='establishment'
          AND edge.parent_name IN ('legal_entity','person','establishment_party_role','academy_trust_classification',
            'establishment_responsibility','organisation_group','organisation_group_member','legal_entity_address',
            'organisation_group_address','establishment_reorganisation','establishment_association')
       OR edge.child_schema='migration' AND edge.parent_name='source_record'
          AND edge.child_name IN ('identity_resolution','proprietor_fact_evidence')
     THEN
       EXECUTE format('INSERT INTO fixture_row SELECT c.tableoid,c.ctid FROM %s p JOIN fixture_row r ON r.rel=p.tableoid AND r.tid=p.ctid JOIN %s c ON %s ON CONFLICT DO NOTHING',
           edge.parent::regclass,edge.child::regclass,edge.predicate);
       GET DIAGNOSTICS delta=ROW_COUNT; added:=added+delta;
     END IF;
   END LOOP;
   -- Include evidence for any predecessor added while completing an event.
   INSERT INTO fixture_urn SELECT e.urn FROM establishment.establishment e
   JOIN fixture_row r ON r.rel=e.tableoid AND r.tid=e.ctid ON CONFLICT DO NOTHING;
   GET DIAGNOSTICS delta=ROW_COUNT; added:=added+delta;
   -- Rejections and observations have source URNs rather than business FKs.
   FOR t IN SELECT ft.*,a.attname FROM fixture_table ft
   JOIN pg_attribute a ON a.attrelid=ft.rel AND a.attnum>0 AND NOT a.attisdropped
   WHERE ft.nspname='migration' AND a.attname IN ('urn','source_urn','linked_urn') LOOP
     EXECUTE format('INSERT INTO fixture_row SELECT c.tableoid,c.ctid FROM %s c JOIN fixture_urn u ON c.%I=u.urn ON CONFLICT DO NOTHING',t.rel::regclass,t.attname);
     GET DIAGNOSTICS delta=ROW_COUNT; added:=added+delta;
   END LOOP;
   INSERT INTO fixture_row SELECT w.tableoid,w.ctid FROM migration.reorganisation_dq_warning w
   JOIN migration.reorganisation_link_observation o USING(migration_run_id,source_link_id)
   JOIN fixture_row r ON r.rel=o.tableoid AND r.tid=o.ctid ON CONFLICT DO NOTHING;
   GET DIAGNOSTICS delta=ROW_COUNT; added:=added+delta;
   EXIT WHEN added=0;
 END LOOP;
 -- Controlled dictionaries stay complete for validation and subsequent edits.
 -- Add them AFTER ownership traversal so lookup values cannot expand owners.
 FOR t IN SELECT * FROM fixture_table WHERE nspname='establishment' AND relname IN (
   'local_authority_jurisdiction','establishment_type_category','academy_route','establishment_type',
   'education_phase','further_education_type','section_41_approval_status','religious_character',
   'religious_ethos','diocese','gender_of_entry_type','admissions_policy','boarding_provision',
   'nursery_provision','sixth_form_provision','specialist_provision_type','sen','establishment_status',
   'reason_establishment_opened','reason_establishment_closed','legal_entity_type','charity_status',
   'organisation_identifier_type','establishment_party_role_type','academy_trust_type',
   'establishment_responsibility_type','organisation_group_type','group_identifier_type',
   'group_identifier_issuer','address_purpose','reorganisation_pattern','reorganisation_cause',
   'reorganisation_outcome','reorganisation_effect_type','establishment_association_type',
   'local_authority_area','government_office_region','gss_local_authority_code','district_administrative',
   'administrative_ward','parliamentary_constituency','lsoa','msoa','urban_rural') LOOP
   EXECUTE format('INSERT INTO fixture_row SELECT tableoid,ctid FROM %s ON CONFLICT DO NOTHING',t.rel::regclass);
 END LOOP;
END $$;

DO $$
DECLARE t record; cols text; payload text; row_count bigint; fingerprint text;
BEGIN
 -- Parent-first order for immediate FKs; deferred edges are checked at COMMIT.
 WHILE EXISTS(SELECT 1 FROM fixture_table WHERE NOT emitted) LOOP
   SELECT ft.* INTO t FROM fixture_table ft WHERE NOT emitted AND NOT EXISTS(
     SELECT 1 FROM fixture_fk fk JOIN fixture_table p ON p.rel=fk.parent
     WHERE fk.child=ft.rel AND fk.parent<>ft.rel AND NOT fk.condeferrable AND NOT p.emitted)
   ORDER BY ft.nspname,ft.relname LIMIT 1;
   IF NOT FOUND THEN RAISE EXCEPTION 'Immediate foreign-key cycle: fixture exporter needs an explicit loading strategy'; END IF;
   SELECT string_agg(format('%I',attname),',' ORDER BY attnum) INTO cols
   FROM pg_attribute WHERE attrelid=t.rel AND attnum>0 AND NOT attisdropped AND attgenerated='';
   EXECUTE format('SELECT count(*),md5(coalesce(string_agg(to_jsonb(c)::text,E''\n'' ORDER BY to_jsonb(c)::text COLLATE "C"),'''')),coalesce(jsonb_agg(to_jsonb(c) ORDER BY to_jsonb(c)::text COLLATE "C"),''[]''::jsonb)::text FROM %s c JOIN fixture_row r ON r.rel=c.tableoid AND r.tid=c.ctid',t.rel::regclass)
   INTO row_count,fingerprint,payload;
   INSERT INTO fixture_counts VALUES(format('%I.%I',t.nspname,t.relname),row_count,fingerprint);
   IF row_count>0 THEN
     INSERT INTO fixture_output(line) VALUES(format('INSERT INTO %s (%s) SELECT %s FROM jsonb_populate_recordset(NULL::%s,%L::jsonb);',t.rel::regclass,cols,cols,t.rel::regclass,payload));
   END IF;
   UPDATE fixture_table SET emitted=true WHERE rel=t.rel;
 END LOOP;
END $$;

-- The first line is machine-readable provenance; no connection credentials.
SELECT '-- fixture-manifest: '||jsonb_build_object('version',1,'capturedAt',current_timestamp,
  'sourceDatabase',current_database(),'acceptedLossyOutput',true,
  'urns',(SELECT jsonb_agg(urn ORDER BY urn) FROM fixture_urn),
  'tables',(SELECT jsonb_agg(to_jsonb(c) ORDER BY name) FROM fixture_counts c))::text;
SELECT 'BEGIN; SET LOCAL timezone = ''UTC''; SET LOCAL datestyle = ''ISO, YMD''; SET CONSTRAINTS ALL DEFERRED;';
-- Remove the schema bootstrap reference rows, then replay the exact snapshot.
SELECT 'TRUNCATE '||string_agg(rel::regclass::text,', ' ORDER BY rel)||';' FROM fixture_table;
SELECT line FROM fixture_output ORDER BY seq;
SELECT format('DO $check$ BEGIN IF (SELECT count(*) FROM %s) <> %s OR (SELECT md5(coalesce(string_agg(to_jsonb(c)::text,E''\n'' ORDER BY to_jsonb(c)::text COLLATE "C"),'''')) FROM %s c) <> %L THEN RAISE EXCEPTION ''Fixture replay mismatch: %s''; END IF; END $check$;',name,rows,name,digest,name)
FROM fixture_counts ORDER BY name;
SELECT 'DO $sequences$ DECLARE s record; v bigint; BEGIN FOR s IN SELECT n.nspname,c.relname,a.attname,pg_get_serial_sequence(format(''%I.%I'',n.nspname,c.relname),a.attname) seq FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace JOIN pg_attribute a ON a.attrelid=c.oid WHERE n.nspname IN (''establishment'',''migration'') AND c.relkind=''r'' AND a.attnum>0 AND NOT a.attisdropped LOOP IF s.seq IS NOT NULL THEN EXECUTE format(''SELECT max(%I) FROM %I.%I'',s.attname,s.nspname,s.relname) INTO v; PERFORM setval(s.seq,coalesce(v,1),v IS NOT NULL); END IF; END LOOP; END $sequences$;';
SELECT 'COMMIT;';
ROLLBACK;
