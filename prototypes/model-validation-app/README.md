# EPR model validation app

A .NET 10 test application that checks the new model against real journeys. It isn't a service or a prototype of one.

It runs the prototype's journeys, using the front end, search and filtering of [education-provider-registry-web](https://github.com/DFE-Digital/education-provider-registry-web), on data read straight from the new model in the Read Projection. If a page can't be built from the model, or only with awkward SQL, that tells us something about the model.

It tests two things:

- **Coverage.** Does the model hold everything the prototype's pages, filters and downloads need? Where it doesn't, the gap is listed under [differences from the prototype](#differences-from-the-prototype).
- **Query cost.** Can we search and filter the normalised model directly, or do we need a query model? Every search runs as plain SQL against the model's tables, and every page shows what its queries cost.

## What it covers

| Page | Route | Built from |
| --- | --- | --- |
| Home | `/` and `/home` | The prototype's home page: search panel, browse links, download and related services |
| Search results | `/results` | The prototype's results page, filters and record-type tabs. Same query-string names, so prototype links work |
| Education provider | `/establishment/{urn}` | Details, Governance and History tabs. History is the new links UI |
| Group | `/group/{uid}` | Details, members grouped by phase, and Governance. `/establishment/{uid}` also works, as in the prototype |
| Record CSV | `/download/record/{id}` | The prototype's CSV layout |
| Download datasets | `/download` | The prototype's form. Builds a zip of CSV files from the registry |
| Help, glossary, FAQs, guidance | `/help`, `/glossary`, `/faq`, `/guidance` | The prototype's content |




## Run it

You need the .NET 10 SDK and a Read Projection with the education provider schema on 127.0.0.1:5432. The password comes from your `pgpass.conf`.

```bash
cd prototypes/model-validation-app
dotnet run
```

Then open <http://localhost:5100>.

The built CSS, JavaScript and GOV.UK assets are committed in `wwwroot`, so you don't need Node.js to run the app. If you change the styles in `Styles/` or update a front-end package, rebuild them with Node.js and commit the result:

```bash
npm install
npm run build
```

To use a different database, set the connection string before `dotnet run`:

```powershell
$env:ConnectionStrings__Registry = 'Host=127.0.0.1;Port=5432;Database=read_projection;Username=postgres;Options=-c default_transaction_read_only=on'
```

The app only reads. Every request runs in a read-only, repeatable-read transaction.

