-- Bulk source-driven succession discovery. Never reads the test case catalogue.
-- Every event is classified from source evidence; there is no case override path.
BEGIN;
\echo Reorganisations [1/7]: staging source participants and links
CREATE TEMP TABLE discovery_source (
    urn integer PRIMARY KEY,status_code text,open_date date,close_date date,
    type_code text,reason_opened_code text,reason_closed_code text
) ON COMMIT DROP;
\copy discovery_source FROM '__PARTICIPANTS_PATH__' WITH (FORMAT csv,HEADER true,DELIMITER '|',NULL 'NULL',FORCE_NULL(open_date,close_date))
CREATE TEMP TABLE discovery_links (
    source_link_id integer PRIMARY KEY,urn integer,linked_urn integer,link_type text,link_date date,archived integer,source_label text
) ON COMMIT DROP;
\copy discovery_links FROM '__LINKS_PATH__' WITH (FORMAT csv,HEADER true,DELIMITER '|',NULL 'NULL',FORCE_NULL(link_date))
CREATE TEMP TABLE discovery_selection(urn integer PRIMARY KEY) ON COMMIT DROP;
\echo Reorganisations [2/7]: reconciling establishment and link coverage
INSERT INTO discovery_selection SELECT value::integer FROM unnest(string_to_array('__URNS__',',')) value WHERE value<>'';
DELETE FROM migration.establishment_load_reconciliation WHERE migration_run_id='__RUN_ID__';
INSERT INTO migration.establishment_load_reconciliation
SELECT '__RUN_ID__',s.urn,s.status_code,
 CASE WHEN EXISTS(SELECT 1 FROM discovery_selection) AND NOT EXISTS(SELECT 1 FROM discovery_selection x WHERE x.urn=s.urn) THEN 'outside_selection'
      WHEN coalesce(s.status_code,'') NOT IN ('1','2','3') THEN 'excluded_status'
      WHEN e.establishment_id IS NOT NULL THEN 'loaded' ELSE 'rejected_or_excluded' END,
 CASE WHEN coalesce(s.status_code,'') NOT IN ('1','2','3') THEN 'Source status outside the existing migration scope (1,2,3)'
      WHEN e.establishment_id IS NULL THEN coalesce(x.error_message,'Target absent; check the exclusion cache and core rejection log') END
FROM discovery_source s LEFT JOIN establishment.establishment e USING(urn)
LEFT JOIN migration.establishment_load_error x ON x.urn=s.urn AND x.migration_run_id='__RUN_ID__';
DELETE FROM migration.reorganisation_link_observation WHERE migration_run_id='__RUN_ID__';
DELETE FROM migration.reorganisation_dq_warning WHERE migration_run_id='__RUN_ID__';
CREATE TEMP TABLE discovery_prior_replacements ON COMMIT DROP AS
SELECT d.establishment_reorganisation_id,jsonb_agg(DISTINCT old.value) AS replaced_event_ids
FROM migration.reorganisation_discovery_event d
CROSS JOIN LATERAL jsonb_array_elements(CASE WHEN jsonb_typeof(d.evidence->'replaced_event_ids')='array'
    THEN d.evidence->'replaced_event_ids' ELSE '[]'::jsonb END) old
GROUP BY d.establishment_reorganisation_id;
DELETE FROM migration.reorganisation_discovery_event WHERE migration_run_id='__RUN_ID__';
DELETE FROM migration.relationship_load_error WHERE migration_run_id='__RUN_ID__' AND relationship_kind IN ('reorganisation-unresolved','association-unresolved');
INSERT INTO migration.reorganisation_link_observation(migration_run_id,source_link_id,urn,linked_urn,link_type,link_date,archived,source_label)
SELECT '__RUN_ID__',l.* FROM discovery_links l
WHERE NOT EXISTS(SELECT 1 FROM discovery_selection) OR l.urn IN (SELECT urn FROM discovery_selection) OR l.linked_urn IN (SELECT urn FROM discovery_selection);
UPDATE migration.reorganisation_link_observation SET
    disposition=CASE WHEN coalesce(archived,0)<>0 THEN 'excluded_archived'
                     WHEN link_type IN ('4','5','CC') THEN 'association'
                     WHEN link_type='0' THEN 'not_applicable' ELSE 'unresolved' END,
    reason=CASE WHEN coalesce(archived,0)<>0 THEN 'Archived LinkType'
                WHEN link_type IN ('4','5','CC') THEN 'Ongoing association outside the reorganisation model'
                WHEN link_type='0' THEN 'Source marks link not applicable'
                ELSE 'No supported closed-predecessor interpretation; transfer, ambiguous code, missing lifecycle or chronology needs review' END
WHERE migration_run_id='__RUN_ID__';

