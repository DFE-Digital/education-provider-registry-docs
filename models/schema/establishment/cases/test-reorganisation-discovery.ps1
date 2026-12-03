# Verify discovery without the case catalogue; all test data rolls back.
[CmdletBinding()]
param([int]$Port=5433,[string]$Database='establishment')
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot)
$workspace=Join-Path ([IO.Path]::GetTempPath()) ('epr-discovery-test-'+[guid]::NewGuid().ToString('N'))
$schema='epr_discovery_'+[guid]::NewGuid().ToString('N')
$evidence=$schema+'_evidence'
[void](New-Item -ItemType Directory -Path $workspace)
try {
    $people=@(Import-Csv (Join-Path $PSScriptRoot 'fixtures/reorganisation-participants.csv') -Delimiter '|')
    $people+=@([pscustomobject]@{urn=900001;status_code='2';open_date='NULL';close_date='2020-01-01'},[pscustomobject]@{urn=900002;status_code='1';open_date='2020-01-02';close_date='NULL'})
    $people+=@([pscustomobject]@{urn=900003;status_code='2';open_date='NULL';close_date='2019-01-01'},[pscustomobject]@{urn=900004;status_code='1';open_date='2019-01-02';close_date='NULL'})
    foreach($pair in @(@(900010,900011),@(900012,900013),@(900020,900021),@(900030,900031),@(900040,900041),@(900050,900051),@(900060,900061),@(900070,900071))){
        $people+=[pscustomobject]@{urn=$pair[0];status_code='2';open_date='NULL';close_date='2020-01-01'}
        $people+=[pscustomobject]@{urn=$pair[1];status_code='1';open_date=$(if($pair[0] -in @(900010,900030,900040,900050)){'2010-01-01'}else{'2020-01-02'});close_date='NULL'}
    }
    $people+=[pscustomobject]@{urn=900032;status_code='1';open_date='2010-01-01';close_date='NULL'}
    $people+=[pscustomobject]@{urn=900052;status_code='1';open_date='2010-01-01';close_date='NULL'}
    foreach($person in $people){if($person.urn -in @(900061,900071)){$person.open_date='NULL'}}
    $people+=@(
        [pscustomobject]@{urn=131222;status_code='2';open_date='2006-04-01';close_date='2018-08-31'},
        [pscustomobject]@{urn=122244;status_code='1';open_date='NULL';close_date='NULL'},
        [pscustomobject]@{urn=900080;status_code='2';open_date='NULL';close_date='NULL'},
        [pscustomobject]@{urn=900081;status_code='1';open_date='NULL';close_date='NULL'},
        [pscustomobject]@{urn=900090;status_code='2';open_date='NULL';close_date='2020-01-01'},
        [pscustomobject]@{urn=900091;status_code='1';open_date='2022-01-01';close_date='NULL'},
        [pscustomobject]@{urn=900100;status_code='1';open_date='NULL';close_date='NULL'},
        [pscustomobject]@{urn=900101;status_code='1';open_date='NULL';close_date='NULL'}
    )
    foreach($associationUrn in @(132951,136044,137213,137667)){$people+=[pscustomobject]@{urn=$associationUrn;status_code='1';open_date='NULL';close_date='NULL'}}
    $people+=@(
        [pscustomobject]@{urn=900120;status_code='1';open_date='2009-09-01';close_date='NULL'},
        [pscustomobject]@{urn=900121;status_code='1';open_date='2018-07-01';close_date='NULL'},
        [pscustomobject]@{urn=900110;status_code='1';open_date='2010-01-01';close_date='NULL'},
        [pscustomobject]@{urn=900111;status_code='1';open_date='2015-01-01';close_date='NULL'}
    )
    $people+=@(
        [pscustomobject]@{urn=900130;status_code='2';open_date='2010-01-01';close_date='2025-01-01'},
        [pscustomobject]@{urn=900131;status_code='1';open_date='2021-02-03';close_date='NULL'},
        [pscustomobject]@{urn=900132;status_code='1';open_date='2021-02-03';close_date='NULL'},
        [pscustomobject]@{urn=900133;status_code='1';open_date='2022-02-03';close_date='NULL'},
        [pscustomobject]@{urn=900150;status_code='1';open_date='2010-01-01';close_date='NULL'},
        [pscustomobject]@{urn=900151;status_code='1';open_date='2020-01-01';close_date='NULL'},
        [pscustomobject]@{urn=900152;status_code='1';open_date='2020-01-01';close_date='NULL'}
    )
    foreach($p in $people){
        $p|Add-Member NoteProperty type_code $(if([int]$p.urn -in @(136494,137077)){'34'}else{'05'})
        $p|Add-Member NoteProperty reason_opened_code '10'
        $p|Add-Member NoteProperty reason_closed_code '10'
    }
    $peoplePath=Join-Path $workspace 'people.csv'
    $people|Select-Object urn,status_code,open_date,close_date,type_code,reason_opened_code,reason_closed_code|ConvertTo-Csv -NoTypeInformation -Delimiter '|'|Set-Content $peoplePath -Encoding UTF8
    $links=@(Import-Csv (Join-Path $PSScriptRoot 'fixtures/reorganisation-links.csv') -Delimiter '|')
    $links+=@(
        [pscustomobject]@{source_link_id=90001;urn=900001;linked_urn=900002;link_type='2';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90002;urn=900002;linked_urn=900001;link_type='1';link_date='2020-01-02'},
        [pscustomobject]@{source_link_id=90003;urn=900001;linked_urn=137077;link_type='CC';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90004;urn=900001;linked_urn=137077;link_type='9';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90005;urn=900003;linked_urn=900004;link_type='2';link_date='2019-01-01'},
        [pscustomobject]@{source_link_id=90006;urn=900004;linked_urn=900003;link_type='1';link_date='2019-01-02'}
    )
    foreach($spec in @(@(90101,900010,900011,'6.2','6.1'),@(90103,900012,900013,'2K','2K'),@(90105,900020,900021,'6.2','1F'),@(90107,900030,900031,'2K','2K'),@(90109,900030,900032,'2K','2K'),@(90111,900040,900041,'2','1'),@(90113,900050,900051,'2O','1I'),@(90115,900050,900052,'2P','1I'),@(90117,900060,900061,'6','1L'),@(90119,900070,900071,'2','1'))){
        $links+=[pscustomobject]@{source_link_id=$spec[0];urn=$spec[1];linked_urn=$spec[2];link_type=$spec[3];link_date='2020-01-01'}
        $links+=[pscustomobject]@{source_link_id=([int]$spec[0]+1);urn=$spec[2];linked_urn=$spec[1];link_type=$spec[4];link_date='2020-01-01'}
    }
    foreach($spec in @(@(28712,131222,122244,'6.1','6.2','2018-08-31'),@(90201,900080,900081,'6','1L','NULL'),@(90203,900090,900091,'6','1L','2020-01-01'),@(90205,900100,900101,'2K','2K','NULL'))){
        $links+=[pscustomobject]@{source_link_id=$spec[0];urn=$spec[1];linked_urn=$spec[2];link_type=$spec[3];link_date=$spec[5]}
        $links+=[pscustomobject]@{source_link_id=([int]$spec[0]+1);urn=$spec[2];linked_urn=$spec[1];link_type=$spec[4];link_date=$spec[5]}
    }
    foreach($link in $links){if($link.source_link_id -eq 28713){$link.link_date='2018-09-01'}}
    foreach($spec in @(@(90301,136044,'2010-07-02'),@(90303,137213,'2012-08-10'),@(90305,137667,'2018-07-02'))){
        $links+=[pscustomobject]@{source_link_id=$spec[0];urn=132951;linked_urn=$spec[1];link_type='5';link_date=$spec[2]}
        $links+=[pscustomobject]@{source_link_id=([int]$spec[0]+1);urn=$spec[1];linked_urn=132951;link_type='4';link_date=$spec[2]}
    }
    $links+=[pscustomobject]@{source_link_id=90008;urn=137077;linked_urn=900001;link_type='CC';link_date='2020-01-02'}
    $links+=[pscustomobject]@{source_link_id=90009;urn=900001;linked_urn=900001;link_type='CC';link_date='2020-01-01'}
    $links+=[pscustomobject]@{source_link_id=90307;urn=132951;linked_urn=900004;link_type='5';link_date='2020-01-01'}
    $links+=[pscustomobject]@{source_link_id=90601;urn=900121;linked_urn=900120;link_type='1F';link_date='2018-07-01'}
    $links+=[pscustomobject]@{source_link_id=90602;urn=900120;linked_urn=900121;link_type='2F';link_date='2018-07-01'}
    $links+=[pscustomobject]@{source_link_id=90401;urn=900110;linked_urn=900111;link_type='2';link_date='2015-01-01'}
    $links+=[pscustomobject]@{source_link_id=90402;urn=900111;linked_urn=900110;link_type='1';link_date='2015-01-01'}
    foreach($spec in @(@(90701,900130,900131,'2021-02-03'),@(90703,900130,900132,'2021-02-03'),@(90705,900130,900133,'2022-02-03'),@(90707,900150,900151,'2020-01-01'),@(90709,900150,900152,'2020-01-01'))){
        $links+=[pscustomobject]@{source_link_id=$spec[0];urn=$spec[1];linked_urn=$spec[2];link_type='2F';link_date=$spec[3]}
        $links+=[pscustomobject]@{source_link_id=([int]$spec[0]+1);urn=$spec[2];linked_urn=$spec[1];link_type='1F';link_date=$(if($spec[1] -eq 900150){'2020-02-01'}else{$spec[3]})}
    }
    $labels=@{'1'='Predecessor';'2'='Successor';'2K'='Result of Amalgamation';'6.1'='Predecessor - amalgamated';'6.2'='Successor - amalgamated'}
    $links+=@(
        [pscustomobject]@{source_link_id=90501;urn=900050;linked_urn=900051;link_type='2Q';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90502;urn=900050;linked_urn=900051;link_type='2Q';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90503;urn=900010;linked_urn=900011;link_type='2A';link_date='2020-01-01'},
        [pscustomobject]@{source_link_id=90504;urn=900040;linked_urn=900041;link_type='2O';link_date='2020-01-01'}
    )
    foreach($l in $links){$l|Add-Member NoteProperty archived 0; $l|Add-Member NoteProperty source_label $(if($labels.ContainsKey([string]$l.link_type)){$labels[[string]$l.link_type]}else{[string]$l.link_type})}
    $linksPath=Join-Path $workspace 'links.csv'
    $links|Select-Object source_link_id,urn,linked_urn,link_type,link_date,archived,source_label|ConvertTo-Csv -NoTypeInformation -Delimiter '|'|Set-Content $linksPath -Encoding UTF8
    $run=[guid]::NewGuid()
    $ddl=Get-Content (Join-Path $root 'establishment/establishment-schema.sql') -Raw
    $ddl=[regex]::Replace($ddl,'(?m)^COMMIT;\s*$','')
    $seed=Get-Content (Join-Path $root 'seed/seed-reorganisation-reference-data.sql') -Raw
    $evidenceDdl=Get-Content (Join-Path $root 'migration/reorganisation-discovery-schema.sql') -Raw
    $setup=@'
CREATE SCHEMA migration;
CREATE TABLE migration.migration_run(migration_run_id uuid PRIMARY KEY,notes text);
CREATE TABLE migration.relationship_load_error(migration_run_id uuid,urn integer,relationship_kind text,error_message text,source_row jsonb);
CREATE TABLE migration.establishment_load_error(migration_run_id uuid,urn integer,error_message text);
INSERT INTO migration.migration_run VALUES('__RUN_ID__','{}');
INSERT INTO establishment.establishment_type_category(code,name) VALUES(990001,'Discovery test category');
INSERT INTO establishment.establishment_type(code,name,establishment_type_category_id) SELECT '__discovery_test__','Discovery type',establishment_type_category_id FROM establishment.establishment_type_category WHERE code=990001;
INSERT INTO establishment.establishment_status(code,name) VALUES(1,'Open'),(2,'Closed');
CREATE TEMP TABLE fixture_source(urn integer,status_code text,open_date text,close_date text,type_code text,reason_opened_code text,reason_closed_code text);
\copy fixture_source FROM '__PARTICIPANTS_PATH__' WITH(FORMAT csv,HEADER true,DELIMITER '|',NULL 'NULL',FORCE_NULL(open_date,close_date))
INSERT INTO establishment.establishment(establishment_id,urn,name,establishment_type_id) SELECT md5('discovery-test:'||urn)::uuid,urn,'Test '||urn,establishment_type_id FROM fixture_source CROSS JOIN establishment.establishment_type WHERE code='__discovery_test__' AND urn<>900004;
INSERT INTO establishment.establishment_lifecycle(establishment_id,establishment_status_id,open_date,close_date) SELECT md5('discovery-test:'||urn)::uuid,s.establishment_status_id,f.open_date::date,f.close_date::date FROM fixture_source f JOIN establishment.establishment_status s ON s.code::text=f.status_code WHERE f.urn<>900004;
INSERT INTO establishment.establishment_reorganisation(establishment_reorganisation_id,reorganisation_pattern_id,description)
SELECT md5('prior-spinout:'||urn)::uuid,5,'Controlled earlier inferred spin-out' FROM (VALUES(900131),(900132)) x(urn);
INSERT INTO establishment.reorganisation_participant(establishment_reorganisation_id,establishment_id,reorganisation_outcome_id)
SELECT md5('prior-spinout:'||receiver)::uuid,md5('discovery-test:'||member)::uuid,outcome
FROM (VALUES(900131,900130,3),(900131,900131,2),(900132,900130,3),(900132,900132,2)) x(receiver,member,outcome);
INSERT INTO establishment.establishment_provision_transfer(origin_establishment_id,recipient_establishment_id,establishment_reorganisation_id)
SELECT md5('discovery-test:900130')::uuid,md5('discovery-test:'||urn)::uuid,md5('prior-spinout:'||urn)::uuid FROM (VALUES(900131),(900132)) x(urn);
'@
    $body=Get-Content (Join-Path $root 'migration/discover-establishment-reorganisations.sql') -Raw
    $body=[regex]::Replace($body,'(?m)^BEGIN;\s*$','')
    $body=[regex]::Replace($body,'(?m)^COMMIT;\s*$','')
    $checks=@'
DO $$ BEGIN
 IF (SELECT count(*) FROM establishment.establishment_reorganisation)<>24 OR (SELECT count(*) FROM establishment.establishment_succession)<>26 THEN RAISE EXCEPTION 'Wrong automatic event or pair counts'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession s JOIN establishment.establishment p ON p.establishment_id=s.predecessor_establishment_id JOIN establishment.establishment q ON q.establishment_id=s.successor_establishment_id WHERE p.urn=900001 AND q.urn=900002) THEN RAISE EXCEPTION 'Unlisted conversion was omitted'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation)<>__LINK_COUNT__ THEN RAISE EXCEPTION 'Source accounting incomplete'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN (90005,90006) AND disposition='unresolved')<>2 OR EXISTS(SELECT 1 FROM establishment.reorganisation_participant WHERE establishment_id=md5('discovery-test:900003')::uuid) THEN RAISE EXCEPTION 'Missing endpoint created a partial event'; END IF;
 IF (SELECT disposition FROM migration.reorganisation_link_observation WHERE source_link_id=90003)<>'association' OR (SELECT disposition FROM migration.reorganisation_link_observation WHERE source_link_id=90004)<>'unresolved' THEN RAISE EXCEPTION 'Unsupported links were silently lost or invented'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_reorganisation r
 JOIN establishment.reorganisation_participant p USING(establishment_reorganisation_id)
 JOIN establishment.establishment e USING(establishment_id)
 WHERE r.reorganisation_pattern_id=3 AND e.urn=135771 AND p.reorganisation_outcome_id=3) THEN RAISE EXCEPTION '2K was not honoured as Amalgamation with a Continued successor'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE p.establishment_id=md5('discovery-test:900041')::uuid AND p.reorganisation_outcome_id=3 AND r.reorganisation_pattern_id=2) THEN RAISE EXCEPTION 'Generic merge inference changed'; END IF;
 IF (SELECT count(*) FROM establishment.establishment_succession s JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE s.predecessor_establishment_id=md5('discovery-test:900050')::uuid AND r.reorganisation_pattern_id=2)<>2 THEN RAISE EXCEPTION 'Source Merge with multiple continuing receivers was not preserved'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) JOIN establishment.establishment_lifecycle l USING(establishment_id) WHERE p.establishment_id=md5('discovery-test:900061')::uuid AND p.reorganisation_outcome_id=3 AND r.reorganisation_pattern_id=2 AND l.open_date IS NULL) THEN RAISE EXCEPTION 'Explicit Merge with unknown receiver opening date was omitted or fabricated a date'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN (90119,90120) AND disposition='migrated')<>2 THEN RAISE EXCEPTION 'Generic direction with missing dates should migrate with warnings'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession x JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE x.predecessor_establishment_id=md5('discovery-test:131222')::uuid AND x.successor_establishment_id=md5('discovery-test:122244')::uuid AND r.reorganisation_pattern_id=3) THEN RAISE EXCEPTION 'Belford amalgamation direction or missing opening date not handled'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN(28712,28713) AND disposition='migrated' AND reason IS NULL)<>2 THEN RAISE EXCEPTION 'Belford source assertions lost or warnings treated as rejections'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_lifecycle l USING(establishment_id) WHERE p.establishment_id=md5('discovery-test:122244')::uuid AND p.reorganisation_outcome_id=3 AND l.open_date IS NULL) THEN RAISE EXCEPTION 'Belford receiver outcome or unknown opening date changed'; END IF;
 IF (SELECT link_date FROM migration.reorganisation_link_observation WHERE source_link_id=28713)<>'2018-09-01'::date THEN RAISE EXCEPTION 'Reciprocal source date overwritten'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(28712,28713) AND issue_code IN('DIRECTION_RECONCILED','MISSING_RECEIVER_OPEN_DATE'))<>4 THEN RAISE EXCEPTION 'Belford DQ warnings missing'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession x JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE x.predecessor_establishment_id=md5('discovery-test:900080')::uuid AND x.successor_establishment_id=md5('discovery-test:900081')::uuid AND r.reorganisation_pattern_id=2 AND r.effective_date IS NULL) THEN RAISE EXCEPTION 'Unknown closure boundary was rejected or event date invented'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90201,90202) AND issue_code='MISSING_PREDECESSOR_CLOSE_DATE')<>2 THEN RAISE EXCEPTION 'Missing closure date warning absent'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.reorganisation_participant WHERE establishment_id=md5('discovery-test:900100')::uuid) THEN RAISE EXCEPTION 'Ambiguous direction invented an event'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90205,90206) AND issue_code='UNRESOLVED_SOURCE_LINK')<>2 THEN RAISE EXCEPTION 'Unresolved source evidence not flagged'; END IF;
 IF (SELECT source_label FROM migration.reorganisation_link_observation WHERE source_link_id=14636)<>'Result of Amalgamation' THEN RAISE EXCEPTION 'Source classification label not preserved'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation o JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE o.source_link_id IN (90101,90102,90103,90104) AND r.reorganisation_pattern_id=3)<>4 THEN RAISE EXCEPTION 'Explicit 6.1/6.2 or 2K was overridden by topology'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id BETWEEN 90105 AND 90110 AND disposition='unresolved')<>6 THEN RAISE EXCEPTION 'Conflicting source classifications or ambiguous multi-receiver amalgamation was silently reclassified'; END IF;
