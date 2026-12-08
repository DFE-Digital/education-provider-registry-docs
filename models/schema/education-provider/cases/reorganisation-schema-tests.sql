-- Run only in a disposable schema with the education provider DDL and reorganisation
-- reference seed loaded. All synthetic data and test helpers roll back.
BEGIN;
INSERT INTO education_provider.provider_type_category(code,name) VALUES (990001,'Reorganisation test category');
INSERT INTO education_provider.provider_type(code,name,provider_type_category_id)
SELECT '__reorg_test__','Reorganisation test type',provider_type_category_id
FROM education_provider.provider_type_category WHERE code=990001;
INSERT INTO education_provider.provider_status(code,name) VALUES(2,'Closed'),(1,'Open') ON CONFLICT DO NOTHING;
DO $$
DECLARE pattern integer; k integer; eid uuid; a uuid; b uuid; c uuid; d uuid;
BEGIN
    FOR pattern IN 1..7 LOOP
        eid:=md5('reorganisation-test-event-'||pattern)::uuid;
        FOR k IN 1..4 LOOP
            INSERT INTO education_provider.provider(provider_id,urn,name,provider_type_id)
            SELECT md5('reorganisation-test-'||pattern||'-'||k)::uuid,980000+pattern*10+k,
                   'Controlled reorganisation test '||pattern||'/'||k,provider_type_id
            FROM education_provider.provider_type WHERE code='__reorg_test__';
            INSERT INTO education_provider.provider_lifecycle(provider_id,provider_status_id)
            SELECT md5('reorganisation-test-'||pattern||'-'||k)::uuid,provider_status_id
            FROM education_provider.provider_status WHERE code=CASE WHEN k<=2 THEN 2 ELSE 1 END;
        END LOOP;
        a:=md5('reorganisation-test-'||pattern||'-1')::uuid;
        b:=md5('reorganisation-test-'||pattern||'-2')::uuid;
        c:=md5('reorganisation-test-'||pattern||'-3')::uuid;
        d:=md5('reorganisation-test-'||pattern||'-4')::uuid;
        INSERT INTO education_provider.provider_reorganisation VALUES(eid,pattern,NULL,NULL,'Controlled shape test');
        IF pattern IN (1,2,3,4,7) THEN
            INSERT INTO education_provider.reorganisation_participant(provider_reorganisation_id,provider_id,reorganisation_outcome_id)
            VALUES(eid,a,1);
        END IF;
        IF pattern IN (3,7) THEN
            INSERT INTO education_provider.reorganisation_participant(provider_reorganisation_id,provider_id,reorganisation_outcome_id)
            VALUES(eid,b,1);
        END IF;
        INSERT INTO education_provider.reorganisation_participant(provider_reorganisation_id,provider_id,reorganisation_outcome_id)
        VALUES(eid,c,CASE WHEN pattern IN(1,3,4) THEN 2 ELSE 3 END);
        IF pattern IN(4,5,6,7) THEN
            INSERT INTO education_provider.reorganisation_participant(provider_reorganisation_id,provider_id,reorganisation_outcome_id)
            VALUES(eid,d,CASE WHEN pattern IN(4,5) THEN 2 ELSE 3 END);
        END IF;
        IF pattern IN(1,2,3,4,7) THEN
            INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id,provider_reorganisation_id)
            VALUES(a,c,eid);
        END IF;
        IF pattern IN(3,7) THEN
            INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id,provider_reorganisation_id)
            VALUES(b,c,eid);
        END IF;
        IF pattern IN(4,7) THEN
            INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id,provider_reorganisation_id)
            VALUES(a,d,eid);
        END IF;
        IF pattern IN(5,6) THEN
            INSERT INTO education_provider.provider_provision_transfer(origin_provider_id,recipient_provider_id,provider_reorganisation_id)
            VALUES(c,d,eid);
        END IF;
    END LOOP;
END $$;
SET CONSTRAINTS ALL IMMEDIATE;

-- Effects remain optional changes accompanying a multi-provider event.
INSERT INTO education_provider.reorganisation_effect(reorganisation_participant_id,reorganisation_effect_type_id)
SELECT reorganisation_participant_id,1 FROM education_provider.reorganisation_participant
WHERE provider_reorganisation_id=md5('reorganisation-test-event-2')::uuid AND reorganisation_outcome_id=3;
DELETE FROM education_provider.reorganisation_effect;

CREATE FUNCTION pg_temp.expect_reorganisation_failure(statement text, expected_state text)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE actual text;
BEGIN
    BEGIN
        EXECUTE statement;
        SET CONSTRAINTS ALL IMMEDIATE;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS actual=RETURNED_SQLSTATE;
        IF actual<>expected_state THEN RAISE EXCEPTION 'Expected %, got % for %',expected_state,actual,statement; END IF;
        RETURN;
    END;
    RAISE EXCEPTION 'Invalid reorganisation mutation unexpectedly succeeded: %',statement;
END $$;

-- Only single-row constraints are enforced by the schema.
SELECT pg_temp.expect_reorganisation_failure(
 $$INSERT INTO education_provider.reorganisation_pattern VALUES (8,'Change to one education provider')$$,'23514');
SELECT pg_temp.expect_reorganisation_failure(
 $$UPDATE education_provider.provider_succession SET effective_date='2026-01-01'$$,'23514');
SELECT pg_temp.expect_reorganisation_failure(
 $$INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id)
 SELECT provider_id,provider_id FROM education_provider.provider LIMIT 1$$,'23514');
SELECT pg_temp.expect_reorganisation_failure(
 $$INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id)
 SELECT predecessor_provider_id,successor_provider_id FROM education_provider.provider_succession LIMIT 1$$,'23505');
SELECT pg_temp.expect_reorganisation_failure(
 $$INSERT INTO education_provider.provider_provision_transfer(origin_provider_id,recipient_provider_id,provider_reorganisation_id)
 VALUES(md5('reorganisation-test-5-3')::uuid,md5('reorganisation-test-6-4')::uuid,md5('reorganisation-test-event-5')::uuid)$$,'23503');

-- Standalone pairs may have a date; provision-transfer graphs need not be acyclic.
INSERT INTO education_provider.provider_succession(predecessor_provider_id,successor_provider_id,effective_date)
VALUES(md5('reorganisation-test-1-1')::uuid,md5('reorganisation-test-2-1')::uuid,'2026-01-01');
INSERT INTO education_provider.provider_provision_transfer(origin_provider_id,recipient_provider_id,provider_reorganisation_id)
VALUES(md5('reorganisation-test-6-4')::uuid,md5('reorganisation-test-6-3')::uuid,md5('reorganisation-test-event-6')::uuid);
SET CONSTRAINTS ALL IMMEDIATE;
SELECT 'PASS: seven patterns, optional effects, standalone date, reciprocal transfers and five rejected mutations' AS reorganisation_test_result;
ROLLBACK;