-- Canonical direction comes from source assertions, never sorting the URNs.
\echo Establishment associations: loading ongoing sixth-form and centre arrangements
CREATE TEMP TABLE discovery_association ON COMMIT DROP AS
SELECT o.source_link_id,
       CASE WHEN o.link_type='CC' THEN 2 ELSE 1 END AS type_id,
       CASE WHEN o.link_type='4' THEN o.linked_urn WHEN o.link_type='CC' THEN least(o.urn,o.linked_urn) ELSE o.urn END AS first_urn,
       CASE WHEN o.link_type='4' THEN o.urn WHEN o.link_type='CC' THEN greatest(o.urn,o.linked_urn) ELSE o.linked_urn END AS second_urn,
       o.link_date
FROM migration.reorganisation_link_observation o
WHERE o.migration_run_id='__RUN_ID__' AND o.disposition='association';
UPDATE migration.reorganisation_link_observation o SET disposition='unresolved',
    reason='Association endpoint is missing/rejected in the target or the source links an establishment to itself'
FROM discovery_association a
LEFT JOIN establishment.establishment first_e ON first_e.urn=a.first_urn
LEFT JOIN establishment.establishment second_e ON second_e.urn=a.second_urn
WHERE o.migration_run_id='__RUN_ID__' AND o.source_link_id=a.source_link_id
  AND (first_e.establishment_id IS NULL OR second_e.establishment_id IS NULL OR a.first_urn=a.second_urn);
INSERT INTO establishment.establishment_association
    (establishment_association_id,establishment_association_type_id,first_establishment_id,second_establishment_id,link_date)
SELECT md5('bau-association-v1:'||a.type_id||':'||a.first_urn||':'||a.second_urn)::uuid,
       a.type_id,first_e.establishment_id,second_e.establishment_id,
       CASE WHEN count(DISTINCT a.link_date)<=1 THEN min(a.link_date) END
FROM discovery_association a
JOIN migration.reorganisation_link_observation o ON o.source_link_id=a.source_link_id AND o.migration_run_id='__RUN_ID__' AND o.disposition='association'
JOIN establishment.establishment first_e ON first_e.urn=a.first_urn
JOIN establishment.establishment second_e ON second_e.urn=a.second_urn
GROUP BY a.type_id,a.first_urn,a.second_urn,first_e.establishment_id,second_e.establishment_id
ON CONFLICT(establishment_association_type_id,first_establishment_id,second_establishment_id)
DO UPDATE SET link_date=excluded.link_date;
UPDATE migration.reorganisation_link_observation o SET establishment_association_id=r.establishment_association_id,
    reason='Ongoing association loaded; source date is not a reviewed start/end date'
FROM discovery_association a
JOIN establishment.establishment first_e ON first_e.urn=a.first_urn
JOIN establishment.establishment second_e ON second_e.urn=a.second_urn
JOIN establishment.establishment_association r ON r.establishment_association_type_id=a.type_id
 AND r.first_establishment_id=first_e.establishment_id AND r.second_establishment_id=second_e.establishment_id
WHERE o.migration_run_id='__RUN_ID__' AND o.source_link_id=a.source_link_id AND o.disposition='association';
INSERT INTO migration.reorganisation_dq_warning
    (migration_run_id,source_link_id,issue_code,message,details)
SELECT o.migration_run_id,o.source_link_id,
       CASE WHEN o.disposition='unresolved' THEN 'UNRESOLVED_ASSOCIATION'
            WHEN o.link_date IS NULL THEN 'MISSING_ASSOCIATION_LINK_DATE' ELSE 'ASSOCIATION_DATE_CONFLICT' END,
       CASE WHEN o.disposition='unresolved' THEN o.reason
            WHEN o.link_date IS NULL THEN 'Association source date is unknown; no start/end date inferred.'
            ELSE 'Reciprocal association dates conflict; the published link date is null and source dates are preserved.' END,
       jsonb_build_object('urn',o.urn,'linked_urn',o.linked_urn,'link_type',o.link_type,
           'source_link_date',o.link_date,'association_id',o.establishment_association_id)
FROM migration.reorganisation_link_observation o
LEFT JOIN establishment.establishment_association a USING(establishment_association_id)
WHERE o.migration_run_id='__RUN_ID__' AND o.link_type IN ('4','5','CC')
  AND (o.disposition='unresolved' OR (o.disposition='association' AND (o.link_date IS NULL OR a.link_date IS NULL)));

\echo Reorganisations [3/7]: resolving predecessor/successor pairs and grouping events
CREATE TEMP TABLE discovery_assertion ON COMMIT DROP AS
SELECT o.source_link_id,
    CASE WHEN o.link_type IN ('2K','6.1','6.2') AND p.status_code='2' AND s.status_code IN ('1','3') THEN o.urn
         WHEN o.link_type IN ('2K','6.1','6.2') AND s.status_code='2' AND p.status_code IN ('1','3') THEN o.linked_urn
         WHEN o.link_type IN ('1','1F','1I','1L','6.1') THEN o.linked_urn
         WHEN o.link_type='2K' AND NOT(p.status_code='2' AND p.close_date IS NOT NULL AND (s.close_date IS NULL OR s.close_date>p.close_date)) THEN o.linked_urn
         ELSE o.urn END AS predecessor,
    CASE WHEN o.link_type IN ('2K','6.1','6.2') AND p.status_code='2' AND s.status_code IN ('1','3') THEN o.linked_urn
         WHEN o.link_type IN ('2K','6.1','6.2') AND s.status_code='2' AND p.status_code IN ('1','3') THEN o.urn
         WHEN o.link_type IN ('1','1F','1I','1L','6.1') THEN o.urn
         WHEN o.link_type='2K' AND NOT(p.status_code='2' AND p.close_date IS NOT NULL AND (s.close_date IS NULL OR s.close_date>p.close_date)) THEN o.urn
         ELSE o.linked_urn END AS successor