END $$;
DO $$ BEGIN
 IF (SELECT count(*) FROM establishment.establishment_association WHERE establishment_association_type_id=1 AND first_establishment_id=md5('discovery-test:132951')::uuid)<>3 THEN RAISE EXCEPTION 'Sleaford reciprocal links did not become three associations'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id BETWEEN 90301 AND 90306 AND disposition='association' AND establishment_association_id IS NOT NULL)<>6 THEN RAISE EXCEPTION 'Association provenance missing'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.reorganisation_participant WHERE establishment_id=md5('discovery-test:132951')::uuid) THEN RAISE EXCEPTION 'Association incorrectly became a reorganisation'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.establishment_association WHERE establishment_association_type_id=2 AND link_date IS NOT NULL) THEN RAISE EXCEPTION 'Conflicting reciprocal association dates were silently resolved'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90003,90008) AND issue_code='ASSOCIATION_DATE_CONFLICT')<>2 THEN RAISE EXCEPTION 'Conflicting association dates not flagged'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN(90009,90307) AND disposition='unresolved' AND establishment_association_id IS NULL)<>2 THEN RAISE EXCEPTION 'Self/missing endpoint association was created'; END IF;
 IF (SELECT count(*) FROM establishment.establishment_association WHERE establishment_association_type_id=2)<>1 THEN RAISE EXCEPTION 'Children centre association omitted'; END IF;
