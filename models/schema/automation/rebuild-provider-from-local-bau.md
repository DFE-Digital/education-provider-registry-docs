# Seed education providers from local BAU

Full and selected runs use source-driven reorganisation discovery without case overrides. The case catalogue is for regression tests only. Use `-RetryExcluded` to retry cached core failures. The older case-specific implementation notes below describe the development history.

This command creates a development dataset in the disposable local PostgreSQL
target. It loads core education provider records and their geography, contact,
lifecycle, main site, measures and provision tables, then a lossy development
set of party, group, group-address, maintenance and SEN data. Governance is not
imported. This is not a reviewed full migration.

For current BAU groups represented in the loaded education provider selection,
populated `EstablishmentGroup` primary address blocks are mapped to the legal
entity or organisation group's administrative address; populated contact blocks
map to contact addresses. BAU county codes are resolved to county names, and
“Not recorded” is left unset. Address start dates are unknown and are not
inferred from group opening dates. Existing current address associations are
preserved; a conflicting current address is logged rather than overwritten.

Source education providers with status Open (`1`), Closed (`2`) or Open, but proposed
to close (`3`) are included. Other statuses are excluded.

From `education-provider-registry-docs`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-local-bau.ps1"
```

The source must be a local SQL Server copy, normally `gias_bau_test_local`.
The command prompts for its reader password unless `EPR_BAU_SQL_PASSWORD` is
set. Use `-UseWindowsAuthentication` for a local Windows-authenticated source.
The target defaults to `127.0.0.1:5433/education_provider`, with PostgreSQL credentials in
`pgpass.conf` or `PGPASSWORD`.

## Loading and failures

### Inspection references

The rebuild imports the complete `dbo.InspectorateName` and `dbo.Inspectorate` dictionaries into one categorised `education_provider.inspectorate` list. Overseas codes retain their leading zeroes. Unknown and Not applicable values create no reference entry or relationship. Archived entries are excluded. The dictionary import and inspection load share one transaction; an unrecognised source code fails that import instead of becoming an absent relationship.

After core providers load, `Import-ProviderInspections` imports inspection details for the loaded providers. British schools overseas (type `37`) use `Establishment.inspectorateName_code`, `inspectorateReport`, `lastInspectionVisit` and `nextInspectionVisit`. Types `08`, `10` and `11` use `IndependentSchools.inspectorate_code` for the inspectorate name. No inspection row is created when all meaningful values are absent. Replay retains existing IDs and clears relationships or records when source details are cleared. The import reconciles a complete snapshot of inspection data for the providers already in the target; it does not add providers outside the core selection.

From the workspace root, rebuild the current local transactional dataset and refresh its Read Projection:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\education-provider-registry-docs\models\schema\automation\rebuild-provider-from-local-bau.ps1" -SqlServer localhost -SourceDatabase gias_bau_test_local -PostgresPort 5433 -PostgresDatabase education_provider
```

This is a full rebuild of the local provider and migration schemas. Omit `-Urn` to retain the full eligible source population. At the default endpoint, the existing replication recovery refreshes all domain tables, including the new inspection tables, into `5432/read_projection`. Restart the prototype with `dotnet run` after the migration completes. The separate inspection import leaves the existing provider fixture CSV format unchanged; newly exported SQL fixtures include the new tables.

### Selecting education providers and their links

A selected rebuild resolves the complete connected set of non-archived BAU
education provider links before resetting the target. It follows links in either
direction and deduplicates reciprocal links, shared neighbours and cycles.
Selecting **113557** therefore also loads **136494**; selecting **136494** also
loads **113557**. The same expansion applies to a list or selection file.