FROM migration.reorganisation_link_observation o
LEFT JOIN discovery_source p ON p.urn=o.urn LEFT JOIN discovery_source s ON s.urn=o.linked_urn
WHERE o.migration_run_id='__RUN_ID__' AND o.disposition='unresolved'
AND o.link_type IN ('1','1F','1I','1L','6.1','2','2A','2F','2K','2O','2P','2Q','6','6.2')
-- 2K has no direction by itself: retain genuinely ambiguous assertions for review.
AND (o.link_type<>'2K'
 OR (p.status_code='2' AND s.status_code IN ('1','3'))
 OR (s.status_code='2' AND p.status_code IN ('1','3'))
 OR (p.close_date IS NOT NULL AND s.close_date IS NOT NULL AND p.close_date<>s.close_date));
CREATE INDEX ON discovery_assertion(predecessor,successor);
ANALYZE discovery_assertion;
CREATE TEMP TABLE discovery_pair_evidence ON COMMIT DROP AS
SELECT a.predecessor,a.successor,
       bool_or(l.link_type IN ('1L','6','2O','2P','2Q','2K','6.1','6.2')) AS explicit_combination,
       bool_or(l.link_type IN ('1F','2F')) AS explicit_split,
       min(l.link_date) FILTER (WHERE l.link_type IN ('1F','2F')) AS split_date,
       (bool_or(l.link_type='2F') AND bool_or(l.link_type='1F')
         AND count(DISTINCT l.link_date) FILTER (WHERE l.link_type IN ('1F','2F'))=1
         AND bool_and(l.link_date IS NOT NULL) FILTER (WHERE l.link_type IN ('1F','2F'))) AS dated_reciprocal_split,
       bool_or(l.link_type IN ('1','2','1F','2F','1L','6','6.1','6.2')) AS source_direction
FROM discovery_assertion a JOIN discovery_links l USING(source_link_id)
GROUP BY a.predecessor,a.successor;
CREATE UNIQUE INDEX ON discovery_pair_evidence(predecessor,successor);
CREATE TEMP TABLE discovery_edge ON COMMIT DROP AS
SELECT DISTINCT a.predecessor,a.successor,
    CASE WHEN eligible.continued_source_split THEN s.open_date ELSE p.close_date END AS boundary,
    eligible.continued_source_split,
    CASE WHEN eligible.continued_source_split OR s.open_date IN (p.close_date,p.close_date+1)
         OR (evidence.explicit_split AND p.status_code IN ('1','3')
             AND s.open_date IS NOT NULL AND (p.open_date IS NULL OR s.open_date>p.open_date))
         THEN 2 ELSE 3 END AS receiver_outcome,
    CASE WHEN eligible.continued_source_split THEN 3 WHEN p.status_code='2' THEN 1 ELSE 3 END AS giver_outcome,
    a.predecessor::text||':'||a.successor::text AS component,
    'candidate'::text AS disposition,NULL::text AS reason,NULL::uuid AS event_id
FROM discovery_assertion a JOIN discovery_source p ON p.urn=a.predecessor JOIN discovery_source s ON s.urn=a.successor
JOIN discovery_pair_evidence evidence USING(predecessor,successor)
CROSS JOIN LATERAL (SELECT coalesce(evidence.dated_reciprocal_split
    AND evidence.split_date=s.open_date AND p.open_date<s.open_date
    AND (p.close_date IS NULL OR p.close_date>s.open_date)
    AND (p.status_code<>'2' OR p.close_date IS NOT NULL),false) AS continued_source_split) eligible
-- Source-directed reorganisations are retained despite lifecycle discrepancies.
-- Actual status/dates are preserved and warnings are recorded below.
WHERE a.predecessor<>a.successor
  AND p.status_code IN ('1','2','3') AND s.status_code IN ('1','2','3')
  AND (p.status_code='2' OR evidence.source_direction);
