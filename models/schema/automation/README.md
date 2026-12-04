# Local automation

The entry points serve different purposes:

| Command | Purpose |
| --- | --- |
| [rebuild-from-local-bau.ps1](rebuild-from-local-bau.ps1) | Rebuild both Establishment and Governance by default. See the [combined runbook](rebuild-from-local-bau.md). |
| [rebuild-governance-from-local-bau.ps1](rebuild-governance-from-local-bau.ps1) | Rebuild Governance roles, appointments, optional terms and Chair assignments from local BAU. See the [Governance runbook](rebuild-governance-from-local-bau.md). |
| [rebuild-establishment-from-local-bau.ps1](rebuild-establishment-from-local-bau.ps1) | Seed establishments and lossy current relationships for development; skip and log rows that do not fit the model. |
| [rebuild-establishment-from-checked-in-sql.ps1](rebuild-establishment-from-checked-in-sql.ps1) | Restore the captured Establishment projection and verify its contents against the source snapshot. |

All use the `EprLocalAutomation` PowerShell module and local-only connection guards.

## Full BAU migration for Establishment and Governance

From `education-provider-registry-docs`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1"
```

This rebuilds both transactional domains from `localhost/gias_bau_test_local` and restores logical replication to `5432/read_projection`. It replaces the existing domain data. The BAU reader password comes from `EPR_BAU_SQL_PASSWORD` or a prompt; PostgreSQL administrator credentials come from `pgpass.conf`.

The defaults match the configured transactional instance: `127.0.0.1:5433/establishment` and `127.0.0.1:5433/governance`. Database and port arguments are needed only to select a different target. Static and BAU loaders use these same transactional targets and replication workflow.

The Establishment source selection includes status codes `1`, `2` and `3`. Reference and geographic data load first. Core establishments are extracted once and loaded in batches. A failed batch rolls back and splits until individual failed establishments can be skipped and logged. Current party, group, maintenance and SEN relationships then load only for successful establishments; invalid relationship rows are logged and skipped. The full command runs Governance after Establishment, then recovers replication once. Model constraints remain intact.

The development loader caches reference maps for the connection and reuses resolved geography and parent IDs within each batch. For a rollback-only check against a retained development-source CSV, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\tests\test-development-loader-performance.ps1" -SourceCsv "<development-establishments.csv>" -Port 5433 -Database establishment
```

The test copies reference data into unique transaction-local schemas, loads a sample using the real loader, and checks deliberate reference, geography, cast and lifecycle failures. It also checks excluded references and zero geography codes. All test writes roll back. To compare with an earlier implementation, add `-BaselineDirectory` pointing to a folder containing its preparation, batch and runner SQL as `loader-baseline-prepare.sql`, `loader-baseline-batch.sql` and `loader-baseline-runner.sql`. It compares field-level results and rejection messages, ignoring generated row IDs and test-schema names. Timings cover the sample workflow, not full migration or replication recovery.

```sql
SELECT urn, sqlstate, error_message
FROM migration.establishment_load_error
ORDER BY urn;
```

See the [development seed runbook](rebuild-establishment-from-local-bau.md) for selection options, error details, run totals and exports.

## Checked-in fixture

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-establishment-from-checked-in-sql.ps1"
dotnet run --project .\prototypes\timeline-app
```

This restores the checked-in accepted migration output into `5433/establishment`, including associated trusts, foundations, sponsors, groups, legal entities, identifiers, addresses, memberships, responsibilities and migration evidence where the BAU loader accepted them. The current snapshot contains 54 establishments: the original three sanity schools, the 50 timeline schools and Ridgewood's predecessor 106789, needed to preserve its complete conversion event. Existing lossy rules still apply; rejected source relationships remain evidence rather than invented business records. The prototype always reads `5432/read_projection` through its normal connection after the usual replication recovery. No BAU connection or seed-specific prototype settings are required. See the [checked-in SQL runbook](rebuild-establishment-from-checked-in-sql.md).

To refresh the checked-in snapshot during a full migration, use the same combined command with the optional export directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ExportFixtureDirectory ".\models\schema\seed"
```

The export reads the completed Establishment projection in one consistent, read-only transaction. It selects the fixture schools and completes their school-to-school events, captures shared entities once, and includes only the selected schools' memberships and responsibilities. It does not expand a trust or group to all its other schools. Controlled reference dictionaries remain complete. The generated `seed-selected-establishment-fixture.sql` contains provenance, exact scope, row counts and content digests; replay validates every captured table before committing. This option requires a migration containing all fixture roots; it is not intended for a single-URN migration. Omitting it leaves the checked-in snapshot unchanged.

## Implementation

- `Public/DevelopmentSeed.ps1` prepares the development extract and composes the explicit workspace and batch SQL files in `migration/`.
- `migration/load-development-establishment-seed.sql` splits failed batches and records isolated errors in `migration.establishment_load_error`.
- `migration/prepare-development-establishments.sql` creates reusable staging workspaces; `migration/apply-development-establishment-batch.sql` contains the explicit core inserts and casts. Batch retries reuse those workspaces.
- `Public/DevelopmentRun.ps1` creates and completes the shared run on behalf of the BAU entry point; phase loaders do not reopen or complete it.
- Relationship CSVs are copied directly into PostgreSQL and filtered to loaded establishment owners there, before validation or rejection logging. PowerShell does not materialise and rewrite those extracts.
- `Public/ReferenceData.ps1` and `Public/BauImport.ps1` supply dictionaries and geography. The BAU development path loads party relationships through its dedicated loader. Snapshot replay restores the accepted council and relationship rows directly.
- `Invoke-FixtureLoad` renders fixture SQL, escapes literal values and paths, supplies migration-run context and executes the generated file. SEN, group, party and maintenance fixture loads use this helper.
- `migration/load-development-maintenance-observations.sql` imports development observations without maintenance derivation or replay locking. Checked-in fixtures use `establishment/load/load-maintenance-responsibility-fixture.sql`.
- `Private/BauExtract.ps1` streams CSV in PowerShell. `Private/Postgres.ps1` launches `psql` and `pg_dump`.
- `seed/known-bad-establishments.json` retains URNs rejected by development seeding, scoped to their BAU database, so subsequent runs skip them before extraction. Delete an entry to retry it.
- `Public/SelectedFixture.ps1` and `migration/export-selected-establishment-fixture.sql` capture and replay the accepted projection. `Public/CheckedInFixture.ps1` retains the older fixture and approval workflow for explicit `-SeedFile` runs.

To run database-free tooling checks:

```powershell
Import-Module .\models\schema\automation\EprLocalAutomation\EprLocalAutomation.psm1
Invoke-EstablishmentToolingTests
```
