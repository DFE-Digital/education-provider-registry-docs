# Rebuild Establishment From Checked-in SQL

## Purpose

This loads the checked-in fixtures into the transactional Establishment database
at `127.0.0.1:5433/establishment`. It uses the same replication pause/recovery
workflow as the BAU loader. The prototype always reads the shared
`127.0.0.1:5432/read_projection` database, regardless of how the transactional
data was seeded. No SQL Server connection or BAU credentials are required.

## Prerequisites

- The configured transactional databases on port 5433 and read projection on port 5432.
- The existing local logical-replication setup and recovery script used by the BAU loader.
- PostgreSQL administrator credentials for those databases through pgpass.conf.
- The checked-in files under models/schema/seed/.
- The .NET 10 SDK to run the prototype.

## How to run

From education-provider-registry-docs:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-establishment-from-checked-in-sql.ps1"

The default loads **53 establishments**: the original three full sanity
establishments (100018, 109613 and 137603), plus 50 establishments covering the
17 documented BAU link examples and their complete connected neighbourhoods.
The selection and exact example URNs, labels, dates and local link IDs are in
[reorganisation-fixture-selection.json](../seed/reorganisation-fixture-selection.json).
Codes `CC` and `0` have no qualifying examples and are not fabricated.

To keep only the original three-school fixture, supply
`-SeedFile seed-establishment-fixture.sql`.

## Run the prototype

From the same repository root, after the rebuild:

```powershell
dotnet run --project .\prototypes\timeline-app
```

Open <http://localhost:5090>, enter a URN and select **Show**. The prototype reads
`127.0.0.1:5432/read_projection` through its normal read-only connection. No
seed-specific profile or connection override is needed. The rebuild restores
replication and verifies the replicated domain tables before reporting success.

Useful starting URNs are 135886 (NCEA Split), 112445 (Sedbergh Merge), 131441
(Poplar Grove expansion and its different closure/link dates) and 132951
(sixth-form associations). All endpoints in the example manifest can be searched.

## Execution flow

1. Validate fixture inputs and the transactional/read endpoints before mutation.
2. Pause the configured logical-replication subscriptions.
3. Rebuild the transactional establishment schema and load the shared reference seed.
4. Load the full sanity fixture and timeline-focused establishment/lifecycle slice.
5. Replay maintenance observations in separate batches for their original capture dates.
6. Run the shared source-driven discovery SQL against the checked-in 50-participant,
   74-link CSV fixture. No live source is queried.
7. Validate all 17 documented link observations and key timeline scenarios, then run
   the original three approval snapshots and the exact 53-establishment scope check.
8. Run the existing replication recovery and verification procedure. Migration
   failure leaves recovery to the operator, as with the BAU loader, rather than
   publishing an unvalidated source schema.

For isolated tests only, an explicit alternative target and `-SkipReplication`
can be supplied, for example `-PostgresPort 5432 -PostgresDatabase establishment_local -SkipReplication`.
This opt-out is not the normal prototype workflow.

The command then runs all establishment tests (`Invoke-EstablishmentTests`):
core validation, the three full-fixture approval snapshots, and scope. It fails if a required physical Establishment table is empty, if the checked-in
reference seed is incomplete, or if an Establishment child slice has not been
captured. Each step is a function in the `EprLocalAutomation` module and can be
run on its own; see the [automation README](README.md).

The additional 50 establishments contain the public identity, type, phase and
lifecycle fields needed by the timeline. They do not claim complete contact,
site, proprietor or other model slices; the original three full fixtures retain
those coverage checks. No private contact or proprietor records were added.

The new fixtures were captured from the local BAU-derived data on 3 December
2026. The 17 selected link observations match the documented examples checked
against the 30 November public links CSV. Both raw inputs and discovery evidence
are retained, including unresolved observations; source labels are not invented
event classifications. The public links CSV used to annotate prototype arrows
is packaged inside `prototypes/timeline-app/data/`, so a standalone clone needs
no sibling `docs` checkout.

The current snapshot produces 21 reorganisations and three sixth-form associations.
Seven consequence-only or Other observations remain unresolved, with their exact
IDs declared in the fixture manifest. They are preserved rather than turned into
unsupported transfers or events. The audit run reports `completed_with_errors`
for these source observations; the rebuild command succeeds only when the declared
fixture expectations, source examples, approvals and scope all pass. An unexpected
unresolved observation fails the fixture validation.

The fixture includes 13 current SEN lookup values and the selected establishments' SEN associations, with no target archive column. SEN loader regression checks run as part of core validation. The shared maintenance observation file is scoped to the establishments actually restored, with exactly one observation required per selected URN; a larger stored observation set does not expand the fixture selection.