END $$;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_provision_transfer t JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE t.origin_establishment_id=md5('discovery-test:900120')::uuid AND t.recipient_establishment_id=md5('discovery-test:900121')::uuid AND r.reorganisation_pattern_id=5 AND EXISTS(SELECT 1 FROM migration.reorganisation_dq_warning w WHERE w.establishment_reorganisation_id=r.establishment_reorganisation_id AND w.issue_code='PREDECESSOR_NOT_CLOSED')) THEN RAISE EXCEPTION 'Unreviewed open predecessor split did not produce a warned spin-out'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_lifecycle l USING(establishment_id) WHERE p.establishment_id=md5('discovery-test:900120')::uuid AND p.reorganisation_outcome_id=3 AND l.close_date IS NULL) THEN RAISE EXCEPTION 'Open predecessor was incorrectly forced Closed'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession t JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE t.predecessor_establishment_id=md5('discovery-test:900110')::uuid AND EXISTS(SELECT 1 FROM migration.reorganisation_dq_warning w WHERE w.establishment_reorganisation_id=r.establishment_reorganisation_id AND w.issue_code='PREDECESSOR_NOT_CLOSED')) THEN RAISE EXCEPTION 'Generic open predecessor was discarded'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90601,90602,90401,90402) AND issue_code='PREDECESSOR_NOT_CLOSED')<>4 THEN RAISE EXCEPTION 'Open predecessor warnings missing'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90203,90204) AND issue_code='CHRONOLOGY_CONFLICT')<>2 THEN RAISE EXCEPTION 'Chronology discrepancy was not retained with warnings'; END IF;
END $$;
DO $$ BEGIN IF EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='establishment.establishment_reorganisation'::regclass AND attname='data_quality_warnings' AND NOT attisdropped) THEN RAISE EXCEPTION 'DQ metadata must not be stored on the business entity'; END IF; END $$;
CREATE TEMP TABLE first_associations AS SELECT * FROM establishment.establishment_association;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_index i JOIN pg_attribute a ON a.attrelid=i.indrelid AND a.attnum=ANY(i.indkey) WHERE i.indrelid='discovery_edge'::regclass AND a.attname='component' AND i.indisvalid AND NOT i.indcheckxmin) THEN RAISE EXCEPTION 'Component lookup index is unusable within the migration transaction'; END IF;
 IF (SELECT array_agg(f.reorganisation_effect_type_id ORDER BY f.reorganisation_effect_type_id) FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id) WHERE p.establishment_id=md5('discovery-test:900051')::uuid) IS DISTINCT FROM ARRAY[1,2] THEN RAISE EXCEPTION 'Combined 2Q/2O evidence must produce two distinct effects on the receiver'; END IF;
 IF (SELECT array_agg(f.reorganisation_effect_type_id ORDER BY f.reorganisation_effect_type_id) FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id) WHERE p.establishment_id=md5('discovery-test:900041')::uuid) IS DISTINCT FROM ARRAY[1] THEN RAISE EXCEPTION '2O age range effect missing or assigned incorrectly'; END IF;
 IF (SELECT array_agg(f.reorganisation_effect_type_id ORDER BY f.reorganisation_effect_type_id) FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id) WHERE p.establishment_id=md5('discovery-test:900052')::uuid) IS DISTINCT FROM ARRAY[2] THEN RAISE EXCEPTION '2P capacity effect missing or assigned incorrectly'; END IF;
 IF (SELECT array_agg(f.reorganisation_effect_type_id ORDER BY f.reorganisation_effect_type_id) FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id) WHERE p.establishment_id=md5('discovery-test:900011')::uuid) IS DISTINCT FROM ARRAY[2] THEN RAISE EXCEPTION '2A capacity effect missing or assigned incorrectly'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id) WHERE p.establishment_id IN(md5('discovery-test:900050')::uuid,md5('discovery-test:900010')::uuid)) THEN RAISE EXCEPTION 'Effects were attached to the predecessor'; END IF;
