-- Validate preserved BAU observations and the principal timeline scenarios.
DO $$ BEGIN
 IF jsonb_array_length('__EXAMPLES__'::jsonb)<>17 THEN RAISE EXCEPTION 'Expected 17 source examples'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_to_recordset('__EXAMPLES__'::jsonb)
    AS x(code text,label text,urn integer,linked_urn integer,link_date date,source_link_id integer)
    LEFT JOIN migration.reorganisation_link_observation o
      ON o.migration_run_id='__RUN_ID__' AND o.source_link_id=x.source_link_id
    WHERE o.source_link_id IS NULL OR o.urn IS DISTINCT FROM x.urn OR o.linked_urn IS DISTINCT FROM x.linked_urn
      OR o.link_type IS DISTINCT FROM x.code OR o.source_label IS DISTINCT FROM x.label OR o.link_date IS DISTINCT FROM x.link_date)
 THEN RAISE EXCEPTION 'Static fixture does not preserve all 17 documented examples exactly'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_to_recordset('__EXAMPLES__'::jsonb) AS x(urn integer,linked_urn integer)
    LEFT JOIN establishment.establishment a ON a.urn=x.urn LEFT JOIN establishment.establishment b ON b.urn=x.linked_urn
    WHERE a.establishment_id IS NULL OR b.establishment_id IS NULL)
 THEN RAISE EXCEPTION 'A documented establishment is missing'; END IF;
 IF EXISTS(
    (SELECT source_link_id FROM migration.reorganisation_link_observation WHERE migration_run_id='__RUN_ID__' AND disposition='unresolved'
     EXCEPT SELECT value::integer FROM jsonb_array_elements_text('__EXPECTED_UNRESOLVED__'::jsonb))
    UNION ALL
    (SELECT value::integer FROM jsonb_array_elements_text('__EXPECTED_UNRESOLVED__'::jsonb)
     EXCEPT SELECT source_link_id FROM migration.reorganisation_link_observation WHERE migration_run_id='__RUN_ID__' AND disposition='unresolved'))
 THEN RAISE EXCEPTION 'Unexpected unresolved source observations; review the static fixture expectations'; END IF;
 IF (SELECT count(DISTINCT o.establishment_reorganisation_id) FROM migration.reorganisation_link_observation o
    JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
    WHERE o.migration_run_id='__RUN_ID__' AND o.source_link_id IN(29926,29927,29928,29929) AND r.reorganisation_pattern_id=4)<>1
 THEN RAISE EXCEPTION 'NCEA must be one automatically classified Split'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment e USING(establishment_id)
    JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
    WHERE e.urn=135886 AND p.reorganisation_outcome_id=3 AND r.reorganisation_pattern_id=4)
 THEN RAISE EXCEPTION 'NCEA original establishment must remain Continued'; END IF;
 IF (SELECT count(DISTINCT o.establishment_reorganisation_id) FROM migration.reorganisation_link_observation o
    JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
    WHERE o.migration_run_id='__RUN_ID__' AND o.source_link_id IN(17515,17516,17518,17520) AND r.reorganisation_pattern_id=2)<>1
 THEN RAISE EXCEPTION 'Sedbergh must be one Merge'; END IF;
 IF (SELECT count(*) FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id)
    JOIN establishment.establishment e USING(establishment_id)
    WHERE (e.urn=112445 AND f.reorganisation_effect_type_id=1) OR (e.urn=112451 AND f.reorganisation_effect_type_id=2))<>2
 THEN RAISE EXCEPTION 'Sedbergh age-range and capacity effects are missing'; END IF;
 IF (SELECT count(*) FROM establishment.establishment_association a JOIN establishment.establishment e ON e.establishment_id=a.first_establishment_id
    WHERE e.urn=132951 AND a.establishment_association_type_id=1)<>3
 THEN RAISE EXCEPTION 'Sixth-form reciprocal observations must produce three associations'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.establishment_provision_transfer t
    JOIN establishment.establishment a ON a.establishment_id=t.origin_establishment_id
    JOIN establishment.establishment b ON b.establishment_id=t.recipient_establishment_id
    WHERE a.urn=112451 AND b.urn=112445)
 THEN RAISE EXCEPTION 'Unsupported Sedbergh transfer was invented'; END IF;
END $$;
SELECT 'PASS: 17 documented BAU examples; complete endpoints; NCEA Split; Sedbergh Merge and effects; sixth-form associations; no invented transfer' AS result;
