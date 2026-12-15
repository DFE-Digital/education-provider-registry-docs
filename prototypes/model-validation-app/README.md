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
| Provider location | `/establishment/{urn}#location` | GOR, district, ward, constituency, urban/rural description, GSS local authority code, easting, northing, main-site UPRN, MSOA and LSOA. Missing values remain visible as Not recorded. |
| Group | `/group/{uid}` | Details, members grouped by phase, and Governance. `/establishment/{uid}` also works, as in the prototype |
| Record CSV | `/download/record/{id}` | The prototype's CSV layout |
| Download datasets | `/download` | The prototype's form. Builds a zip of CSV files from the registry |
| Help, glossary, FAQs, guidance | `/help`, `/glossary`, `/faq`, `/guidance` | The prototype's content |




## Run it

### Provider field display policy

[ProviderFieldPolicy.cs](Records/ProviderFieldPolicy.cs) centrally defines the Details-page field labels and provider-type visibility rules. The Razor view asks this policy whether a field applies; it contains no provider-type code lists. An empty type list preserves the existing behaviour for that field across all types. Add or change restrictions in the policy, rather than adding type checks to a view. Record availability, missing-value text and lifecycle status are separate rendering decisions. The modelling attribute matrix is not automatically treated as a public-visibility policy.

The inspectorate name applies to types `08` (non-maintained special), `10` (other independent special), `11` (other independent) and `37` (British schools overseas). The inspectorate report and last/next inspection visit dates apply only to type `37`. Applicable fields without values display Not recorded. Other types do not display these fields. The new CSV inspection columns use the same policy and remain blank for inapplicable types.

Run the updated provider migration with replication before starting this version of the application: its record query reads `education_provider.inspectorate_category`, `education_provider.inspectorate` and `education_provider.provider_inspection` in the Read Projection. Each inspectorate links to its category through `inspectorate_category_id`; the display label is read from the category reference table.

Proprietor names come from current reviewed proprietor responsibilities, falling back to `education_provider.provider_proprietor_reference` for reported BAU names. The fallback does not infer legal entities or legal forms. Special pupil counts are read from `capacity_and_pupil_measures`, separately from SEN unit and resourced provision counts. For an existing local migration, `models/schema/automation/upgrade-local-provider-details.ps1` applies and replicates the proprietor and special-pupil additions without rebuilding the full dataset.

The Location tab reads `site.easting` and `site.northing` from the provider's main site. Run the full migration with replication before starting this version: it imports main-site coordinates and additional sites with their own coordinates. Missing coordinates remain Not recorded. URN 106080 provides the local BAU check: easting 387006 and northing 391506.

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