END $$;
CREATE TEMP TABLE first_effects AS SELECT * FROM establishment.reorganisation_effect;
CREATE TEMP TABLE first_transfers AS SELECT * FROM establishment.establishment_provision_transfer;
CREATE TEMP TABLE first_warnings AS SELECT * FROM migration.reorganisation_dq_warning;
CREATE TEMP TABLE first_events AS SELECT * FROM establishment.establishment_reorganisation;
CREATE TEMP TABLE first_pairs AS SELECT * FROM establishment.establishment_succession;
CREATE TEMP TABLE first_errors AS SELECT * FROM migration.relationship_load_error;
DO $$ BEGIN
 IF (SELECT count(DISTINCT establishment_reorganisation_id) FROM migration.reorganisation_link_observation
     WHERE source_link_id IN(29926,29927,29928,29929) AND disposition='migrated')<>1
 THEN RAISE EXCEPTION 'NCEA must be classified automatically as one Split without an override'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_discovery_event WHERE pattern='Split'
     AND evidence->>'classification_basis'='source_split_continued_origin')<>2
 THEN RAISE EXCEPTION 'General relaxation must apply to NCEA and unrelated synthetic URNs'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
     WHERE p.establishment_id=md5('discovery-test:900130')::uuid AND p.reorganisation_outcome_id=3 AND r.reorganisation_pattern_id=4)
 THEN RAISE EXCEPTION 'Later closure must not force the origin Closed at the earlier Split'; END IF;
 IF (SELECT count(DISTINCT p.establishment_reorganisation_id) FROM establishment.reorganisation_participant p WHERE p.establishment_id=md5('discovery-test:900130')::uuid)<>2
 THEN RAISE EXCEPTION 'Different opening boundaries must remain separate events'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
     WHERE p.establishment_id=md5('discovery-test:900150')::uuid AND r.reorganisation_pattern_id=4)
 THEN RAISE EXCEPTION 'Conflicting reciprocal dates must not trigger the Split relaxation'; END IF;
 IF (SELECT jsonb_array_length(evidence->'replaced_event_ids') FROM migration.reorganisation_discovery_event
     WHERE evidence->>'classification_basis'='source_split_continued_origin'
       AND evidence->'source_link_ids' @> '[90701]'::jsonb)<>2
 THEN RAISE EXCEPTION 'General Split conversion must audit the two inferred events it replaced'; END IF;
 IF (SELECT count(DISTINCT s.establishment_reorganisation_id) FROM establishment.establishment_succession s
     JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
     WHERE s.predecessor_establishment_id=md5('discovery-test:121739')::uuid AND r.reorganisation_pattern_id=2)<>1
 OR (SELECT count(*) FROM establishment.establishment_succession WHERE predecessor_establishment_id=md5('discovery-test:121739')::uuid)<>2
 THEN RAISE EXCEPTION 'Sedbergh must be one automatic Merge with two succession pairs, without a case override'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id)
     WHERE p.establishment_id=md5('discovery-test:112445')::uuid AND f.reorganisation_effect_type_id=1)
 OR NOT EXISTS(SELECT 1 FROM establishment.reorganisation_effect f JOIN establishment.reorganisation_participant p USING(reorganisation_participant_id)
     WHERE p.establishment_id=md5('discovery-test:112451')::uuid AND f.reorganisation_effect_type_id=2)
 THEN RAISE EXCEPTION 'Automatic Sedbergh Merge must retain both participant effects'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_provision_transfer t JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id)
     WHERE t.origin_establishment_id=md5('discovery-test:137077')::uuid AND t.recipient_establishment_id=md5('discovery-test:141561')::uuid AND r.reorganisation_pattern_id=5)
 THEN RAISE EXCEPTION 'Rosedale must be an automatic Spin-out without a case override'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.establishment_provision_transfer
     WHERE origin_establishment_id=md5('discovery-test:112451')::uuid AND recipient_establishment_id=md5('discovery-test:112445')::uuid)
 THEN RAISE EXCEPTION 'Automatic discovery must not recreate the unsupported Sedbergh R06 transfer'; END IF;
