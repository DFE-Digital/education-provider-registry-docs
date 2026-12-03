# Run local BAU migrations by domain

From the `education-provider-registry-docs` repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1"
```

Both domains run by default, Establishment followed by Governance. Optional
`-Establishment` or `-Governance` switches restrict the run to one domain.
Explicitly disabling both domains is rejected before any database work.

The defaults use the configured transactional instance on port 5433, containing
databases `establishment` and `governance`. No port or database overrides are
needed for the commands above. The source defaults to `localhost/gias_bau_test_local`.

Both password-file entries use the same transactional instance administrator
password, with database names `establishment` and `governance` and port 5433.
Database-name overrides also accept the previous `epr_*` and `*_local` names.

The independent branches are:

```powershell
if ($Establishment) { # Call rebuild-establishment-from-local-bau.ps1 }
if ($Governance)    { # Call rebuild-governance-from-local-bau.ps1 }
```

The wrapper chooses domains and shares connection options; each domain script
retains its SQL, load rules, checks and transaction handling. Both domain scripts
remain independently runnable. There is no shared transaction across databases.
A failure stops the wrapper; a completed Establishment load is retained if the
later Governance load fails. Logged Establishment data rejections do not stop it.

Explicit overrides remain available for alternative local targets, including
the earlier `epr_*` and `*_local` database names.

| Domain | Default target | Override parameters |
| --- | --- | --- |
| Establishment | `127.0.0.1:5433/establishment` | `-EstablishmentPort`, `-EstablishmentDatabase`, `-EstablishmentPassword` |
| Governance | `127.0.0.1:5433/governance` | `-GovernancePort`, `-GovernanceDatabase`, `-GovernancePassword` |

Both databases must already exist. Configure their separate entries in
`%APPDATA%\postgresql\pgpass.conf` using the transactional administrator password:

```text
127.0.0.1:5433:establishment:postgres:<transactional-password>
127.0.0.1:5433:governance:postgres:<transactional-password>
```

Shared parameters include `-PostgresHost`, `-PostgresUser`, `-SqlServer`,
`-SourceDatabase`, `-SqlUser` and `-UseWindowsAuthentication`. The BAU password is
resolved once from `-SqlPassword` (SecureString), `EPR_BAU_SQL_PASSWORD` or a prompt,
then passed to both scripts without storing it in files. `-Urn 136102` applies
the same single-establishment selection to both chosen branches. `-KeepFixture`
retains working files for troubleshooting.

See the [Establishment runbook](rebuild-establishment-from-local-bau.md) and
[Governance runbook](rebuild-governance-from-local-bau.md) for the independent
load semantics. These are disposable development rebuilds. A successful
Governance rebuild generates fresh UUIDs.

## Automatic local replication recovery

When targeting the configured transactional databases on port 5433 (`establishment` or `governance`), the command pauses both read-projection subscriptions before schema changes and recreates all-table logical replication after the load. The combined command performs this once after all selected domains finish. Read-server availability and the recovery script are checked before a reset. `-SkipReplication` opts out; older local databases are unaffected. Failed loads do not publish a partially rebuilt dataset, and the command reports that recovery is still required.

This uses the local recovery runbook. It does not start the timeline app.