CREATE UNIQUE INDEX ON discovery_edge(predecessor,successor);
CREATE INDEX ON discovery_edge(boundary,predecessor);
CREATE INDEX ON discovery_edge(boundary,successor);
-- Create this before grouping updates component. Building it after HOT updates
-- can make it unusable for the remainder of this transaction.
CREATE INDEX ON discovery_edge(component);
-- Connect relationships sharing a giver/receiver AND an evidenced event boundary.
-- A continuing source Split uses its reciprocal link/new-receiver opening date;
-- closed-origin events keep the closure boundary. Unknown boundaries never group.
-- Role-specific nodes prevent later merge into an earlier successor from
-- being merged with its original amalgamation. A date alone never groups events.
DO $$ DECLARE changed integer; more integer; BEGIN
LOOP
    UPDATE discovery_edge e SET component=g.component FROM
      (SELECT boundary,predecessor,min(component) component FROM discovery_edge GROUP BY boundary,predecessor) g
    WHERE e.boundary=g.boundary AND e.predecessor=g.predecessor AND e.component>g.component;
    GET DIAGNOSTICS changed=ROW_COUNT;
    UPDATE discovery_edge e SET component=g.component FROM
      (SELECT boundary,successor,min(component) component FROM discovery_edge GROUP BY boundary,successor) g
    WHERE e.boundary=g.boundary AND e.successor=g.successor AND e.component>g.component;
    GET DIAGNOSTICS more=ROW_COUNT;
    EXIT WHEN changed+more=0;
END LOOP;
END $$;
ANALYZE discovery_source;
ANALYZE discovery_edge;
-- Explicit source classification takes precedence over lifecycle-based inference.
\echo Reorganisations [4/7]: classifying grouped events
CREATE TEMP TABLE discovery_classification ON COMMIT DROP AS
SELECT e.component,bool_or(l.link_type IN ('2K','6.1','6.2')) AS source_amalgamation,
       bool_or(l.link_type IN ('1F','2F')) AS source_split,
       bool_or(l.link_type IN ('1L','6','2O','2P','2Q')) AS source_merge
FROM discovery_edge e JOIN discovery_assertion a USING(predecessor,successor)
JOIN discovery_links l USING(source_link_id) GROUP BY e.component;
CREATE TEMP TABLE discovery_event ON COMMIT DROP AS
SELECT e.component,md5('bau-reorganisation-v1:'||string_agg(predecessor||'>'||successor,',' ORDER BY predecessor,successor))::uuid AS event_id,
    CASE WHEN c.source_amalgamation AND c.source_split THEN NULL
         WHEN c.source_amalgamation AND count(DISTINCT successor)=1 THEN 3
         WHEN c.source_amalgamation THEN NULL
         WHEN c.source_split THEN CASE
             WHEN count(DISTINCT predecessor)=1 AND count(DISTINCT successor)>=2
                  AND bool_and(continued_source_split) THEN 4
             WHEN count(DISTINCT predecessor)=1 AND bool_and(giver_outcome=3) AND bool_and(receiver_outcome=2) THEN 5
             WHEN bool_or(giver_outcome=3) THEN NULL
             ELSE 4 END
         WHEN c.source_merge THEN 2
         WHEN bool_or(giver_outcome=3) THEN 1
         WHEN count(DISTINCT predecessor)=1 AND count(DISTINCT successor)=1 AND bool_and(receiver_outcome=2) THEN 1
         WHEN count(DISTINCT successor)=1 AND bool_and(receiver_outcome=3) THEN 2
         WHEN count(DISTINCT predecessor)>=2 AND count(DISTINCT successor)=1 AND bool_and(receiver_outcome=2) THEN 3
         WHEN count(DISTINCT predecessor)=1 AND count(DISTINCT successor)>=2 THEN 4
         WHEN count(DISTINCT predecessor)>=2 AND count(DISTINCT successor)>=2 THEN 7 END AS pattern_id,
    CASE WHEN c.source_amalgamation THEN 'source_amalgamation'
         WHEN c.source_split AND count(DISTINCT predecessor)=1 AND count(DISTINCT successor)>=2
              AND bool_and(continued_source_split) THEN 'source_split_continued_origin'
         WHEN c.source_split THEN 'source_split' WHEN c.source_merge THEN 'source_merge' ELSE 'inferred_topology' END AS classification_basis,
    'candidate'::text AS disposition,NULL::uuid[] AS replaced_event_ids,
    CASE WHEN c.source_amalgamation AND c.source_split THEN 'Conflicting explicit BAU amalgamation and split classifications'
         WHEN c.source_amalgamation AND count(DISTINCT successor)>1 THEN 'Explicit BAU amalgamation with multiple receivers; event grouping requires review'
         WHEN c.source_split AND bool_or(giver_outcome=3) AND count(DISTINCT predecessor)>1 THEN 'Continued-origin source Split has ambiguous grouping'
         END::text AS reason
FROM discovery_edge e JOIN discovery_classification c USING(component)
GROUP BY e.component,c.source_amalgamation,c.source_split,c.source_merge;
CREATE UNIQUE INDEX ON discovery_event(component);

-- Resolve the sparse effect assertions once, rather than joining the full BAU
-- evidence to the growing participant table for every event in the load loop.
CREATE TEMP TABLE discovery_effect ON COMMIT DROP AS
SELECT DISTINCT e.component,e.successor,mapping.effect_type_id
FROM discovery_edge e
JOIN discovery_assertion a USING(predecessor,successor)
JOIN discovery_links l USING(source_link_id)
JOIN (VALUES ('2A',2),('2P',2),('2O',1),('2Q',1),('2Q',2))
    mapping(link_type,effect_type_id) ON mapping.link_type=l.link_type;
