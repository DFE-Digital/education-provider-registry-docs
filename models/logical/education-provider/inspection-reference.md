# Inspection reference

This slice records the current inspectorate, inspection report URL and visit dates published for an education provider.

It adds three entities to the [core provider model](core-provider-data-logical-model.md): `provider_inspection`, one shared `inspectorate` reference list and the `inspectorate_category` reference list. Each inspectorate references its category through a required foreign key.

## Logical model

```mermaid
erDiagram
    PROVIDER ||--o| PROVIDER_INSPECTION : "has inspection reference"
    PROVIDER_INSPECTION }o--o| INSPECTORATE : "names inspectorate"
    INSPECTORATE }o--|| INSPECTORATE_CATEGORY : "belongs to"

    PROVIDER {
        uuid provider_id PK
        numeric urn UK
        string name
    }

    PROVIDER_INSPECTION {
        uuid provider_inspection_id PK
        uuid provider_id FK, UK
        integer inspectorate_id FK
        string report_url
        date last_inspection_visit_date
        date next_inspection_visit_date
    }

    INSPECTORATE {
        integer inspectorate_id PK
        integer inspectorate_category_id FK
        string source_code
        string name
    }

    INSPECTORATE_CATEGORY {
        integer inspectorate_category_id PK
        string code UK
        string name UK
    }
```

## Inspectorate category

`inspectorate_category` defines the inspection context. It contains Overseas and Independent, shared by all inspectorates in each context. Each category can classify many inspectorate entries; each inspectorate must reference exactly one category.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `inspectorate_category_id` | Yes | Internal integer primary key. Inspectorates reference this ID. |
| `code` | Yes | Unique EPR-owned code: `overseas` or `independent`. Identifies the source dictionary context, independently of inspectorate source codes. |
| `name` | Yes | Unique display label: Overseas or Independent. Stored once on the category reference row. |



## Inspectorate

`inspectorate` is the shared reference list of bodies that inspect overseas and independent schools. Each entry belongs to one category, so the same organisation can be represented in both inspection contexts.

Business-friendly pattern:

```text
Which body inspects this provider, and is it recorded for overseas or independent schools?
```

- The required category relationship resolves to Overseas or Independent.
- Many education providers can reference the same inspectorate entry.
- The same inspectorate name may appear in both categories.
- A source code identifies an entry within its category; it does not identify an inspectorate across both categories.
- BAU `Not applicable`, `Unknown` and missing values create no inspectorate entry and no relationship to an inspectorate.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `inspectorate_id` | Yes | Internal integer primary key, independent of the source dictionary codes. |
| `inspectorate_category_id` | Yes | Foreign key to `inspectorate_category`; identifies the inspection context. |
| `source_code` | Conditional | Original business code, retained as text where available. The pair `(inspectorate_category_id, source_code)` is unique when the code is supplied. |
| `name` | Yes | Recorded name of the inspectorate. |

Where only a name is available, a provisional entry can be identified by category and name. Repeated occurrences resolve to that same entry. Do not invent a source code. Reconcile the entry with the source dictionary when available, preserving its internal ID where the match is established. Ambiguous matches require review.

## Provider inspection

`provider_inspection` records an education provider's current published inspection reference: who inspects it, where the report can be found, and the recorded visit dates.

Business-friendly pattern:

```text
Who inspects this provider, where can I read its report, and when was its last or next inspection visit?
```

- An education provider has zero or one current inspection reference in this slice.
- The inspectorate, report URL and visit dates are independently optional: a report or date may be recorded without a named inspectorate.
- Create a record only when at least one of those details is supplied.
- A missing record means no inspection information is recorded; it does not mean the provider has never been inspected.
- A blank next-visit date remains unknown. Do not calculate or infer a future inspection date.
- This slice records the current published details; inspection history, judgements and ratings are outside its scope.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `provider_inspection_id` | Yes | UUID technical key for the inspection reference, retained when the same provider's record is replayed. |
| `provider_id` | Yes | Owner relationship to `provider`; unique so there is at most one current inspection reference per provider. |
| `inspectorate_id` | Conditional | Foreign key to the inspectorate entry in the appropriate Overseas or Independent category; null when BAU records Not applicable, Unknown or no value. |
| `report_url` | Conditional | Recorded URL of the inspection report. |
| `last_inspection_visit_date` | Conditional | Recorded date of the last inspection visit. |
| `next_inspection_visit_date` | Conditional | Recorded date of the next inspection visit, where supplied. |

The existing `provider.ofsted_link` is a separate external navigation link. It is not evidence of an inspection and does not populate these fields.

