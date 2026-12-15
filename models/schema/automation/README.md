# Local automation

The entry points serve different purposes:

| Command | Purpose |
| --- | --- |
| [rebuild-from-local-bau.ps1](rebuild-from-local-bau.ps1) | Rebuild both Education Provider and Governance by default. See the [combined runbook](rebuild-from-local-bau.md). |
| [rebuild-governance-from-local-bau.ps1](rebuild-governance-from-local-bau.ps1) | Rebuild Governance roles, appointments, optional terms and Chair assignments from local BAU. See the [Governance runbook](rebuild-governance-from-local-bau.md). |
| [rebuild-provider-from-local-bau.ps1](rebuild-provider-from-local-bau.ps1) | Seed education providers and lossy current relationships for development; skip and log rows that do not fit the model. |
| [rebuild-provider-from-checked-in-sql.ps1](rebuild-provider-from-checked-in-sql.ps1) | Restore the captured Education Provider projection and verify its contents against the source snapshot. |

All use the `EprLocalAutomation` PowerShell module and local-only connection guards.

The current pgAdmin connection names and database targets are:

| pgAdmin name | Endpoint | Databases |
| --- | --- | --- |
| EPR Transactional | `127.0.0.1:5434` | `education_provider`, `governance` |
| EPR Read Replica | `localhost:5432` | `read_projection` |

## Full BAU migration for Education Provider and Governance

From `education-provider-registry-docs`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ProviderPort 5434 -GovernancePort 5434
```

This rebuilds both transactional domains from `localhost/gias_bau_test_local` and restores logical replication to `5432/read_projection`. It replaces the existing domain data. The BAU reader password comes from `EPR_BAU_SQL_PASSWORD` or a prompt; PostgreSQL administrator credentials come from `pgpass.conf`.

The script defaults remain `127.0.0.1:5433/education_provider` and `127.0.0.1:5433/governance`. The command above explicitly selects the current EPR Transactional instance on port 5434. Static and BAU loaders use the same transactional database names and replication workflow.

Replication remains enabled and uses the selected publisher port to refresh `5432/read_projection` on EPR Read Replica; do not add `-SkipReplication` when the read app needs the migrated data. See the [local setup guide](../local-schema-and-migration-guide.md) for connection details.

After the provider rename, the PostgreSQL database and password-file entry must also use `education_provider`; changing repository files does not rename an existing `establishment` database. On an older local setup, create the new database once through an existing authenticated connection:

```powershell
& "$env:ProgramFiles\PostgreSQL\18\bin\psql.exe" -X -w -h 127.0.0.1 -p 5434 -U postgres -d governance -v ON_ERROR_STOP=1 -c "CREATE DATABASE education_provider;"
```

Add `*:5434:education_provider:postgres:<transactional-password>` to `%APPDATA%\postgresql\pgpass.conf`, then run the combined rebuild above. Keep the Governance entry too. The old database is preserved. Both domains need rebuilding because Governance now uses `provider_urn`. Replication recovery retires the old `establishment_subscription` after source checks pass and creates the renamed provider subscription; it does not remove the old source database or read schema.

The Education Provider source selection includes status codes `1`, `2` and `3`. Reference and geographic data load first. Core education providers are extracted once and loaded in batches. A failed batch rolls back and splits until individual failed education providers can be skipped and logged. Current party, group, maintenance and SEN relationships then load only for successful education providers; invalid relationship rows are logged and skipped. The full command runs Governance after Education Provider, then recovers replication once. Model constraints remain intact.

The site import fills `site.easting` and `site.northing` for main sites and imports additional BAU locations with their own postal details, UPRN and coordinates. `migration.site_source_mapping` retains the additional source row ID, owner URN through `provider_id`, and `record_number` so replay updates the same site without merging by address or coordinates. The prototype's Location tab displays main-site coordinates after replication.

Unrepresentable additional-site UPRNs, including anonymised text in the local BAU copy, remain in `migration.site_source_mapping.source_uprn`; the numeric site UPRN stays null and a notice reports the count. Coordinates and the additional site are retained.

The development loader caches reference maps for the connection and reuses resolved geography and parent IDs within each batch. For a rollback-only check against a retained development-source CSV, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\tests\test-development-loader-performance.ps1" -SourceCsv "<development-providers.csv>" -Port 5434 -Database education_provider
```

