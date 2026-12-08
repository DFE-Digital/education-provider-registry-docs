# Local schema and migration guide

This directory contains the PostgreSQL model, seed data and PowerShell tooling for local development. The databases are disposable modelling targets.

The scripts in `automation/` use `education-provider/transforms/` to extract BAU data and `education-provider/load/` to load reference data and fixtures into PostgreSQL. Dedicated development loaders live in `migration/`; the checked-in rebuild primarily restores SQL from `seed/`.

## Choose a dataset

To run the independent domain seeds through one command, use
[rebuild-from-local-bau.ps1](automation/rebuild-from-local-bau.md) with
`-Provider`, `-Governance`, or both. It targets `epr_education_provider` on 5433
and `epr_governance` on 5434 by default.

| Path | Behaviour |
| --- | --- |
| [Local BAU development seed](automation/rebuild-provider-from-local-bau.md) | Bulk loads education providers and lossy current relationships. Skips and logs rows that fail to load. |
| [Checked-in SQL fixture](automation/rebuild-provider-from-checked-in-sql.md) | Restores the reviewed fixture and checks its database constraints and approval snapshots. |

From the `education-provider-registry-docs` repository root:

```powershell
# Core provider data from your local BAU copy.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-local-bau.ps1" -SqlServer "localhost"

# Reviewed fixture without SQL Server.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1"
```

Both recreate the local `education_provider` and `migration` schemas. The connection guards permit local sources and targets only. PowerShell coordinates execution; SQL Server extracts source rows and PostgreSQL loads target rows using `psql`.

## Choose a PostgreSQL instance

Both rebuild scripts already accept `-PostgresHost`, `-PostgresPort`, `-PostgresDatabase` and `-PostgresUser`. No new target switch is needed. They default to `127.0.0.1:5432`, database `education_provider_local`, user `postgres`. The pgAdmin connection label does not select the target.

For the **Education provider Transaction** instance on port **5433**, first create `epr_education_provider` if it does not already exist. The rebuild creates schemas and loads data inside an existing database; it does not create the database itself. Run from the `education-provider-registry-docs` repository root:

```powershell
$psql = 'C:\Program Files\PostgreSQL\18\bin\psql.exe'
& $psql -h 127.0.0.1 -p 5433 -U postgres -d postgres -c 'CREATE DATABASE epr_education_provider;'
```

Then run the BAU rebuild with an explicit target:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-local-bau.ps1" -SqlServer "localhost" -PostgresHost "127.0.0.1" -PostgresPort 5433 -PostgresDatabase "epr_education_provider" -PostgresUser "postgres"
```

This recreates the `education_provider` and `migration` schemas in **`epr_education_provider` on port 5433**. Configure its PostgreSQL password before running the rebuild: the password-file entry for port 5432 does not match port 5433. Add a separate entry to `%APPDATA%\postgresql\pgpass.conf`, using the password chosen when initialising this source instance:

```text
127.0.0.1:5433:epr_education_provider:postgres:<your-provider-instance-password>
```

Verify the connection and loaded education provider count, then refresh **Databases** under **Education provider Transaction** in pgAdmin:

```powershell
& $psql -h 127.0.0.1 -p 5433 -U postgres -d epr_education_provider -c 'SELECT current_database(), inet_server_port(); SELECT count(*) FROM education_provider.provider;'
```

The rebuild is not hard coded to the existing PostgreSQL 18 Windows service. Its client helper finds `psql` and `pg_dump` on `PATH`, or falls back to the newest installed PostgreSQL directory containing both tools. These are client executables; the supplied host, port and database select the server instance. The explicit PostgreSQL 18 path above is for the manual create/check commands on this laptop.

The automation permits only local hosts and database names `education_provider_local`, `governance_local`, `epr_education_provider`, `epr_governance`, `education_provider` or `governance`. For both domains on one transactional instance, use the [combined runner's explicit single-instance parameters](automation/rebuild-from-local-bau.md). Its tables differ from the replication walkthrough's synthetic fixture; that walkthrough's publication and destination definitions need adapting before replicating the full model.

The Education Provider rebuild does not populate Governance. Use the separate [Governance rebuild](automation/rebuild-governance-from-local-bau.md) to populate `epr_governance` on **Governance Transaction**, port **5434**. It loads role types, appointments, optional terms and Chair assignments in one transaction.

## Local database passwords

The two database credentials are supplied locally and are not checked into this repository. Each developer needs credentials for their own local databases; the scripts do not create these logins or set their passwords.

| Database | Default connection | Local password configuration | Used by |
| --- | --- | --- | --- |
| BAU SQL Server source | `localhost`, database `gias_bau_test_local`, login `reader` | `EPR_BAU_SQL_PASSWORD` in the PowerShell environment. If absent, the BAU rebuild prompts for the reader password. There is no password file read by the SQL Server helper. | BAU rebuild only |
| PostgreSQL target | `127.0.0.1:5432`, database `education_provider_local`, login `postgres` | `%APPDATA%\postgresql\pgpass.conf`, outside the repository. `PGPASSWORD` or the rebuild's `-PostgresPassword` parameter can override the password-file lookup. `PGPASSFILE` can select a different password file. | Both rebuilds; the .NET API demo also uses the local PostgreSQL password file |

The PostgreSQL password file uses one line per connection, in this format:

```text
hostname:port:database:username:password
127.0.0.1:5432:education_provider_local:postgres:<your-local-postgres-password>
```

Replace the placeholder with the actual local password. The file contains plaintext credentials; keep it in your local profile and do not copy it into the repository. SQL Server's `EPR_BAU_SQL_PASSWORD` environment variable also contains a plaintext password. A variable set only in a PowerShell session must be supplied again in a new session unless your local environment setup restores it.

For Windows-authenticated SQL Server access, pass `-UseWindowsAuthentication` instead of supplying the reader password. The checked-in SQL rebuild does not need the BAU SQL Server password.

## BAU development data

The source defaults to `gias_bau_test_local`. Its reader password is taken from `EPR_BAU_SQL_PASSWORD` or prompted for; `-UseWindowsAuthentication` uses Windows authentication instead. PostgreSQL defaults to `education_provider_local`, using `pgpass.conf` or `PGPASSWORD`.

The seed includes source statuses Open (`1`), Closed (`2`) and Open, but proposed to close (`3`). It imports the education provider's own geography, contact, lifecycle, main site, capacity/pupil measures, admissions and provision data, followed by a lossy development load of current party, group, maintenance and SEN relationships. Governance is not imported.

Reference dictionaries and geography load first. Education provider data is extracted once and staged. Batches of 1,000 are attempted; failed batches roll back and split until individual failed education providers can be skipped. Failed rows leave no partial education providers or child records. Relationship rows are scoped to successfully loaded education providers; rejected relationship slices are logged in `migration.relationship_load_error` and skipped. Values and model constraints are not adjusted to resolve data-quality problems.

```sql
SELECT urn, sqlstate, error_message, error_detail, source_row
FROM migration.provider_load_error
ORDER BY urn;

SELECT status, notes
FROM migration.migration_run
WHERE run_type='development-provider-seed'
ORDER BY started_at DESC;
```

