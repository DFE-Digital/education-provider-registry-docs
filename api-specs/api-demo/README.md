# Education provider API demo

A small .NET 10 program that serves the [Education provider API specification](../education-provider-api-spec.md) and the [linked education providers API specification](../linked-education-providers-api-spec.md) (contract 1.0.0), with the pagination extension described below. Its [OpenAPI 3 contract](openapi.json) describes the demo's routes and response shapes. It reads from the local read replica at `127.0.0.1:5432/read_projection`, which is populated by the [local schema automation](../../models/schema/local-schema-and-migration-guide.md).

```http
GET /v1/education-providers/{URN}
GET /v1/education-provider-types
GET /openapi/v1.json
GET /swagger
GET /v1/education-providers
GET /v1/education-providers?educationprovidertype=01,02,03
GET /v1/education-providers?educationprovidertype=01,02,03&status=open
GET /v1/education-providers?status=open
GET /v1/education-providers?status=closed
GET /v1/education-providers?page=2
GET /v1/education-providers?page=2&pageSize=100&status=open
GET /v1/education-providers?include=reorganisations
```

It's a demo, not production code. It runs on `http://localhost:5080` and only listens on your own machine.

## Education provider types and filtering

`GET /v1/education-provider-types` returns every row from `education_provider.provider_type`, ordered by code, as a bare JSON array. Each object contains only `code` and `name`. Codes retain leading zeroes. The endpoint accepts no query parameters.

```json
[
  { "code": "01", "name": "Community school" },
  { "code": "02", "name": "Voluntary aided school" },
  { "code": "03", "name": "Voluntary controlled school" },
  { "code": "05", "name": "Foundation school" }
]
```

This is an abbreviated example; the endpoint returns the full loaded lookup, including types with no published education providers.

`educationprovidertype=01,02,03` selects any of those type codes (**OR**). It combines with `status` using **AND**, before pagination. Supply the parameter once, using comma-separated two-digit strings without spaces. Empty entries, repeated parameters and malformed codes return `400 invalid-educationprovidertype-filter`. Duplicate codes have no additional effect. Well-formed codes absent from the lookup match no education providers.

## Linked education providers

Every education provider payload can carry `linkedEducationProviders`, as the [linked education providers API specification](../linked-education-providers-api-spec.md) describes:

- The detail endpoint always returns all of it: `reorganisations`, `precededBy`, `succeededBy`, `receivedProvisionFrom`, `gaveProvisionTo` and `associations`.
- The collection returns the direction lists and `associations`. Add `include=reorganisations` to get reorganisations as well. It isn't a filter, and it's kept in the next-page link.
- Empty values, repeated parameters or anything other than `reorganisations` return `400 invalid-include-parameter`.

The demo reads the reorganisation, succession, provision transfer and association tables. It lists an item only when every education provider in it is Open or Closed. If the database was built before those tables existed, the payload simply has no `linkedEducationProviders`.

The default fixture has no links between its three schools, so you'll only see `linkedEducationProviders` against a database with reorganisation data.

## OpenAPI resource

Open <http://localhost:5080/openapi/v1.json> or request:

```http
GET /openapi/v1.json
```

This serves the maintained [demo OpenAPI 3 contract](openapi.json), bundled with the shared education provider and problem schemas so consumers need only one URL. It includes the education-provider-types resource, OR/AND filter description and the demo's pagination envelope. It supports ETags and conditional requests and is available without a database connection. The relative server URL uses the origin serving the document, including when the demo runs on a different port.

```powershell
Invoke-RestMethod http://localhost:5080/openapi/v1.json | ConvertTo-Json -Depth 30
```

## Swagger UI

Open <http://localhost:5080/swagger> to browse the API and send **Try it out** requests from your browser. Swagger UI loads the existing `/openapi/v1.json` resource, including its OR/AND filter descriptions and response schemas. The UI's HTML, JavaScript and CSS are served locally from the Swagger UI package; no CDN is required. It follows the demo's port when you override `--urls`.

The OpenAPI JSON can also be imported into other API clients. Swagger UI and the specification resource are available without a database connection; education provider requests still need the local database.

## Pagination

The collection defaults to `page=1` and `pageSize=1000`, ordered by URN. Both parameters must be positive integers supplied once; `pageSize` has a maximum of 10,000. The optional `status` and `educationprovidertype` filters apply before pagination. They, and `include`, are preserved in the next-page link.

The collection now returns an object containing `items`, `page`, `pageSize`, `hasNextPage` and `next`. This pagination envelope is a demo extension to contract 1.0.0's bare collection array; the individual-education-provider endpoint is unchanged.

Follow the relative `next` URL, for example `/v1/education-providers?page=2&pageSize=1000`, until `hasNextPage` is `false` and `next` is `null`. A page beyond the available data returns an empty `items` array and the same final-page indicators. An exactly full final page also returns `hasNextPage: false`.

Each request reads a consistent snapshot, but rebuilding or changing the dataset between page requests can shift records between pages.

## Before you start

You need:

- the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- PostgreSQL running locally on port 5432
- the `read_projection` database, populated from the transactional Education Provider database by the local replication workflow

If the .NET 10 SDK is not installed, install it from <https://dotnet.microsoft.com/download/dotnet/10.0>.

