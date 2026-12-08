# Education provider registry prototype

A .NET 10 prototype with a home page, an education provider reorganisation search and a group search.

It reads the local Read Projection database, replicated from the transactional server, using a read-only connection.

## Run it

You need the .NET 10 SDK and the local `read_projection` database on port 5432, with the education provider schema and reorganisation tables replicated.

```powershell
cd education-provider-registry-docs/prototypes/timeline-app
dotnet run
```

Then open <http://localhost:5090>. The home page links to both searches. The API demo uses port 5080, so you can run both at once.

- Reorganisation search: <http://localhost:5090/reorganisations.html>
- Group search: <http://localhost:5090/groups.html>

For the checked-in static migration, run these commands from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1
dotnet run --project .\prototypes\timeline-app
```

This restores the accepted migration snapshot of 54 education providers and their associated legal entities, trusts, groups, memberships, identifiers, addresses and responsibilities into the transactional `5433/education_provider` database, then restores logical replication to `5432/read_projection`. Existing migration lossiness is preserved. The prototype uses its normal read-only projection connection for both static and BAU loads. No seed-specific launch profile is needed. Try URNs 135886, 112445, 131441 or 132951. See the [static load runbook](../../models/schema/automation/rebuild-provider-from-checked-in-sql.md) to refresh the capture.

To prefill a URN, use `http://localhost:5090/reorganisations.html?urn=135771`, then select **Show**. Existing `/?urn=...` links redirect to the reorganisation page.

To prefill a group UID, use `http://localhost:5090/groups.html?uid=16336`.

## Connecting to a different database

The connection string is `ConnectionStrings:Registry` in [appsettings.json](appsettings.json). The default is `127.0.0.1:5432/read_projection`. An existing environment variable overrides this default. To explicitly select the read server before `dotnet run`:

```powershell
$env:ConnectionStrings__Registry = 'Host=127.0.0.1;Port=5432;Database=read_projection;Username=postgres;Options=-c default_transaction_read_only=on'
```

The password comes from your `pgpass.conf`, as it does for the API demo.

## What it shows

- **Reorganisations** come from `provider_reorganisation` and its participants, effects, successions and provision transfers.
- **Pairs without a reorganisation** appear as their own entries, with the badge "Pair without a reorganisation".
- **Dates:** where a reorganisation has no effective date, the page uses the earliest opening date of an education provider it opened. Failing that, it uses the latest closing date of one it closed. Entries with neither come last, under "Undated".
- **Date labels:** the timeline identifies a School opening date, School closure date or reviewed Event effective date. Original source labels and their separate link dates appear beneath the relationship arrow. For example, Poplar Grove School has a timeline closure date of 1 October 2014 and an Expansion link dated 21 October 2014; neither date overwrites the other.
- **Titles** are generated from the pattern, cause and participants, because the database stores no title. For example, "Joseph Priestley College amalgamated into Leeds City College".
- **Connected search** stops after 20 steps or 300 entries, and the summary says so.
- **Recorded relationships** between continuing merger participants appear as labelled connections in separate relationship cards alongside the selected education provider's succession relationships. The original labels and link dates come from the packaged public links extract dated 30 November 2026, not a live website request. A recorded relationship has a dotted arrow and does not assert a provision transfer. Sharing event participants does not itself prove source-link event membership.
- **Group search** looks up GIAS group UIDs and displays group identifiers, type, address and organisation identifiers, followed by its current education provider members. Member rows expand to show education provider details; only one row can be open at a time. Group UIDs link to their GIAS group page. Governance is not included.

Every education provider can be looked up. 

If reorganisation tables are missing, check the connection override and the [local replication setup](../../../docs/transformation/low-level/ETL/replication-pipeline/native-local/README.md). Restart the app after changing its connection string; do not run the transactional schema rebuild against the Read Projection.

## Files

| File | Purpose |
| --- | --- |
| [Program.cs](Program.cs) | Serves the pages, `GET /api/timeline?urn=…&connected=true` and `GET /api/group?uid=…` |
| [TimelineStore.cs](TimelineStore.cs) | Reads the database in one read-only transaction and follows connected education providers |
| [GroupStore.cs](GroupStore.cs) | Reads group details and current member education providers in one read-only transaction |
| [Titles.cs](Titles.cs) | Plain-English titles for each pattern |
| [wwwroot/](wwwroot/) | Home page and search pages: `index.html`, `reorganisations.html`, `groups.html` and their scripts/styles |

## Succession language