The test copies reference data into unique transaction-local schemas, loads a sample using the real loader, and checks deliberate reference, geography, cast and lifecycle failures. It also checks excluded references and zero geography codes. All test writes roll back. To compare with an earlier implementation, add `-BaselineDirectory` pointing to a folder containing its preparation, batch and runner SQL as `loader-baseline-prepare.sql`, `loader-baseline-batch.sql` and `loader-baseline-runner.sql`. It compares field-level results and rejection messages, ignoring generated row IDs and test-schema names. Timings cover the sample workflow, not full migration or replication recovery.

```sql
SELECT urn, sqlstate, error_message
FROM migration.provider_load_error
ORDER BY urn;
```

See the [development seed runbook](rebuild-provider-from-local-bau.md) for selection options, error details, run totals and exports.

## Checked-in fixture

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1" -PostgresPort 5434
dotnet run --project .\prototypes\timeline-app
```

This restores the checked-in accepted migration output into `5434/education_provider`, including associated trusts, foundations, sponsors, groups, legal entities, identifiers, addresses, memberships, responsibilities and migration evidence where the BAU loader accepted them. The current snapshot contains 54 education providers: the original three sanity schools, the 50 timeline schools and Ridgewood's predecessor 106789, needed to preserve its complete conversion event. Existing lossy rules still apply; rejected source relationships remain evidence rather than invented business records. The prototype always reads `5432/read_projection` through its normal connection after the usual replication recovery. No BAU connection or seed-specific prototype settings are required. See the [checked-in SQL runbook](rebuild-provider-from-checked-in-sql.md).

To refresh the checked-in snapshot during a full migration, use the same combined command with the optional export directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ProviderPort 5434 -GovernancePort 5434 -ExportFixtureDirectory ".\models\schema\seed"
```

The export reads the completed Education Provider projection in one consistent, read-only transaction. It selects the fixture schools and completes their school-to-school events, captures shared entities once, and includes only the selected schools' memberships and responsibilities. It does not expand a trust or group to all its other schools. Controlled reference dictionaries remain complete. The generated `seed-selected-provider-fixture.sql` contains provenance, exact scope, row counts and content digests; replay validates every captured table before committing. This option requires a migration containing all fixture roots; it is not intended for a single-URN migration. Omitting it leaves the checked-in snapshot unchanged.

## Implementation

- `Public/DevelopmentSeed.ps1` prepares the development extract and composes the explicit workspace and batch SQL files in `migration/`.
- `migration/load-development-provider-seed.sql` splits failed batches and records isolated errors in `migration.provider_load_error`.
- `migration/prepare-development-providers.sql` creates reusable staging workspaces; `migration/apply-development-provider-batch.sql` contains the explicit core inserts and casts. Batch retries reuse those workspaces.
- `Public/DevelopmentRun.ps1` creates and completes the shared run on behalf of the BAU entry point; phase loaders do not reopen or complete it.
- Relationship CSVs are copied directly into PostgreSQL and filtered to loaded education provider owners there, before validation or rejection logging. PowerShell does not materialise and rewrite those extracts.
- `Public/ReferenceData.ps1` and `Public/BauImport.ps1` supply dictionaries and geography. The BAU development path loads party relationships through its dedicated loader. Snapshot replay restores the accepted council and relationship rows directly.
- `Invoke-FixtureLoad` renders fixture SQL, escapes literal values and paths, supplies migration-run context and executes the generated file. SEN, group, party and maintenance fixture loads use this helper.
- `migration/load-development-maintenance-observations.sql` imports development observations without maintenance derivation or replay locking. Checked-in fixtures use `education-provider/load/load-maintenance-responsibility-fixture.sql`.
- `Private/BauExtract.ps1` streams CSV in PowerShell. `Private/Postgres.ps1` launches `psql` and `pg_dump`.
- `seed/known-bad-providers.json` retains URNs rejected by development seeding, scoped to their BAU database, so subsequent runs skip them before extraction. Delete an entry to retry it.
- `Public/SelectedFixture.ps1` and `migration/export-selected-provider-fixture.sql` capture and replay the accepted projection. `Public/CheckedInFixture.ps1` retains the older fixture and approval workflow for explicit `-SeedFile` runs.

To run database-free tooling checks:

```powershell
Import-Module .\models\schema\automation\EprLocalAutomation\EprLocalAutomation.psm1
Invoke-ProviderToolingTests
```
