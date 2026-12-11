# Run local BAU migrations by domain

From the `education-provider-registry-docs` repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1"
```

Both domains run by default, Education Provider followed by Governance. Optional
`-Provider` or `-Governance` switches restrict the run to one domain.
Explicitly disabling both domains is rejected before any database work.

For a replacement transactional instance on port 5434, use:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ProviderPort 5434 -GovernancePort 5434
```

Replication remains enabled: the command passes the selected publisher port to
recovery and refreshes `5432/read_projection` after both domains finish. Both
transactional domains must use the same port when replication is enabled.

The defaults use the configured transactional instance on port 5433, containing
databases `education_provider` and `governance`. No port or database overrides are
needed for the commands above. The source defaults to `localhost/gias_bau_test_local`.

Both password-file entries use the same transactional instance administrator
password, with database names `education_provider` and `governance` and port 5433.
Database-name overrides also accept the previous `epr_*` and `*_local` names.

The independent branches are:

```powershell
if ($Provider) { # Call rebuild-provider-from-local-bau.ps1 }
if ($Governance)    { # Call rebuild-governance-from-local-bau.ps1 }
```

The wrapper chooses domains and shares connection options; each domain script
retains its SQL, load rules, checks and transaction handling. Both domain scripts
remain independently runnable. There is no shared transaction across databases.
A failure stops the wrapper; a completed Education Provider load is retained if the
later Governance load fails. Logged Education Provider data rejections do not stop it.

Explicit overrides remain available for alternative local targets, including
the earlier `epr_*` and `*_local` database names.

| Domain | Default target | Override parameters |
| --- | --- | --- |
| Education provider | `127.0.0.1:5433/education_provider` | `-ProviderPort`, `-ProviderDatabase`, `-ProviderPassword` |
| Governance | `127.0.0.1:5433/governance` | `-GovernancePort`, `-GovernanceDatabase`, `-GovernancePassword` |

Both databases must already exist. Configure their separate entries in
`%APPDATA%\postgresql\pgpass.conf` using the transactional administrator password:

```text
127.0.0.1:5433:provider:postgres:<transactional-password>
127.0.0.1:5433:governance:postgres:<transactional-password>
```

Shared parameters include `-PostgresHost`, `-PostgresUser`, `-SqlServer`,
`-SourceDatabase`, `-SqlUser` and `-UseWindowsAuthentication`. The BAU password is
resolved once from `-SqlPassword` (SecureString), `EPR_BAU_SQL_PASSWORD` or a prompt,
then passed to both scripts without storing it in files. `-Urn 136102` applies
the same single-education-provider selection to both chosen branches. `-KeepFixture`
retains working files for troubleshooting.

See the [Education provider runbook](rebuild-provider-from-local-bau.md) and
[Governance runbook](rebuild-governance-from-local-bau.md) for the independent
load semantics. These are disposable development rebuilds. A successful
Governance rebuild generates fresh UUIDs.

## Automatic local replication recovery

When targeting the transactional databases (`education_provider` or `governance`), the command pauses both read-projection subscriptions before schema changes and recreates all-table logical replication after the load, using the selected publisher port. The combined command performs this once after all selected domains finish. Read-server availability and the recovery script are checked before a reset. `-SkipReplication` opts out; older local database names are unaffected. Failed loads do not publish a partially rebuilt dataset, and the command reports that recovery is still required.

This uses the local recovery runbook. It does not start the timeline app.

## Refresh the offline Education Provider snapshot

Add `-ExportFixtureDirectory ".\models\schema\seed"` to the combined command to capture the selected fixture schools and their associated accepted Education Provider data after that domain completes. Both domains still run by default. The export preserves existing lossiness, shared identities, selected memberships and relevant evidence without importing all other schools in a trust or group. Review and check in the generated SQL; the normal static loader then replays it without BAU access. Omitting the option leaves the capture unchanged. See the [static load runbook](rebuild-provider-from-checked-in-sql.md) for capture scope, validation and standalone export.