The general source-classified Split relaxation permits a Continued origin and at least two Opened receivers where reciprocal BAU Split evidence and matching opening/link dates support the event. It needs no URN-specific override or individual approval. NCEA in 2018 is one example: Duke's continues and Bishop's Primary and Castle School open. The app displays the stored Split pattern, outcomes and source link dates; classification and replacement evidence stay in the migration audit.

Pattern 1 is displayed as **Succession**, matching its database name. Looking up a predecessor shows a **Successor:** title; looking up the successor shows **Predecessor:**. Connected events use a neutral succession sentence. Cards retain the Closed/Opened outcomes and add predecessor/successor roles from the directed pairs. Academy conversion remains a separate cause badge. Automatically generated BAU discovery diagnostics are not shown on the card.

The checks in `../timeline-app-checks` exercise the production formatter without starting the web app.

Amalgamation can have an Opened or Continued successor. Continued successors are described as receiving an amalgamation, never as newly formed. Explicit BAU codes `2K`, `6.1` and `6.2` take precedence over inferred structural patterns; the app displays the stored classification.

## Education provider associations

The prototype also shows direct sixth-form partnerships (BAU codes 4/5) and children's centre associations (CC) on the same date-ordered timeline as reorganisations. Reciprocal observations become one arrangement. Centre/school roles are shown without succession arrows or Closed/Opened outcomes. Source link dates are recording dates; they do not establish current activity or a start/end period. Conflicting dates remain unknown with migration DQ warnings. Associations have a neutral marker and an Association badge; their dates are labelled Link recorded. Undated entries appear last. Year totals distinguish associations from reorganisations.

For example, URN 132951 Sleaford Joint Sixth Form has three school associations, not six reorganisation events. Selecting either endpoint shows its direct associations. The connected-reorganisations checkbox does not traverse association networks.

The updated schema adds provider_association_type and provider_association. Run the full migration and its replication recovery before rebuilding/restarting the prototype yourself. No app server is started by the regression checks.

## Direct and connected views

With Include connected reorganisations unchecked, the timeline selects only events involving the entered URN. The API retains all participants, pairs and effects of each selected event. With it checked, additional connected reorganisations are included. Event membership, classification and date do not change between views. Associations remain direct links for the selected URN.

Where a merger has a recorded relationship between continuing participants, the selected education provider's relationships are displayed as separate cards grouped under one event. The source education provider is always on the left and the destination on the right, so all arrows point left to right (top to bottom on narrow screens). For 112445 Casterton, the first card shows Junior School to Casterton (succession); the second shows Casterton to Sedbergh School (capacity-expansion source relationship). The selected education provider remains highlighted on either side. Participant effects remain attached to their own education providers. The timeline counts one merger, not two events. Other event layouts retain their complete participant columns; for example, 122253 Welbeck Community First School shows all predecessors in its amalgamation.

Casterton's second relationship card is labelled **Merged - expansion of school capacity**, dated 20 September 2013. Looking up Sedbergh School instead shows its reciprocal relationship to Casterton labelled **Merged - change in age range**. The source-link table has been removed. The unsupported separate R06 transfer override was retired on 3 December 2026. Its controlled regression fixture remains in the test catalogue and is not used by normal migration.

The public CSV is checked in as `data/provider-links.csv` and copied into the build and publish output at the same path. It is the 30 November 2026 snapshot originally supplied as `links_edubasealldata20261130.csv`; a standalone clone needs no sibling documentation checkout. A newer extract needs an explicit source and snapshot-label update. No migration evidence schema is queried by the prototype.

Run the checks with `dotnet run --project ../timeline-app-checks`. Add `-- --verify-sedbergh` to verify the local read projection after the source-driven reorganisation phase and replication have completed. Normal migration requires no override catalogue or one-off retirement script. The historical R06 retirement remains in the migration audit; automatic discovery does not recreate that unsupported transfer.

## Lifecycle warnings

Participant roles and event outcomes are separate from current lifecycle status: being an origin does not imply closure. An Open origin with a Continued outcome is valid and does not produce a warning, including in a spin-out or provision transfer. A warning is shown when an origin has a Closed event outcome but is currently Open; closure dates and any reopening evidence then need review. These presentation warnings are derived from read-model facts. Authoritative DQ warnings stay only in migration.reorganisation_dq_warning, outside the read projection and business entities.

Run the updated full migration and automatic replication refresh, then rebuild/restart the prototype yourself. No DQ warning column is required on the education provider schema. Regression checks never start the web app.