CREATE INDEX ON discovery_effect(component);
ANALYZE discovery_effect;

DO $load$
#variable_conflict use_variable
DECLARE g record; event_id uuid; existing_ids uuid[]; cause_id integer; rejected text;
    processed integer:=0; total integer; migrated integer:=0; unresolved integer:=0;
    started timestamptz:=clock_timestamp();
BEGIN
SELECT count(*) INTO total FROM discovery_event;
RAISE INFO 'Reorganisations [5/7]: loading % events',total;
FOR g IN SELECT * FROM discovery_event ORDER BY component LOOP
  rejected:=NULL;
  IF g.pattern_id IS NULL THEN rejected:=coalesce(g.reason,'Mixed or unsupported participant shape'); END IF;
  IF EXISTS(SELECT 1 FROM discovery_edge e
       LEFT JOIN establishment.establishment p ON p.urn=e.predecessor
       LEFT JOIN establishment.establishment s ON s.urn=e.successor
       WHERE e.component=g.component AND (p.establishment_id IS NULL OR s.establishment_id IS NULL)) THEN
       rejected:='One or more endpoints were excluded, rejected or absent from the target';
  END IF;
  IF EXISTS(SELECT 1 FROM discovery_source s JOIN
       (SELECT predecessor AS urn FROM discovery_edge WHERE component=g.component UNION SELECT successor FROM discovery_edge WHERE component=g.component) x USING(urn)
       JOIN establishment.establishment e USING(urn)
       LEFT JOIN establishment.establishment_lifecycle l USING(establishment_id)
       LEFT JOIN establishment.establishment_status st USING(establishment_status_id)
       WHERE st.code::text IS DISTINCT FROM s.status_code OR l.open_date IS DISTINCT FROM s.open_date OR l.close_date IS DISTINCT FROM s.close_date) THEN
       rejected:='Target lifecycle does not match the source snapshot';
  END IF;
  IF rejected IS NULL THEN
    BEGIN
      SELECT array_agg(DISTINCT links.event_id) FILTER(WHERE links.event_id IS NOT NULL)
      INTO existing_ids FROM discovery_edge e
      JOIN establishment.establishment p ON p.urn=e.predecessor JOIN establishment.establishment q ON q.urn=e.successor
      JOIN LATERAL (
        SELECT s.establishment_reorganisation_id AS event_id FROM establishment.establishment_succession s
        WHERE s.predecessor_establishment_id=p.establishment_id AND s.successor_establishment_id=q.establishment_id
        UNION ALL
        SELECT t.establishment_reorganisation_id FROM establishment.establishment_provision_transfer t
        WHERE t.origin_establishment_id=p.establishment_id AND t.recipient_establishment_id=q.establishment_id
      ) links ON true WHERE e.component=g.component;
      IF g.classification_basis='source_split_continued_origin' AND EXISTS
          (SELECT 1 FROM establishment.establishment_reorganisation WHERE establishment_reorganisation_id=ANY(existing_ids) AND reorganisation_pattern_id=5) THEN
        -- Reclassify complete inferred spin-outs using the same general source rule.
        -- Reject changed/reviewed events, dated pairs, effects or unrelated members.
        IF EXISTS (SELECT 1 FROM establishment.establishment_reorganisation
            WHERE establishment_reorganisation_id=ANY(existing_ids)
              AND (reorganisation_pattern_id<>5 OR effective_date IS NOT NULL OR reorganisation_cause_id IS NOT NULL))
          OR EXISTS (SELECT 1 FROM establishment.reorganisation_participant p
            JOIN establishment.establishment s USING(establishment_id)
            WHERE p.establishment_reorganisation_id=ANY(existing_ids) AND NOT EXISTS
              (SELECT 1 FROM discovery_edge e WHERE e.component=g.component
                AND ((e.predecessor=s.urn AND e.giver_outcome=p.reorganisation_outcome_id)
                  OR (e.successor=s.urn AND e.receiver_outcome=p.reorganisation_outcome_id))))
          OR EXISTS (SELECT 1 FROM establishment.establishment_succession WHERE establishment_reorganisation_id=ANY(existing_ids))
          OR EXISTS (SELECT 1 FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id)
            WHERE p.establishment_reorganisation_id=ANY(existing_ids))
          OR EXISTS (SELECT 1 FROM establishment.establishment_provision_transfer t
            JOIN establishment.establishment p ON p.establishment_id=t.origin_establishment_id
            JOIN establishment.establishment q ON q.establishment_id=t.recipient_establishment_id
            WHERE t.establishment_reorganisation_id=ANY(existing_ids) AND (t.effective_date IS NOT NULL OR NOT EXISTS
              (SELECT 1 FROM discovery_edge e WHERE e.component=g.component AND e.predecessor=p.urn AND e.successor=q.urn)))
        THEN RAISE EXCEPTION 'Source Split replacement conflicts with existing event data' USING ERRCODE='23514'; END IF;
        INSERT INTO establishment.establishment_reorganisation(establishment_reorganisation_id,reorganisation_pattern_id,description)
        VALUES(g.event_id,4,'Source-classified Split with continuing origin: '||g.component) ON CONFLICT DO NOTHING;
        UPDATE migration.reorganisation_link_observation SET establishment_reorganisation_id=g.event_id,
          reason='General source Split rule replaces inferred spin-out' WHERE establishment_reorganisation_id=ANY(existing_ids);
        UPDATE migration.reorganisation_discovery_event SET establishment_reorganisation_id=g.event_id,
          disposition='superseded',reason='General source Split rule replaces inferred spin-out' WHERE establishment_reorganisation_id=ANY(existing_ids);
        UPDATE migration.reorganisation_dq_warning SET establishment_reorganisation_id=g.event_id WHERE establishment_reorganisation_id=ANY(existing_ids);
        DELETE FROM establishment.establishment_provision_transfer WHERE establishment_reorganisation_id=ANY(existing_ids);
        DELETE FROM establishment.reorganisation_participant WHERE establishment_reorganisation_id=ANY(existing_ids);
        DELETE FROM establishment.establishment_reorganisation WHERE establishment_reorganisation_id=ANY(existing_ids);
        UPDATE discovery_event SET replaced_event_ids=existing_ids WHERE component=g.component;
        existing_ids:=ARRAY[g.event_id];
      END IF;
      IF cardinality(existing_ids)>1 THEN RAISE EXCEPTION 'Existing pairs belong to different events' USING ERRCODE='23514'; END IF;
      event_id:=coalesce(existing_ids[1],g.event_id);
      cause_id:=NULL;
      IF g.pattern_id=1 AND EXISTS(SELECT 1 FROM discovery_edge e JOIN discovery_source p ON p.urn=e.predecessor JOIN discovery_source s ON s.urn=e.successor
          WHERE e.component=g.component AND p.reason_closed_code='10' AND s.reason_opened_code='10' AND s.type_code='34') THEN cause_id:=1; END IF;
      IF EXISTS(SELECT 1 FROM establishment.establishment_reorganisation r WHERE r.establishment_reorganisation_id=event_id AND
          (r.reorganisation_pattern_id<>g.pattern_id OR r.reorganisation_cause_id IS DISTINCT FROM cause_id OR r.effective_date IS NOT NULL)) THEN
          RAISE EXCEPTION 'Existing event classification or date conflicts with discovered event' USING ERRCODE='23514'; END IF;
      IF g.classification_basis='source_split_continued_origin' AND EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment s USING(establishment_id)
          WHERE p.establishment_reorganisation_id=event_id AND NOT EXISTS
            (SELECT 1 FROM discovery_edge e WHERE e.component=g.component
              AND ((e.predecessor=s.urn AND e.giver_outcome=p.reorganisation_outcome_id)
                OR (e.successor=s.urn AND e.receiver_outcome=p.reorganisation_outcome_id)))) THEN
          RAISE EXCEPTION 'Existing event membership or outcomes conflict with discovered event' USING ERRCODE='23514'; END IF;
      IF EXISTS(SELECT 1 FROM establishment.establishment_succession s
          JOIN establishment.establishment p ON p.establishment_id=s.predecessor_establishment_id
          JOIN establishment.establishment q ON q.establishment_id=s.successor_establishment_id
          JOIN discovery_edge e ON e.predecessor=p.urn AND e.successor=q.urn AND e.component=g.component WHERE s.effective_date IS NOT NULL) THEN
          RAISE EXCEPTION 'Dated standalone pair requires an explicit grouping decision' USING ERRCODE='23514'; END IF;
      INSERT INTO establishment.establishment_reorganisation(establishment_reorganisation_id,reorganisation_pattern_id,reorganisation_cause_id,description)
      VALUES(event_id,g.pattern_id,cause_id,'Discovered from BAU establishment links: '||g.component) ON CONFLICT DO NOTHING;
      INSERT INTO establishment.reorganisation_participant(establishment_reorganisation_id,establishment_id,reorganisation_outcome_id)
      SELECT event_id,p.establishment_id,e.giver_outcome FROM discovery_edge e JOIN establishment.establishment p ON p.urn=e.predecessor WHERE e.component=g.component
      UNION SELECT event_id,s.establishment_id,e.receiver_outcome FROM discovery_edge e JOIN establishment.establishment s ON s.urn=e.successor WHERE e.component=g.component
      ON CONFLICT(establishment_reorganisation_id,establishment_id) DO NOTHING;
      -- BAU combined labels describe effects on the resolved receiving participant.
      -- Keep one row per effect, even when reciprocal/repeated links assert it.
      INSERT INTO establishment.reorganisation_effect(reorganisation_participant_id,reorganisation_effect_type_id)
      SELECT participant.reorganisation_participant_id,e.effect_type_id
      FROM discovery_effect e
      JOIN establishment.establishment receiver ON receiver.urn=e.successor
      JOIN establishment.reorganisation_participant participant
        ON participant.establishment_reorganisation_id=event_id
       AND participant.establishment_id=receiver.establishment_id
      WHERE e.component=g.component
      ON CONFLICT(reorganisation_participant_id,reorganisation_effect_type_id) DO NOTHING;
      INSERT INTO establishment.establishment_succession(predecessor_establishment_id,successor_establishment_id,establishment_reorganisation_id)
      SELECT p.establishment_id,s.establishment_id,event_id FROM discovery_edge e JOIN establishment.establishment p ON p.urn=e.predecessor JOIN establishment.establishment s ON s.urn=e.successor
      WHERE e.component=g.component AND g.pattern_id<>5 ON CONFLICT(predecessor_establishment_id,successor_establishment_id) DO UPDATE SET establishment_reorganisation_id=excluded.establishment_reorganisation_id;
      INSERT INTO establishment.establishment_provision_transfer(origin_establishment_id,recipient_establishment_id,establishment_reorganisation_id)
      SELECT p.establishment_id,s.establishment_id,event_id FROM discovery_edge e
      JOIN establishment.establishment p ON p.urn=e.predecessor JOIN establishment.establishment s ON s.urn=e.successor
      WHERE e.component=g.component AND g.pattern_id=5
      ON CONFLICT(origin_establishment_id,recipient_establishment_id) DO UPDATE
      SET establishment_reorganisation_id=excluded.establishment_reorganisation_id;
      SET CONSTRAINTS ALL IMMEDIATE;
      UPDATE discovery_event SET disposition='migrated',event_id=event_id WHERE component=g.component;
      UPDATE discovery_edge SET disposition='migrated',event_id=event_id WHERE component=g.component;
    EXCEPTION WHEN integrity_constraint_violation THEN GET STACKED DIAGNOSTICS rejected=MESSAGE_TEXT;
    END;
  END IF;
  IF rejected IS NOT NULL THEN
      UPDATE discovery_event SET disposition='unresolved',reason=rejected WHERE component=g.component;
      UPDATE discovery_edge SET disposition='unresolved',reason=rejected WHERE component=g.component;
  END IF;
  processed:=processed+1;
  IF rejected IS NULL THEN migrated:=migrated+1; ELSE unresolved:=unresolved+1; END IF;
  IF processed%500=0 OR processed=total THEN
      RAISE INFO 'Reorganisation events processed: %/%, migrated: %, unresolved: %, elapsed: % seconds',
          processed,total,migrated,unresolved,round(extract(epoch FROM clock_timestamp()-started),1);
  END IF;