From the workspace root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\education-provider-registry-docs\models\schema\automation\rebuild-provider-from-local-bau.ps1" -Urn 113557
```

For a list, use `-Urn "113557,136494"`. Omit the selection to migrate all eligible
education providers. Both selected and full runs reset the schemas. The target above
is the documented instance on port 5433; for the older local target use
`-PostgresPort 5432 -PostgresDatabase education_provider_local`.

The load order is reference data, all resolved education provider core rows, inspection references, ordinary
relationships, then reorganisations. A full migration likewise runs the
reorganisation phase at the end, after all education provider batches have finished.
Related education providers remain subject to the existing source status filters and
rejection rules; a missing or rejected endpoint is recorded as a
`reorganisation-dependency` rather than creating a partial event.

The normal reorganisation phase discovers events from the complete local BAU
links and lifecycle extracts using `migration/discover-provider-reorganisations.sql`.
It classifies, groups and validates events from source evidence without reading
the case catalogue, an override file or a URN-specific cleanup script. The generic
configured loader and `education-provider/cases/reorganisation-migration-cases.json`
are retained for controlled regression tests only.

| Case | Pattern | Participants | Succession pairs |
| --- | --- | --- | --- |
| R01 | Succession | 2 | 1 |
| R02 | Amalgamation | 2 | 1 |
| R03 | Amalgamation | 4 | 3 |
| R04 | Split | 3 | 2 |
| Total | 4 events | 11 | 7 |

Leeds City College is Continued in R02 and Opened in R03, in separate events.
The four mappings are enabled for local migration testing; their event dates
remain unasserted. Source labels do not automatically classify other events.
Reprocessing assertions preserves existing education provider, event, participant and
pair UUIDs. Conflicting existing events, lifecycle data or dated standalone pairs
stop the case rather than silently replacing those facts. A rebuild still resets
the schemas and recreates the dataset.

Per-case results and source evidence are retained in
`migration.migration_run.notes` under `reorganisations`. Missing endpoints are
recorded in `migration.relationship_load_error`, with no partial event created.
Selection expansion follows all active education provider link types; it does not
classify them as reorganisations. R05-R07 use the accepted local test assumptions described below.

Focused loader tests use isolated schemas and controlled source links:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\education-provider-registry-docs\models\schema\provider\cases\test-reorganisation-migration.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\education-provider-registry-docs\models\schema\automation\tests\test-development-group-address-loader.ps1"
```

The group-address loader test rolls back all database changes when it completes.

### Rebuilding the dataset

The command recreates the disposable target schemas, loads reference dictionaries
and geography, then extracts education provider rows once. PostgreSQL stages the raw
values and attempts batches of 1,000 education providers by default.

The ten source-owned reference maps are built once per migration connection and
retained across batch commits and retries. Dictionaries must remain fixed during
that run. Each batch resolves geography IDs once for validation and insertion,
then resolves education provider IDs once for its child-table writes. These temporary
batch caches roll back with failed attempts and are cleared before the next batch.
Missing-reference, exclusion, geography and model-constraint checks still apply.

On 30 November 2026, an isolated comparison of 10,000 source rows plus six
controlled cases took 20.659 seconds with the previous loader and 18.436 seconds
with these caches (about 11% faster). Both produced identical field-level data
across 74,462 related rows and the same seven rejections, including four deliberate
failures. Test writes rolled back. These sample timings are not a prediction for
the full migration, relationship phases or replication recovery.

The entry point creates one shared migration run for core and relationship
phases and completes it once at the end. The final summary separates eligible
source candidates, cached exclusions, attempted core rows, loaded rows and new
rejections, with per-phase relationship and maintenance outcomes in run notes.
Core batch commits and rejection-cache updates are retained if a later phase fails.

When a batch fails on source data or a model constraint, its writes roll back
and it is split into smaller batches. An individual education provider that still
fails is skipped. All of its partial child rows roll back. Other education providers
continue to load. Source values and model constraints are not changed to make
bad data fit.

The error is recorded in `migration.provider_load_error` with the URN,
PostgreSQL SQLSTATE, message, detail and raw source row. The migration run records
attempted, loaded and skipped counts and ends as `completed` or
`completed_with_errors`. Missing education providers are expected in this development
dataset. Setup, connection, schema and resource failures still stop the command.

Rejected URNs are also added to the checked-in
`models/schema/seed/known-bad-providers.json` list, scoped to the BAU source
database. A later run excludes those URNs before extracting rows, so it does not
rediscover the same bad data. Remove an entry from that file to retry it after its
source data or the model has changed. The per-run migration error table remains
the audit record for rows rejected during that run.

Relationship rows are handled independently after core education providers have
loaded. Only relationships owned by a loaded education provider are considered.
The development projection does not apply reviewed identity mappings; rows that
the target rejects are omitted and recorded in `migration.relationship_load_error`.
This keeps a relationship data set useful for development without treating it as
a source-data or identity-resolution exercise.

Development party links use `migration/load-development-party-relationships.sql`.
The source Group UID identifies a party across its education provider links; matching
names do not merge parties. Conflicting identifiers and model-rejected links are
logged with the PostgreSQL SQLSTATE and error text. Each rejected link rolls back
its own writes. Relationship extracts are staged once per phase and scoped to
loaded education provider owners in PostgreSQL before validation and logging. If a
phase's staging COPY rejects its input, the phase failure is logged without
per-row retries. The summary reports loaded/rejected party links and phase failures
separately. The same staging approach covers group, SEN and maintenance observations.

Quiet loads retain database diagnostics for error logs. Execution failures such
as broken SQL, missing tables or connection failures stop the command instead of
being counted as ordinary source-data exclusions. A maintenance observation phase
failure is recorded as `maintenance-phase` against the first scoped URN, with a
source-row note identifying the whole phase's scope; it is not a rejection of
that education provider. The run completes with errors for tolerated data failures.

