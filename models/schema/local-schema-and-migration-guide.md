# Local schema and migration guide

## Connections

| Connection | Host | Port | Database | User |
| --- | --- | --- | --- | --- |
| BAU SQL Server | `localhost` | Instance default | `gias_bau_test_local` | `reader` |
| EPR Transactional | `127.0.0.1` | `5434` | `education_provider` | `postgres` |
| EPR Transactional | `127.0.0.1` | `5434` | `governance` | `postgres` |
| EPR Read Replica | `127.0.0.1` | `5432` | `read_projection` | `postgres` |

PostgreSQL passwords: `%APPDATA%\postgresql\pgpass.conf`:

```text
127.0.0.1:5434:postgres:postgres:<transactional-password>
127.0.0.1:5434:education_provider:postgres:<transactional-password>
127.0.0.1:5434:governance:postgres:<transactional-password>
127.0.0.1:5432:read_projection:postgres:<read-instance-password>
```

BAU password: `EPR_BAU_SQL_PASSWORD`, or enter it when prompted.

## PowerShell commands

Run from `education-provider-registry-docs`.

### Start EPR Transactional if stopped

```powershell
& 'C:\Program Files\PostgreSQL\18\bin\pg_ctl.exe' -D "$env:LOCALAPPDATA\EprDev\PostgreSQL18\data" -l "$env:LOCALAPPDATA\EprDev\PostgreSQL18\postgresql.log" -w start
```

### Full migration: both domains and replication

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ProviderPort 5434 -GovernancePort 5434
```

### Single domain and replication (other domain already populated)

```powershell
# Education Provider
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-local-bau.ps1" -PostgresPort 5434

# Governance
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-governance-from-local-bau.ps1" -PostgresPort 5434
```

### Checked-in Education Provider fixture and replication (Governance already populated)

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1" -PostgresPort 5434
```