END $$;
DROP TABLE discovery_prior_replacements,discovery_effect,discovery_event,discovery_classification,discovery_edge,discovery_pair_evidence,discovery_assertion,discovery_selection,discovery_links,discovery_source,discovery_association;
'@
    $finish=@'
DO $$ BEGIN
 IF EXISTS(SELECT * FROM first_effects EXCEPT SELECT * FROM establishment.reorganisation_effect) OR (SELECT count(*) FROM first_effects)<>(SELECT count(*) FROM establishment.reorganisation_effect) THEN RAISE EXCEPTION 'Effects changed or duplicated on rerun'; END IF;
 IF (SELECT count(*) FROM establishment.establishment_reorganisation)<>24 OR EXISTS(SELECT * FROM first_events EXCEPT SELECT * FROM establishment.establishment_reorganisation) OR EXISTS(SELECT * FROM first_pairs EXCEPT SELECT * FROM establishment.establishment_succession) THEN RAISE EXCEPTION 'Discovery is not idempotent'; END IF;
 IF EXISTS(SELECT * FROM first_transfers EXCEPT SELECT * FROM establishment.establishment_provision_transfer) OR (SELECT count(*) FROM first_transfers)<>(SELECT count(*) FROM establishment.establishment_provision_transfer) THEN RAISE EXCEPTION 'Spin-out transfers duplicated on rerun'; END IF;
 IF EXISTS(SELECT * FROM first_associations EXCEPT SELECT * FROM establishment.establishment_association) OR (SELECT count(*) FROM first_associations)<>(SELECT count(*) FROM establishment.establishment_association) THEN RAISE EXCEPTION 'Associations are not idempotent'; END IF;
 IF EXISTS(SELECT * FROM first_warnings EXCEPT SELECT * FROM migration.reorganisation_dq_warning) OR (SELECT count(*) FROM first_warnings)<>(SELECT count(*) FROM migration.reorganisation_dq_warning) THEN RAISE EXCEPTION 'Warnings were lost or duplicated on rerun'; END IF;
 IF (SELECT count(*) FROM migration.relationship_load_error)<>(SELECT count(*) FROM first_errors)
 OR EXISTS(SELECT * FROM first_errors EXCEPT SELECT * FROM migration.relationship_load_error)
 THEN RAISE EXCEPTION 'Rerunning changed or duplicated reconciliation errors'; END IF;
 IF (SELECT jsonb_array_length(evidence->'replaced_event_ids') FROM migration.reorganisation_discovery_event
     WHERE evidence->'source_link_ids' @> '[90701]'::jsonb)<>2
 THEN RAISE EXCEPTION 'Source Split replacement audit was lost on rerun'; END IF;