The maintenance development phase imports source observations only; it does not
derive maintenance responsibilities. It uses the explicit
`migration/load-development-maintenance-observations.sql` loader rather than
rewriting the checked-in maintenance loader. An education provider with no SEN associations
is an ordinary empty association set and is not logged as malformed.

```sql
SELECT urn, sqlstate, error_message, error_detail
FROM migration.provider_load_error
ORDER BY urn;

SELECT urn, relationship_kind, error_message, source_row
FROM migration.relationship_load_error
ORDER BY recorded_at;

SELECT status, notes
FROM migration.migration_run
WHERE run_type = 'development-provider-seed'
ORDER BY started_at DESC;
```

## Optional choices

- `-Urn "109443,20338"` or `-SelectionFile <json>` restricts the core education provider
  selection. Group declarations in a selection file do not trigger entity imports.
- `-BatchSize 1000` controls the initial batch size. Splitting happens automatically.
- `-KeepFixture` retains extracts and generated SQL in the reported workspace.
- `-ExportDirectory <path>` exports the resulting PostgreSQL data as SQL for review.
- `-ExportFixtureDirectory <path>` captures only the default fixture schools and their complete school relationships, associated accepted entities and relevant evidence as `seed-selected-provider-fixture.sql`. Existing lossiness is preserved. Shared trusts and groups do not bring in unrelated school memberships. Use this with a full migration containing all fixture roots; the standalone `Export-SelectedProviderFixture` function also supports an explicit root selection. See the [static load runbook](rebuild-provider-from-checked-in-sql.md).

The command does not run fixture approval tests, update approval snapshots or
automatically replace checked-in seeds. The checked-in SQL rebuild remains the
separate reviewed-fixture workflow. Its approvals describe its own curated data.

The case JSON contains R01-R07 and a shared `urns` list per case. All seven mappings are enabled; R05-R07 are accepted local test assumptions.
To rebuild just the enabled case selections from the workspace root:

```powershell
$cases = Get-Content ".\education-provider-registry-docs\models\schema\provider\cases\reorganisation-migration-cases.json" -Raw | ConvertFrom-Json
$urns = (($cases.cases | Where-Object migration_enabled).urns | Sort-Object -Unique) -join ','
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\education-provider-registry-docs\models\schema\automation\rebuild-provider-from-local-bau.ps1" -Urn $urns -PostgresPort 5433 -PostgresDatabase provider
```

## Accepted R05-R07 assumptions and local migration result

27 November 2026: the user accepted the unresolved assumptions for local test migration. These assumptions do not establish the corresponding business events as independently verified facts.

| Case | Accepted local test assumption |
| --- | --- |
| R05 | Provision transfers from Rosedale College (137077) to Rosedale Primary (141561). |
| R06 | A separate provision transfer goes from Sedbergh School (112451) to Casterton (112445). |
| R07 | Sedbergh Junior (121739) succeeds into both survivors, with a provision transfer from Casterton (112445) to Sedbergh School (112451). Casterton has an age-range effect and Sedbergh School a capacity effect. |

R06 and R07 are assumed to be distinct events. Their opposite transfer directions are allocated separately; the same directed transfer is not counted in both events. Event dates remain unset. Source link dates validate lifecycle context but are not asserted as event dates. Assumption status, acceptance date, rationale and source observations are retained under `reorganisations` in `migration.migration_run.notes`.

The local migration into `127.0.0.1:5433/education_provider` completed successfully: **7 events, 18 participants, 9 succession pairs, 3 provision transfers and 2 effects**. All seven patterns are represented, with no core or relationship rejections. Isolated repeat-import tests also pass for all seven cases.

## Additional Rosedale conversion case R08

27 November 2026: added and migrated Succession / Academy conversion **102446 Rosedale College to 137077 Rosedale College**. BAU reciprocal links 11631/11632 use types 1/2; the predecessor closed on 31 July 2011 and the academy opened on 1 August 2011. The event date remains unset. This adds a second Succession example, keeping seven patterns across eight cases. The omission arose because linked-education-provider selection expands core rows, while event creation remains restricted to the case catalogue; R05 previously covered only the later primary spin-out.

The event was loaded additively into the existing transactional dataset and verified in the read projection through logical replication. No schema reset or app startup was needed. Expected catalogue totals are now eight events, twenty participants, ten succession pairs, three transfers and two effects. Repeat-import tests pass for all eight cases.

## Automatic local replication recovery

When targeting the configured transactional databases on port 5433 (`education_provider` or `governance`), the command pauses both read-projection subscriptions before schema changes and recreates all-table logical replication after the load. The combined command performs this once after all selected domains finish. Read-server availability and the recovery script are checked before a reset. `-SkipReplication` opts out; older local databases are unaffected. Failed loads do not publish a partially rebuilt dataset, and the command reports that recovery is still required.

This uses the local recovery runbook. It does not start the timeline app.
