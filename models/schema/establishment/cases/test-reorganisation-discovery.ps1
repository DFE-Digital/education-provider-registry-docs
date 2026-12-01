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
    $labels=@{'1'='Predecessor';'2'='Successor';'2K'='Result of Amalgamation';'6.1'='Predecessor - amalgamated';'6.2'='Successor - amalgamated'}
    foreach($l in $links){$l|Add-Member NoteProperty archived 0; $l|Add-Member NoteProperty source_label $(if($labels.ContainsKey([string]$l.link_type)){$labels[[string]$l.link_type]}else{[string]$l.link_type})}
    $linksPath=Join-Path $workspace 'links.csv'
    $links|Select-Object source_link_id,urn,linked_urn,link_type,link_date,archived,source_label|ConvertTo-Csv -NoTypeInformation -Delimiter '|'|Set-Content $linksPath -Encoding UTF8
    $overrides=(Get-Content (Join-Path $root 'migration/reorganisation-accepted-overrides.json') -Raw|ConvertFrom-Json).cases
    $reserved=@(foreach($o in $overrides){foreach($p in $o.succession_pairs){@{a=[int]$p.predecessor_urn;b=[int]$p.successor_urn}};foreach($p in $o.provision_transfer_pairs){@{a=[int]$p.origin_urn;b=[int]$p.recipient_urn}}})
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
'@
    $body=Get-Content (Join-Path $root 'migration/discover-establishment-reorganisations.sql') -Raw
    $body=[regex]::Replace($body,'(?m)^BEGIN;\s*$','')
    $body=[regex]::Replace($body,'(?m)^COMMIT;\s*$','')
    $checks=@'
DO $$ BEGIN
 IF (SELECT count(*) FROM establishment.establishment_reorganisation)<>13 OR (SELECT count(*) FROM establishment.establishment_succession)<>17 THEN RAISE EXCEPTION 'Wrong automatic event or pair counts'; END IF;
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
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN (90119,90120) AND disposition='unresolved')<>2 THEN RAISE EXCEPTION 'Generic links with unknown receiver opening date must remain unresolved'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession x JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE x.predecessor_establishment_id=md5('discovery-test:131222')::uuid AND x.successor_establishment_id=md5('discovery-test:122244')::uuid AND r.reorganisation_pattern_id=3) THEN RAISE EXCEPTION 'Belford amalgamation direction or missing opening date not handled'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id IN(28712,28713) AND disposition='migrated' AND reason IS NULL)<>2 THEN RAISE EXCEPTION 'Belford source assertions lost or warnings treated as rejections'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.reorganisation_participant p JOIN establishment.establishment_lifecycle l USING(establishment_id) WHERE p.establishment_id=md5('discovery-test:122244')::uuid AND p.reorganisation_outcome_id=3 AND l.open_date IS NULL) THEN RAISE EXCEPTION 'Belford receiver outcome or unknown opening date changed'; END IF;
 IF (SELECT link_date FROM migration.reorganisation_link_observation WHERE source_link_id=28713)<>'2018-09-01'::date THEN RAISE EXCEPTION 'Reciprocal source date overwritten'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(28712,28713) AND issue_code IN('DIRECTION_RECONCILED','MISSING_RECEIVER_OPEN_DATE'))<>4 THEN RAISE EXCEPTION 'Belford DQ warnings missing'; END IF;
 IF NOT EXISTS(SELECT 1 FROM establishment.establishment_succession x JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE x.predecessor_establishment_id=md5('discovery-test:900080')::uuid AND x.successor_establishment_id=md5('discovery-test:900081')::uuid AND r.reorganisation_pattern_id=2 AND r.effective_date IS NULL) THEN RAISE EXCEPTION 'Unknown closure boundary was rejected or event date invented'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90201,90202) AND issue_code='MISSING_PREDECESSOR_CLOSE_DATE')<>2 THEN RAISE EXCEPTION 'Missing closure date warning absent'; END IF;
 IF EXISTS(SELECT 1 FROM establishment.reorganisation_participant WHERE establishment_id IN(md5('discovery-test:900090')::uuid,md5('discovery-test:900100')::uuid)) THEN RAISE EXCEPTION 'Contradictory chronology or ambiguous direction created an event'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_dq_warning WHERE source_link_id IN(90203,90204,90205,90206) AND issue_code='UNRESOLVED_SOURCE_LINK')<>4 THEN RAISE EXCEPTION 'Unresolved source evidence not flagged'; END IF;
 IF (SELECT source_label FROM migration.reorganisation_link_observation WHERE source_link_id=14636)<>'Result of Amalgamation' THEN RAISE EXCEPTION 'Source classification label not preserved'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation o JOIN establishment.establishment_reorganisation r USING(establishment_reorganisation_id) WHERE o.source_link_id IN (90101,90102,90103,90104) AND r.reorganisation_pattern_id=3)<>4 THEN RAISE EXCEPTION 'Explicit 6.1/6.2 or 2K was overridden by topology'; END IF;
 IF (SELECT count(*) FROM migration.reorganisation_link_observation WHERE source_link_id BETWEEN 90105 AND 90110 AND disposition='unresolved')<>6 THEN RAISE EXCEPTION 'Conflicting source classifications or ambiguous multi-receiver amalgamation was silently reclassified'; END IF;
END $$;
CREATE TEMP TABLE first_warnings AS SELECT * FROM migration.reorganisation_dq_warning;
CREATE TEMP TABLE first_events AS SELECT * FROM establishment.establishment_reorganisation;
CREATE TEMP TABLE first_pairs AS SELECT * FROM establishment.establishment_succession;
DROP TABLE discovery_event,discovery_classification,discovery_edge,discovery_pair_evidence,discovery_assertion,discovery_reserved,discovery_selection,discovery_links,discovery_source;
'@
    $finish=@'
DO $$ BEGIN
 IF (SELECT count(*) FROM establishment.establishment_reorganisation)<>13 OR EXISTS(SELECT * FROM first_events EXCEPT SELECT * FROM establishment.establishment_reorganisation) OR EXISTS(SELECT * FROM first_pairs EXCEPT SELECT * FROM establishment.establishment_succession) THEN RAISE EXCEPTION 'Discovery is not idempotent'; END IF;
 IF EXISTS(SELECT * FROM first_warnings EXCEPT SELECT * FROM migration.reorganisation_dq_warning) OR (SELECT count(*) FROM first_warnings)<>(SELECT count(*) FROM migration.reorganisation_dq_warning) THEN RAISE EXCEPTION 'Warnings were lost or duplicated on rerun'; END IF;
 IF (SELECT count(*) FROM migration.relationship_load_error)<>15 THEN RAISE EXCEPTION 'Rerunning duplicated reconciliation errors'; END IF;
END $$;
SELECT 'PASS: bulk discovery finds unlisted conversion, groups amalgamation/split, separates Leeds events, accounts for every link and preserves identities on rerun' AS result;
ROLLBACK;
'@
    $sql=($ddl+"`n"+$seed+"`n"+$setup+"`n"+$evidenceDdl+"`n"+$body+"`n"+$checks+"`n"+$body+"`n"+$finish).
        Replace('__RUN_ID__',"$run").Replace('__PARTICIPANTS_PATH__',$peoplePath.Replace('\','/').Replace("'","''")).
        Replace('__LINKS_PATH__',$linksPath.Replace('\','/').Replace("'","''")).Replace('__URNS__','').
        Replace('__RESERVED_PAIRS__',(ConvertTo-Json -InputObject $reserved -Compress).Replace("'","''")).Replace('__LINK_COUNT__',"$($links.Count)").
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
