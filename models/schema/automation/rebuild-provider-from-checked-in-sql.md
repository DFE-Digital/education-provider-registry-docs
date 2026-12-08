# Rebuild Education Provider from checked-in SQL

The static loader restores the accepted Education Provider migration output into `127.0.0.1:5433/education_provider`, then uses the same logical replication recovery as the BAU loader. The prototype reads `127.0.0.1:5432/read_projection` through its normal connection. No SQL Server connection, BAU credentials or seed-specific launch profile are needed.

## Run

From `education-provider-registry-docs`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1"
dotnet run --project .\prototypes\timeline-app
```

The transactional and read databases and the existing local replication setup must be available. Supply PostgreSQL administrator credentials through `pgpass.conf`. The prototype needs the .NET 10 SDK. Open <http://localhost:5090>; useful starting URNs are 135886 (NCEA Split), 112445 (Sedbergh Merge), 131441 (different closure/link dates) and 132951 (sixth-form associations).

## Contents and lossiness

The default file is [seed-selected-provider-fixture.sql](../seed/seed-selected-provider-fixture.sql). Its first line contains a JSON manifest with capture time, source database, exact URNs and table counts/content digests. It captures the accepted relational projection, not a new interpretation of the original source.

The current capture contains 54 schools: three sanity schools (100018, 109613, 137603), the 50 schools in [reorganisation-fixture-selection.json](../seed/reorganisation-fixture-selection.json), and Ridgewood's predecessor 106789, required to retain its complete conversion event. It includes 25 legal entities, four academy trust classifications, seven party roles, eight education provider responsibilities, one organisation group and its selected membership, plus associated identifiers and addresses. Shared entities are captured once. Membership does not expand the selection to all other schools in a trust or group. School-to-school events and associations do expand the selection when necessary to keep a complete event.

All available accepted school slices are included, including geography, contacts, sites, measures, provision and SEN. Associated trusts, foundations, sponsors, councils, groups and people are captured where they exist in the migrated projection. Missing or rejected source relationships are not manufactured. Existing development migration lossiness remains accepted, and the relevant rejection records, raw observations and audit lineage are retained. Audit run notes describe the original migration; the fixture manifest supplies the scoped counts.

The capture contains 22 reorganisations and three sixth-form associations, including the 17 documented BAU link examples. Sedbergh remains one Merge with age-range and capacity effects, with no assumed R06 transfer. NCEA remains a Split with a continuing origin. Source link dates and event dates remain distinct. The prototype's public link annotations are packaged in `prototypes/timeline-app/data/` and need no sibling `docs` checkout.

## Replay and validation

1. Read the manifest and check schema inputs and database endpoints before mutation.
2. Pause the configured local replication subscriptions.
3. Recreate the Education Provider and migration schemas.
4. Replay the snapshot in one transaction, preserving IDs, accepted facts and evidence. Foreign keys and model constraints remain enabled.
5. Verify every captured table's count and content digest before commit, reset lookup sequences, and check exact school scope and the existing core database validations.
6. Restore replication and verify the replicated domain tables.

Snapshot replay does not rerun discovery or maintenance derivation. It validates equivalence to the accepted source output instead of comparing that output with the older hand-built three-school approval snapshots. A failed replay prevents replication recovery. An explicit `-SnapshotFile <path>` selects another captured file. Explicit `-SeedFile` and `-SnapshotFile` cannot be combined.

For an isolated test database only, supply an alternative local target and `-SkipReplication`; the selected database is rebuilt. The normal prototype workflow uses the defaults above.

## Refresh the capture

Run the full migration with an optional export directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ExportFixtureDirectory ".\models\schema\seed"
```

Both Education Provider and Governance still run by default. After Education Provider completes, the exporter reads its accepted projection in a consistent read-only transaction and replaces the snapshot file only after a successful capture. It starts from the two selection manifests, follows complete school relationships and associated entity dependencies, and keeps complete controlled reference dictionaries. It never re-extracts relationships from BAU or relaxes model constraints. If a requested fixture school is missing from the accepted projection, capture fails and retains the previous file. Use a full migration containing the fixture roots, rather than a single-URN migration.

To capture an already migrated database without rerunning it:

```powershell
Import-Module .\models\schema\automation\EprLocalAutomation\EprLocalAutomation.psm1 -Force
Export-SelectedProviderFixture -Target (New-PostgresTarget) -OutputDirectory .\models\schema\seed
```

The standalone exporter accepts `-Urn` for a different root selection. Review and check in the generated SQL so another developer can replay it without BAU access. The export covers the Education Provider domain and its associated entities; Governance appointments remain a separate domain.

## Earlier fixtures and regression inputs

The original SQL fixtures, raw example CSVs, regression catalogue and approval snapshots remain available. Explicit `-SeedFile seed-provider-fixture.sql` restores the earlier three-school fixture and its approvals. When invoking the script within PowerShell, explicit `-SeedFile @('seed-provider-fixture.sql','seed-reorganisation-fixture.sql')` runs the earlier 53-school fixture, source-driven discovery and example assertions. That older timeline slice is intentionally less complete than the accepted projection snapshot. If the snapshot file is absent, the script falls back to this older default workflow.

The raw 50-participant, 74-link fixture retains seven known unresolved observations, declared in its selection manifest. They are not invented transfers or events. Codes `CC` and `0` have no qualifying documented examples and are not fabricated. These regression inputs are retained independently of the newly captured projection.