END LOOP;
END $load$;
\echo Reorganisations [6/7]: updating link dispositions and writing event evidence (this may take a few minutes)
UPDATE migration.reorganisation_link_observation o SET disposition=e.disposition,reason=e.reason,establishment_reorganisation_id=e.event_id
FROM discovery_assertion a JOIN discovery_edge e ON e.predecessor=a.predecessor AND e.successor=a.successor
WHERE o.migration_run_id='__RUN_ID__' AND o.source_link_id=a.source_link_id;
INSERT INTO migration.reorganisation_dq_warning
    (migration_run_id,source_link_id,issue_code,message,establishment_reorganisation_id,details)
SELECT o.migration_run_id,o.source_link_id,w.issue_code,w.message,o.establishment_reorganisation_id,
       jsonb_build_object('source_urn',o.urn,'source_linked_urn',o.linked_urn,'source_code',o.link_type,
           'candidate_predecessor_urn',a.predecessor,'candidate_successor_urn',a.successor,
           'predecessor_close_date',p.close_date,'receiver_open_date',s.open_date,
           'receiver_close_date',s.close_date,'source_link_date',o.link_date,'disposition',o.disposition)
FROM migration.reorganisation_link_observation o
LEFT JOIN discovery_assertion a USING(source_link_id)
LEFT JOIN discovery_edge e ON e.predecessor=a.predecessor AND e.successor=a.successor
LEFT JOIN discovery_source p ON p.urn=a.predecessor
LEFT JOIN discovery_source s ON s.urn=a.successor
CROSS JOIN LATERAL (VALUES
    ('MISSING_RECEIVER_OPEN_DATE','Receiver opening date missing; Continued outcome inferred from the source relationship and available lifecycle evidence.',
        o.disposition='migrated' AND s.open_date IS NULL),
    ('MISSING_PREDECESSOR_CLOSE_DATE','Predecessor is Closed but closure date is missing; source relationship retained with an unknown closure boundary.',
        o.disposition='migrated' AND p.status_code='2' AND p.close_date IS NULL),
    ('PREDECESSOR_NOT_CLOSED','Source predecessor is not recorded as Closed; reorganisation retained with its actual status. This may be valid continuation or a lifecycle data discrepancy.',
        o.disposition='migrated' AND p.status_code<>'2'),
    ('RECEIVER_OUTCOME_CONFLICT','Source merge classification retained although the receiver appears newly opened; review the source lifecycle evidence.',
        o.disposition='migrated' AND e.receiver_outcome=2 AND o.link_type IN ('1L','6','2O','2P','2Q')),
    ('CHRONOLOGY_CONFLICT','Known lifecycle dates conflict with the source relationship; source assertion retained for review without changing dates.',
        o.disposition='migrated' AND (s.open_date>p.close_date+1 OR s.close_date<=p.close_date)),
    ('MISSING_LINK_DATE','Source link date is missing; no date has been invented.',o.link_date IS NULL),
    ('DIRECTION_RECONCILED','Source amalgamation direction conflicts with Closed/Open lifecycle evidence; migrated direction reconciled and original assertion preserved.',
        o.disposition='migrated' AND o.link_type IN ('6.1','6.2')
        AND a.predecessor IS DISTINCT FROM CASE WHEN o.link_type='6.1' THEN o.linked_urn ELSE o.urn END),
    ('UNRESOLVED_SOURCE_LINK','Direction, lifecycle or grouping evidence is insufficient or conflicting; original source link retained for review without an invented relationship.',
        o.disposition='unresolved')
) w(issue_code,message,applies)
WHERE o.migration_run_id='__RUN_ID__' AND w.applies
  AND o.link_type IN ('1','2','1F','2F','1I','1L','6','6.1','6.2','2K','2A','2O','2P','2Q');