END $$;
SELECT 'PASS: bulk discovery finds unlisted conversion, groups amalgamation/split, separates Leeds events, accounts for every link and preserves identities on rerun' AS result;
ROLLBACK;
'@
    $sql=($ddl+"`n"+$seed+"`n"+$setup+"`n"+$evidenceDdl+"`n"+$body+"`n"+$checks+"`n"+$body+"`n"+$finish).
        Replace('__RUN_ID__',"$run").Replace('__PARTICIPANTS_PATH__',$peoplePath.Replace('\','/').Replace("'","''")).
        Replace('__LINKS_PATH__',$linksPath.Replace('\','/').Replace("'","''")).Replace('__URNS__','').
        Replace('__LINK_COUNT__',"$($links.Count)").
        Replace('CREATE SCHEMA establishment;',"CREATE SCHEMA $schema;").Replace('establishment.',"$schema.").
        Replace('CREATE SCHEMA migration;',"CREATE SCHEMA $evidence;").Replace('migration.',"$evidence.")
    $file=Join-Path $workspace 'test.sql'
    [IO.File]::WriteAllText($file,$sql,[Text.UTF8Encoding]::new($false))
    & 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -X -w -q -h 127.0.0.1 -p $Port -U postgres -d $Database -v ON_ERROR_STOP=1 -f $file
    if($LASTEXITCODE -ne 0){throw 'Discovery test failed'}
} finally {
    Get-ChildItem -LiteralPath $workspace -File|ForEach-Object {Remove-Item -LiteralPath $_.FullName}
    Remove-Item -LiteralPath $workspace
}
