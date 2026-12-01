# Reorganisation timeline

A one-page .NET 10 web app that shows an establishment's reorganisations as a timeline, latest at the top. Enter a URN and select **Show** to see the reorganisations it took part in. Toggle "Include connected reorganisations" to immediately refresh the displayed timeline with or without related establishments. Typing or pressing Enter in the text box does not search; an edited URN only takes effect when Show is selected.

It reads the local Read Projection database, replicated from the transactional server, using a read-only connection.

## Run it

You need the .NET 10 SDK and the local `read_projection` database on port 5432, with the establishment schema and reorganisation tables replicated.

```powershell
cd education-provider-registry-docs/prototypes/timeline-app
dotnet run
```

Then open <http://localhost:5090>. The API demo uses port 5080, so you can run both at once.

To prefill a URN, use `http://localhost:5090/?urn=135771`, then select **Show**.

## Connecting to a different database

The connection string is `ConnectionStrings:Registry` in [appsettings.json](appsettings.json). The default is `127.0.0.1:5432/read_projection`. An existing environment variable overrides this default. To explicitly select the read server before `dotnet run`:

```powershell
$env:ConnectionStrings__Registry = 'Host=127.0.0.1;Port=5432;Database=read_projection;Username=postgres;Options=-c default_transaction_read_only=on'
```

The password comes from your `pgpass.conf`, as it does for the API demo.

## What it shows

- **Reorganisations** come from `establishment_reorganisation` and its participants, effects, successions and provision transfers.
- **Pairs without a reorganisation** appear as their own entries, with the badge "Pair without a reorganisation".
- **Dates:** where a reorganisation has no effective date, the page uses the earliest opening date of an establishment it opened. Failing that, it uses the latest closing date of one it closed. Entries with neither come last, under "Undated".
- **Titles** are generated from the pattern, cause and participants, because the database stores no title. For example, "Joseph Priestley College amalgamated into Leeds City College".
- **Connected search** stops after 20 steps or 300 entries, and the summary says so.

Every establishment can be looked up. 

If reorganisation tables are missing, check the connection override and the [local replication setup](../../../docs/transformation/low-level/ETL/replication-pipeline/native-local/README.md). Restart the app after changing its connection string; do not run the transactional schema rebuild against the Read Projection.

## Files

| File | Purpose |
| --- | --- |
| [Program.cs](Program.cs) | Serves the page and `GET /api/timeline?urn=…&connected=true` |
| [TimelineStore.cs](TimelineStore.cs) | Reads the database in one read-only transaction and follows connected establishments |
| [Titles.cs](Titles.cs) | Plain-English titles for each pattern |
| [wwwroot/](wwwroot/) | The page: `index.html`, `app.css` and `app.js` |

## Succession language

Pattern 1 is displayed as **Succession**, matching its database name. Looking up a predecessor shows a **Successor:** title; looking up the successor shows **Predecessor:**. Connected events use a neutral succession sentence. Cards retain the Closed/Opened outcomes and add predecessor/successor roles from the directed pairs. Academy conversion remains a separate cause badge. Automatically generated BAU discovery diagnostics are not shown on the card.

The checks in `../timeline-app-checks` exercise the production formatter without starting the web app.

Amalgamation can have an Opened or Continued successor. Continued successors are described as receiving an amalgamation, never as newly formed. Explicit BAU codes `2K`, `6.1` and `6.2` take precedence over inferred structural patterns; the app displays the stored classification.