The checked-in SQL rebuild is for the small reorganisation test dataset. It
recreates the transactional `education_provider` database on port 5433 and refreshes
`read_projection` through logical replication with 53 education providers. It
replaces the replicated dataset; do not run it if you need to preserve the
current read-replica contents.

Run it from the repository root only when that test dataset is wanted:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-provider-from-checked-in-sql.ps1"
```

The demo uses `%APPDATA%\postgresql\pgpass.conf` for its PostgreSQL password.

## Run it

From this folder:

```powershell
dotnet run
```

The project runs through the `dotnet` host rather than generating a standalone executable, allowing it to run where Windows blocks execution of newly built `.exe` files.

The first run downloads the PostgreSQL driver from NuGet and builds the program. Press Ctrl+C to stop.

If port 5080 is already in use, pick another:

```powershell
dotnet run --configuration Release -- --urls http://localhost:5090
```

## Try it

```powershell
Invoke-RestMethod http://localhost:5080/v1/education-providers/137603 | ConvertTo-Json -Depth 10
Invoke-RestMethod http://localhost:5080/v1/education-provider-types | ConvertTo-Json
Invoke-RestMethod "http://localhost:5080/v1/education-providers?educationprovidertype=01,02,03&status=open" | ConvertTo-Json -Depth 10
Invoke-RestMethod "http://localhost:5080/v1/education-providers?status=open" | ConvertTo-Json -Depth 10
curl.exe -i http://localhost:5080/v1/education-providers/ABC
```



A browser works too. Open <http://localhost:5080/v1/education-providers/109613>.

The checked-in test dataset includes these three original sanity-check schools:

| URN | School | What it shows |
| --- | --- | --- |
| 100018 | Netley Primary School & Centre for Autism | SEN types, resourced provision and an SEN unit |
| 109613 | Milton Ernest CofE Primary School | Faith context and a maintaining council with a start date |
| 137603 | Ridgewood School | An academy |

Some checked-in fixture values are intentionally obfuscated; for example,
addresses may say "obfuscated" and phone numbers may be "111111". The API's
read-replica database can contain many more education providers than these examples.

## Settings

Settings live in `appsettings.json`. You can override any of them with an environment variable.

| Setting | Default | Environment variable |
| --- | --- | --- |
| Address | `http://localhost:5080` | `Urls` |
| Database | `read_projection` on `127.0.0.1:5432` as `postgres` | `ConnectionStrings__Registry` |
| Rate limit | 120 requests a minute for each caller | `RateLimit__PermitLimit`, `RateLimit__WindowSeconds` |

For example, to point at a different database:

```powershell
$env:ConnectionStrings__Registry = 'Host=127.0.0.1;Port=5432;Database=provider_test;Username=postgres'
dotnet run --configuration Release
```

There's no password in the settings. The database driver reads it from `%APPDATA%\postgresql\pgpass.conf`.

Every connection is read-only. The connection string turns on `default_transaction_read_only`, and every request also runs `SET TRANSACTION READ ONLY`. It still logs in as `postgres`, though. A real service would use a read-only role.

## What the demo follows from the contract

- **Exact paths.** Lowercase segments only. A trailing slash returns 404.
- **Validation.** Requests are checked in the contract's order: path, method, body, query, then URN.
- **Errors.** Every error is RFC 9457 problem details with `code`, `requestId` and, for validation errors, `errors`.
- **Negotiation.** `Accept` and `Accept-Encoding` support quality values. You get gzip when you ask for it, and a 406 when nothing you accept is available.
- **ETags.** SHA-256 of the exact bytes sent, after gzip, as Base64url. `If-None-Match` uses weak comparison and accepts `*`. A match returns 304.
- **Headers.** `API-Version`, `API-Status`, `X-Request-ID` and `Data-Last-Refreshed-At` go on every response, including 429s.
- **Refresh timestamp.** For the local read replica, `Data-Last-Refreshed-At` uses `pg_stat_subscription.latest_end_time` for `education_provider_subscription`. This is the latest publisher transaction end-time reported by logical replication, not an ETL run timestamp. If the database has no `education_provider_subscription`, such as a plain copy without replication, the demo uses the latest `last_changed_date` in `provider_lifecycle` instead.
- **One consistent view.** Each request reads in one repeatable-read transaction.
- **Representation.** Provider facts omit nulls, false flags, empty containers and negative/placeholder classifications, including No boarders, No Nursery Classes, Does not have a sixth form, Not approved, None and Not applicable. Parent objects left empty are also omitted. Meaningful numeric zeroes and leading zeroes in codes are retained. Pagination metadata (`hasNextPage: false`, `next: null`, `items: []`) is unchanged. See the [omission rules](../education-provider-api-spec.md#values-omitted-from-provider-facts).
- **Ordering.** Collections are sorted by URN, and sites put the main site first. SEN names are sorted. Linked education provider arrays follow the ordering rules in the linked education providers specification.
- **Rate limiting.** Over the limit, you get a 429 with `Retry-After`.
- **Outages.** If the database is down, you get a 503 `publication-unavailable`. Unexpected failures return a 500 with no internal detail.

## Representation checks

From the repository root, run:

```powershell
dotnet run --project .\api-specs\api-demo-checks -- .\api-specs
```

These checks cover omission rules, meaningful zeroes, true-only flags, empty parents, contract examples and stored response bodies without database access. Stored provider responses were normalised to the new rules; their [manifest](precanned-responses/manifest.json) retains the original capture dates and identifies transformed bodies.