INSERT INTO migration.reorganisation_discovery_event(migration_run_id,event_key,pattern,disposition,reason,establishment_reorganisation_id,evidence)
SELECT '__RUN_ID__',g.component,coalesce(p.name,'Unclassified'),g.disposition,g.reason,CASE WHEN g.disposition='migrated' THEN g.event_id END,
jsonb_build_object('rule_version','bau-succession-v9','classification_basis',g.classification_basis,
 'replaced_event_ids',coalesce(to_jsonb(g.replaced_event_ids),
    (SELECT prior.replaced_event_ids FROM discovery_prior_replacements prior WHERE prior.establishment_reorganisation_id=g.event_id)),
 'source_classifications',(SELECT jsonb_agg(DISTINCT jsonb_build_object('code',l.link_type,'label',l.source_label))
   FROM discovery_assertion a JOIN discovery_edge e ON e.predecessor=a.predecessor AND e.successor=a.successor
   JOIN discovery_links l USING(source_link_id) WHERE e.component=g.component),
 'pairs',
 (SELECT jsonb_agg(jsonb_build_object('predecessor_urn',e.predecessor,'successor_urn',e.successor,'grouping_boundary',e.boundary,
    'boundary_basis',CASE WHEN e.continued_source_split THEN 'split_link_and_receiver_opening' ELSE 'predecessor_closure' END,
    'receiver_outcome',e.receiver_outcome)) FROM discovery_edge e WHERE e.component=g.component),
 'source_participants',(SELECT jsonb_agg(to_jsonb(s) ORDER BY s.urn) FROM discovery_source s JOIN
   (SELECT predecessor AS urn FROM discovery_edge WHERE component=g.component UNION SELECT successor FROM discovery_edge WHERE component=g.component) x USING(urn)),
 'source_link_ids',(SELECT jsonb_agg(a.source_link_id ORDER BY a.source_link_id) FROM discovery_assertion a JOIN discovery_edge e ON e.predecessor=a.predecessor AND e.successor=a.successor WHERE e.component=g.component))
FROM discovery_event g LEFT JOIN establishment.reorganisation_pattern p ON p.reorganisation_pattern_id=g.pattern_id;
\echo Reorganisations: event evidence written
\echo Reorganisations [7/7]: recording unresolved links and run summary
INSERT INTO migration.relationship_load_error(migration_run_id,urn,relationship_kind,error_message,source_row)
SELECT migration_run_id,coalesce(urn,0),CASE WHEN link_type IN ('4','5','CC') THEN 'association-unresolved' ELSE 'reorganisation-unresolved' END,reason,to_jsonb(o)
FROM migration.reorganisation_link_observation o WHERE migration_run_id='__RUN_ID__' AND disposition='unresolved';
UPDATE migration.migration_run SET notes=jsonb_set(coalesce(notes::jsonb,'{}'),'{reorganisation_discovery}',
 (SELECT jsonb_build_object('rule_version','bau-succession-v9','source_links',count(*),'migrated',count(*) FILTER(WHERE disposition='migrated'),
 'unresolved',count(*) FILTER(WHERE disposition='unresolved'),
 'associations',count(*) FILTER(WHERE disposition='association'),'not_applicable',count(*) FILTER(WHERE disposition='not_applicable'),
 'archived',count(*) FILTER(WHERE disposition='excluded_archived'),
 'dq_warnings',(SELECT count(*) FROM migration.reorganisation_dq_warning WHERE migration_run_id='__RUN_ID__')) FROM migration.reorganisation_link_observation WHERE migration_run_id='__RUN_ID__'))::text
WHERE migration_run_id='__RUN_ID__';
COMMIT;
\echo Reorganisations: bulk discovery committed
