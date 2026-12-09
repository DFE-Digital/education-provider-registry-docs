# Linked education providers API specification

Contract version: `1.0.0`  
Service lifecycle: `beta`  
Part of the [Education provider API](education-provider-api-spec.md). [OpenAPI 2.0 contract](https://github.com/DFE-Digital/education-provider-registry-docs/blob/main/api-specs/education-provider-api.openapi.json)

This specification defines `linkedEducationProviders`, the education provider property that holds every recorded link between one education provider and another:

- reorganisations it took part in, with every participant, outcome, effect and pair
- the education providers it was preceded by, succeeded by, received provision from or gave provision to
- associations, such as sixth-form partnerships

Group memberships, such as trusts and federations, aren't links between education providers. They stay in the main payload.

The shape follows the [reorganisation logical model](../models/logical/education-provider/provider-reorganisation-logical-model.md) and the [association logical model](../models/logical/education-provider/provider-association-logical-model.md). It carries the facts the [timeline prototype](../prototypes/timeline-app/README.md) shows. The shared [representation rules](education-provider-api-spec.md#representation-rules) apply.

## What each endpoint returns

| Request | `linkedEducationProviders` contains |
| --- | --- |
| `GET /v1/education-providers/{URN}` | Everything: `reorganisations`, `precededBy`, `succeededBy`, `receivedProvisionFrom`, `gaveProvisionTo` and `associations`. |
| `GET /v1/education-providers` | `precededBy`, `succeededBy`, `receivedProvisionFrom`, `gaveProvisionTo` and `associations`. No `reorganisations`. |
| `GET /v1/education-providers?include=reorganisations` | Everything, as in the detail response. |

The collection returns every matching education provider in one response, so it leaves out reorganisations by default to keep the response small. A client that only needs predecessors and successors reads the direction lists. A client that needs outcomes, effects and patterns asks for them, or fetches the detail.

### The include parameter

| Item | Contract |
| --- | --- |
| Endpoint | `GET /v1/education-providers` only. The detail endpoint always returns everything and doesn't accept `include`. |
| `include` | Optional comma-separated array of lowercase values. The only value is `reorganisations`. Supply the parameter once, without whitespace or empty entries. Duplicate values have no additional effect. |
| Invalid `include` | Empty values or entries, repeated parameter names, whitespace or unsupported values: `400 invalid-include-parameter`, with a query validation error named `include`. Values are case-sensitive. |
| Filters | `include` doesn't change which education providers match. It combines with `status` and `educationprovidertype`. |

```http
GET /v1/education-providers?status=open&include=reorganisations
```

## The shape

```text
linkedEducationProviders
├── reorganisations[]          reorganisations this educationprovider took part in
│   ├── reorganisationId, pattern, cause, effectiveDate
│   ├── participants[]         educationprovider, outcome, effects[]
│   ├── successionPairs[]      predecessorUrn, successorUrn
│   └── transferPairs[]        originUrn, recipientUrn
├── precededBy[]               educationproviders this one succeeded: url, effectiveDate
├── succeededBy[]              educationproviders that succeeded this one: url, effectiveDate
├── receivedProvisionFrom[]    educationproviders that transferred provision to this one: url, effectiveDate
├── gaveProvisionTo[]          educationproviders this one transferred provision to: url, effectiveDate
└── associations[]             associationType, url, role, dateLinked
```

Every reorganisation participant's `provider` is an [EducationProviderReference](#educationproviderreference). Every item in `precededBy`, `succeededBy`, `receivedProvisionFrom` and `gaveProvisionTo` is an [EducationProviderLink](#educationproviderlink).

Why it looks like this:

- **One array for each kind of link.** Each array has one schema. The contract is OpenAPI 2.0, which has no `oneOf`, so one mixed array would be hard to describe and hard to generate clients from. A new kind of link later becomes a new array, which existing clients ignore.
- **Reorganisations are complete.** A reorganisation appears whole in the payload of every education provider that took part. Inside it, pairs name URNs only, because the participants already describe each education provider.
- **A reorganisation has a published ID.** It has no natural key, and it appears in several payloads. `reorganisationId` lets a client recognise it as one event. Like `siteId`, it's a stable published UUID.
- **Classifications with a lookup are CodedValue objects.** Pattern, cause, outcome, effect and association type each have a fixed lookup in the registry. Its integer ID is the published code. An association's role has no lookup, because it comes from the education provider's position in the association, so it's a plain string.
- **References carry lifecycle facts.** A client can draw a timeline, and place undated reorganisations on it, without fetching each linked education provider. The direction lists hold only URLs. A grouped link's lifecycle facts are already in its reorganisation, and a client can follow the URL for any link.
- **Pairs can stand on their own.** In the logical model, most migrated GIAS links start as pairs without a reorganisation, because GIAS records pairs, not events. We group pairs into a reorganisation only when the evidence supports it. Outcomes and effects belong to a reorganisation, so a pair on its own has neither.
- **Associations are read from this education provider's point of view.** Each one names the other education provider, why they're linked and the other education provider's role. This education provider is always the other side, so it isn't repeated.
- **Two views of the same pairs, with different names.** The direction lists describe this education provider's own links, read from its point of view. They hold every pair it's one end of, grouped or not. A reorganisation's `successionPairs` and `transferPairs` describe the event: every pair in it, including pairs this education provider isn't in. The registry stores each pair once. Only the response repeats it.

## Field structures

`CodedValue` is defined in the [education provider API specification](education-provider-api-spec.md#codedvalue). A classification with no code is a plain string.

### LinkedEducationProviders

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `reorganisations` | Conditional | `Reorganisation[]` | Reorganisations this education provider took part in. Detail responses, and collection responses with `include=reorganisations`. Non-empty array. |
| `precededBy` | Conditional | `EducationProviderLink[]` | Every education provider this one succeeded, whether or not the succession belongs to a reorganisation. Non-empty array. |
| `succeededBy` | Conditional | `EducationProviderLink[]` | Every education provider that succeeded this one. Non-empty array. |
| `receivedProvisionFrom` | Conditional | `EducationProviderLink[]` | Every education provider that transferred provision to this one and carried on. Non-empty array. |
| `gaveProvisionTo` | Conditional | `EducationProviderLink[]` | Every education provider this one transferred provision to while carrying on. Non-empty array. |
| `associations` | Conditional | `Association[]` | Associations this education provider takes part in. Non-empty array. |

### Reorganisation

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `reorganisationId` | Required | `string (uuid)` | Stable published reorganisation UUID. The same in every education provider's payload. |
| `pattern` | Required | `CodedValue` | The shape of the reorganisation. |
| `cause` | Conditional | `CodedValue` | Why it happened, when established. Never inferred from the pattern. |
| `effectiveDate` | Conditional | `string (date)` | When it took effect, when established. It isn't a participant's opening or closing date, or a GIAS link date. |
| `participants` | Required | `ReorganisationParticipant[]` | Every education provider that took part, including this one. At least two. |
| `successionPairs` | Conditional | `SuccessionPair[]` | Every pair in the reorganisation where provision moved from a predecessor to a successor. Non-empty array. |
| `transferPairs` | Conditional | `TransferPair[]` | Every pair in the reorganisation where provision moved from an origin that carried on. Non-empty array. |

A reorganisation has `successionPairs`, `transferPairs` or both.

### ReorganisationParticipant

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `provider` | Required | `EducationProviderReference` | — |
| `outcome` | Required | `CodedValue` | What this reorganisation did to the education provider. It isn't the education provider's current status. |
| `effects` | Conditional | `CodedValue[]` | Changes to its provision that came with the reorganisation. Never on a Closed participant. Non-empty array. |

### SuccessionPair

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `predecessorUrn` | Required | `string` | The participant the provision came from. |
| `successorUrn` | Required | `string` | The participant that took the provision over. Differs from `predecessorUrn`. |

### TransferPair

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `originUrn` | Required | `string` | The participant the provision came from. It carried on. |
| `recipientUrn` | Required | `string` | The participant that received the provision. Differs from `originUrn`. |

### EducationProviderLink

The other end of one of this education provider's successions or provision transfers. The list it's in says which way the link runs.

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `url` | Required | `string` | Root-relative resource URL of the other education provider: `/v1/education-providers/{URN}`. Never this education provider. |
| `effectiveDate` | Conditional | `string (date)` | When the link took effect, when established. Only for a link outside a reorganisation. A grouped link takes the reorganisation's date. |

### Association

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
An association this education provider takes part in, seen from this education provider.

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `associationType` | Required | `CodedValue` | Why the two education providers are linked. |
| `url` | Required | `string` | Root-relative resource URL of the other education provider: `/v1/education-providers/{URN}`. Never this education provider. |
| `role` | Conditional | `string` | The other education provider's part in the arrangement. Present only when the two education providers have different roles, as in a sixth-form partnership. Roles say who is the centre. They never mean predecessor or successor. |
| `dateLinked` | Conditional | `string (date)` | When the link was recorded at source, if known and consistent. It isn't a start or end date, and it doesn't show the arrangement is still active. |

### EducationProviderReference

The linked education provider as it is now. Its name and status today may differ from what they were at the time of a reorganisation. Property names match the education provider's own top-level properties.

| Property | Presence | Type | Constraint |
| --- | --- | --- | --- |
| `urn` | Required | `string` | Decimal string from 1 to 999999, without leading zeroes. |
| `educationProviderName` | Required | `string` | Published name. Non-empty. |
| `url` | Required | `string` | Root-relative resource URL: `/v1/education-providers/{URN}`. Its URN must match `urn`. |
| `educationProviderStatus` | Required | `CodedValue` | Current published status. |
| `openDate` | Conditional | `string (date)` | — |
| `closedDate` | Conditional | `string (date)` | — |
| `reasonProviderOpened` | Conditional | `CodedValue` | — |
| `reasonProviderClosed` | Conditional | `CodedValue` | — |

### Classification values

| Property | Codes and names |
| --- | --- |
| `pattern` | `1` Succession, `2` Merge, `3` Amalgamation, `4` Split, `5` Spin-out, `6` Transfer between continuing establishments, `7` Complex reorganisation |
| `cause` | `1` Academy conversion, `2` Fresh start, `3` Change of registration regime, `4` Change in status |
| `outcome` | `1` Closed, `2` Opened, `3` Continued |
| `effects[]` | `1` Age range changed, `2` Capacity increased, `3` Capacity reduced, `4` Sixth form added, `5` Sixth form removed, `6` Nursery added, `7` Nursery removed, `8` Religious character changed |
| `associationType` | `1` Sixth-form partnership, `2` Children's centre association |
| `role` | A string, with no code: Sixth-form centre or Participating school, the other education provider's role in a sixth-form partnership. Left out for a children's centre association, where both sides have the same role. |

These codes are the registry's lookup IDs. The [education provider schema](../models/schema/education-provider/education-provider-schema.sql) fixes each ID to its name with a check constraint, so they're stable. They're an exception to the general rule that lookup IDs aren't public codes. The logical model's [pattern rules](../models/logical/education-provider/provider-reorganisation-logical-model.md#pattern-rules) say which participants and pairs each pattern can have. Clients must tolerate new values.

## Rules

**Direct links only.** We list a reorganisation when this education provider is one of its participants, a link when it's one end, and an association when it's one of the two education providers in it. To follow a chain further, a client fetches the linked education provider's `url`.

**Complete items.** A listed reorganisation includes all its participants, effects, succession pairs and transfer pairs, not just the parts that involve this education provider.

**Published education providers only.** We list an item only when every education provider in it is published. Otherwise we leave the whole item out. This keeps unpublished records invisible, as the `404` rule does. When we leave out a reorganisation, we leave out its links from the direction lists too, in every response.

**Empty values.** Leave out `linkedEducationProviders` when there's nothing to list. Leave out empty arrays. Embedded provider facts follow the [provider omission rules](education-provider-api-spec.md#values-omitted-from-provider-facts): omit nulls, false flags, negative classifications and placeholders, including unknown or inapplicable opening/closure reasons. Remove any resulting empty containers. Missing dates remain omitted; no replacement date is inferred.

**What clients can rely on:**

- This education provider takes part in every item listed.
- Every URN in a reorganisation's pairs is one of its participants, and every participant is in at least one pair.
- A reorganisation has at least two participants and at least one pair.
- An education provider appears once in a reorganisation, and a pair appears once.
- A pair joins two different education providers. The same two education providers never have both a succession and a provision transfer in one reorganisation.
- A Closed participant has no effects, and a provision transfer's origin never has outcome Closed.
- Every succession and provision transfer this education provider is one end of appears once in `precededBy`, `succeededBy`, `receivedProvisionFrom` or `gaveProvisionTo`.
- When a listed reorganisation has a pair joining this education provider and a linked one, the link and the pair are the same. Count pairs from the direction lists, or from the reorganisations, but not both.
- A link that belongs to a reorganisation never has its own `effectiveDate`. Without `reorganisations` in the response, a client can't tell a grouped link from an undated one.
- The direction lists and associations are the same in the collection and the detail for the same published data version.

**Order.** Serialisation must be deterministic for ETags, so every array has a fixed order.

| Array | Order |
| --- | --- |
| `reorganisations` | Reorganisation date, oldest first, unknown dates last, then `reorganisationId`. See [Dates](#dates). |
| `participants` in a reorganisation | URN, numerically. |
| `successionPairs` and `transferPairs` | Predecessor or origin URN, then successor or recipient URN, numerically. |
| `effects` | Code, numerically. |
| `precededBy`, `succeededBy`, `receivedProvisionFrom` and `gaveProvisionTo` | The link's date, oldest first, unknown dates last, then the URN in `url`, numerically. A grouped link's date is its reorganisation's date. |
| `associations` | `dateLinked`, oldest first, unknown dates last, then the URN in `url`, numerically. |

**ETags.** References carry each linked education provider's name, status, dates and reasons. When those change, this education provider's ETag changes too, following the existing rule that ETags cover joined public facts. A collection request with `include=reorganisations` returns a different array, so it has a different ETag.

## Dates

Each date has one home, so values can't disagree.

| Date | Where it lives |
| --- | --- |
| When a reorganisation took effect | The reorganisation's `effectiveDate` |
| When a link outside a reorganisation took effect | The link's `effectiveDate` |
| When a grouped link took effect | Its reorganisation's `effectiveDate` |
| When each education provider opened and closed | `openDate` and `closedDate` in its reference |
| When an association was recorded at source | The association's `dateLinked` |

We never copy one date into another. Migrated reorganisations and pairs have no `effectiveDate`, because GIAS doesn't record one.

For ordering, a reorganisation's date is its `effectiveDate`. Without one, it's the earliest `openDate` of an Opened participant. Failing that, it's the latest `closedDate` of a Closed participant. We don't publish the result, because it's worked out rather than recorded. Clients can apply the same rule to place undated reorganisations on a timeline. A link's date for ordering is its `effectiveDate`, or its reorganisation's date when it's grouped.

## Examples

### Detail: a merge

Sedbergh Junior School closed in 2013. Its provision went to Casterton, Sedbergh Preparatory School and to Sedbergh School, which both carried on with a change each. This is Casterton's detail payload, with its other properties left out.

```json
{
  "urn": "112445",
  "educationProviderName": "Casterton, Sedbergh Preparatory School",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "93e4a869-7f5d-7e36-b68b-acfd8c3324e0",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {
              "urn": "112445",
              "educationProviderName": "Casterton, Sedbergh Preparatory School",
              "url": "/v1/education-providers/112445",
              "educationProviderStatus": {"code": "1", "name": "Open"},
              "openDate": "1914-01-01"
            },
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "1", "name": "Age range changed"}]
          },
          {
            "educationProvider": {
              "urn": "112451",
              "educationProviderName": "Sedbergh School",
              "url": "/v1/education-providers/112451",
              "educationProviderStatus": {"code": "1", "name": "Open"},
              "openDate": "1909-01-01"
            },
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "2", "name": "Capacity increased"}]
          },
          {
            "educationProvider": {
              "urn": "121739",
              "educationProviderName": "Sedbergh Junior School",
              "url": "/v1/education-providers/121739",
              "educationProviderStatus": {"code": "2", "name": "Closed"},
              "openDate": "1942-01-01",
              "closedDate": "2013-09-09",
              "reasonProviderClosed": {"code": "01", "name": "Result of Amalgamation/Merger"}
            },
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [
          {"predecessorUrn": "121739", "successorUrn": "112445"},
          {"predecessorUrn": "121739", "successorUrn": "112451"}
        ]
      }
    ],
    "precededBy": [
      {"url": "/v1/education-providers/121739"}
    ]
  }
}
```

- The merge is complete, so Sedbergh School appears in Casterton's payload.
- `precededBy` holds only Casterton's own predecessor. The pair from Sedbergh Junior School to Sedbergh School is in the merge's `successionPairs`, but Casterton isn't one end of it.
- There's no `effectiveDate`. GIAS records no event date, and migration doesn't invent one.

### Collection: the same education provider

```http
GET /v1/education-providers HTTP/1.1
Accept: application/json
```

```jsonc
[
  // ... earlier education providers
  {
    "urn": "112445",
    "educationProviderName": "Casterton, Sedbergh Preparatory School",
    // ... the rest of the education provider payload
    "linkedEducationProviders": {
      "precededBy": [
        {"url": "/v1/education-providers/121739"}
      ]
    }
  }
  // ... further education providers
]
```

With `include=reorganisations`, the item's `linkedEducationProviders` matches the detail payload above.

### Detail: a succession and an association

Kesteven and Sleaford High School Selective Academy opened in 2011, when Kesteven and Sleaford High School converted to an academy. It's also a participating school in the Sleaford Joint Sixth Form partnership.

```json
{
  "urn": "137667",
  "educationProviderName": "Kesteven and Sleaford High School Selective Academy",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "94bf7276-212a-d149-530e-61d3f72797f9",
        "pattern": {"code": "1", "name": "Succession"},
        "cause": {"code": "1", "name": "Academy conversion"},
        "participants": [
          {
            "educationProvider": {
              "urn": "120633",
              "educationProviderName": "Kesteven and Sleaford High School",
              "url": "/v1/education-providers/120633",
              "educationProviderStatus": {"code": "2", "name": "Closed"},
              "closedDate": "2011-10-31",
              "reasonProviderClosed": {"code": "10", "name": "Academy Converter"}
            },
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {
              "urn": "137667",
              "educationProviderName": "Kesteven and Sleaford High School Selective Academy",
              "url": "/v1/education-providers/137667",
              "educationProviderStatus": {"code": "1", "name": "Open"},
              "openDate": "2011-11-01",
              "reasonProviderOpened": {"code": "10", "name": "Academy Converter"}
            },
            "outcome": {"code": "2", "name": "Opened"}
          }
        ],
        "successionPairs": [
          {"predecessorUrn": "120633", "successorUrn": "137667"}
        ]
      }
    ],
    "precededBy": [
      {"url": "/v1/education-providers/120633"}
    ],
    "associations": [
      {
        "associationType": {"code": "1", "name": "Sixth-form partnership"},
        "url": "/v1/education-providers/132951",
        "role": "Sixth-form centre",
        "dateLinked": "2018-07-02"
      }
    ]
  }
}
```

### A pair on its own

Most migrated links start this way. Before Chesterton's succession is grouped into a reorganisation, the new school's payload (146326) holds:

```json
{
  "linkedEducationProviders": {
    "precededBy": [
      {"url": "/v1/education-providers/115575"}
    ]
  }
}
```

The old school's payload (115575) holds the same pair the other way round: `"succeededBy": [{"url": "/v1/education-providers/146326"}]`.

- There's no `effectiveDate`. GIAS records no event date. If one is agreed later, it goes on the link.
- There's no outcome or effect. Those belong to a reorganisation.
- Once the pair is grouped, `precededBy` and `succeededBy` don't change. The reorganisation's `successionPairs` lists it too, as in [the example for code 2](#code-2-successor).

A Spin-out uses transfer pairs instead of succession pairs, because the origin carries on. For the logical model's Rosedale example, the reorganisation would hold `"transferPairs": [{"originUrn": "137077", "recipientUrn": "141561"}]`, the origin's payload would hold `gaveProvisionTo` and the recipient's would hold `receivedProvisionFrom`. No BAU link type produces a provision transfer today.

## Examples for each BAU link type

GIAS has 19 non-archived education provider link types. This section shows what `linkedEducationProviders` holds for each one, using a real BAU link.

Migration records each link as a pair first, and groups pairs into a reorganisation only when the evidence supports it. Every succession appears in the direction lists. Each example shows the link once it's grouped, which is where its pattern, outcomes and effects come from. GIAS usually records a link from both ends. Reciprocal rows describe one pair, so the payload shows it once.

How to read the examples:

- Each one is the detail payload of the education provider in the GIAS row's `URN` column, written as `URN` → `LinkURN`.
- It shows only the links that come from this GIAS link. Other links for the same education provider are left out.
- References show only `urn`, `educationProviderName` and `url`, to keep them short. Real references also carry status, dates and reasons.
- The reorganisations follow the checked-in [discovery rules](../models/schema/migration/discover-provider-reorganisations.sql) over the checked-in [fixture links](../models/schema/seed/fixtures/reorganisation-examples-links.csv). `reorganisationId` is the UUID that migration generates from the reorganisation's pairs.

| Code | GIAS label | In `linkedEducationProviders` |
| --- | --- | --- |
| `2` | Successor | A succession. In a reorganisation of its own, the pattern is Succession. |
| `1` | Predecessor | The same kind of pair, seen from the successor. Academy conversion is the cause when the closing and opening reasons are both Academy Converter and the successor is an academy converter. |
| `1L` | Predecessor - merged | A Merge. The linked education provider closes and this one continues. |
| `6` | Successor - merged | The same Merge, seen from the education provider that closed. |
| `6.1` | Predecessor - amalgamated | An Amalgamation. The education provider that closed is the predecessor, whichever way the row points. |
| `6.2` | Successor - amalgamated | An Amalgamation, decided the same way. |
| `2K` | Result of Amalgamation | An Amalgamation, decided the same way. |
| `2F` | Successor - Split School | A Split. The origin can continue when both directions of the link agree on the date. |
| `1F` | Predecessor - Split School | The same Split, seen from a new education provider. |
| `2O` | Merged - change in age range | A Merge, with effect Age range changed on the education provider that continues. |
| `2P` | Merged - expansion of school capacity | A Merge, with effect Capacity increased on the education provider that continues. |
| `2Q` | Merged - expansion in school capacity and changer in age range | A Merge, with both effects on the education provider that continues. |
| `2A` | Expansion | A succession with effect Capacity increased on the education provider that receives the provision. The participants decide the pattern. |
| `1I` | Closure | A succession from the linked education provider, which closed. The event it belongs to decides the pattern. |
| `9` | Other | Nothing on its own. Another link between the same two education providers decides what's recorded. |
| `5` | Sixth Form Centre School | A Sixth-form partnership association, seen from the centre. The other education provider's role is Participating school. |
| `4` | Sixth Form Centre Link | The same association, seen from the school. The other education provider's role is Sixth-form centre. |
| `CC` | Children's Centre Link | A Children's centre association. It has no direction, so there's no role. |
| `0` | Not applicable | Nothing. It records no relationship. |

### Code 2: Successor

`115575` → `146326`. Chesterton Primary School closed and a new Chesterton Primary School opened. The payload is the old school's, so it has `succeededBy`.

```json
{
  "urn": "115575",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "697765ce-fa77-d8ae-1f34-4f5852e1fe7e",
        "pattern": {"code": "1", "name": "Succession"},
        "participants": [
          {
            "educationProvider": {"urn": "115575", "educationProviderName": "Chesterton Primary School", "url": "/v1/education-providers/115575"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "146326", "educationProviderName": "Chesterton Primary School", "url": "/v1/education-providers/146326"},
            "outcome": {"code": "2", "name": "Opened"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "115575", "successorUrn": "146326"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/146326"}]
  }
}
```

### Code 1: Predecessor

`146297` → `107953`. Middleton Primary School converted to an academy. The payload is the academy's, so it has `precededBy`.

```json
{
  "urn": "146297",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "3bc28e3e-cfe0-c167-6c22-bdebdbb40cbd",
        "pattern": {"code": "1", "name": "Succession"},
        "cause": {"code": "1", "name": "Academy conversion"},
        "participants": [
          {
            "educationProvider": {"urn": "107953", "educationProviderName": "Middleton Primary School", "url": "/v1/education-providers/107953"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "146297", "educationProviderName": "Middleton Primary School", "url": "/v1/education-providers/146297"},
            "outcome": {"code": "2", "name": "Opened"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "107953", "successorUrn": "146297"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/107953"}]
  }
}
```

### Code 1L: Predecessor - merged

`130488` → `130486`. Knowsley Community College closed into St Helens College.

```json
{
  "urn": "130488",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "99f5fcfa-f5db-2eed-ac4b-7f0013c14132",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "130486", "educationProviderName": "Knowsley Community College", "url": "/v1/education-providers/130486"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "130488", "educationProviderName": "St Helens College", "url": "/v1/education-providers/130488"},
            "outcome": {"code": "3", "name": "Continued"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "130486", "successorUrn": "130488"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/130486"}]
  }
}
```

### Code 6: Successor - merged

`130486` → `130488`. The same merge, from Knowsley Community College.

```json
{
  "urn": "130486",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "99f5fcfa-f5db-2eed-ac4b-7f0013c14132",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "130486", "educationProviderName": "Knowsley Community College", "url": "/v1/education-providers/130486"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "130488", "educationProviderName": "St Helens College", "url": "/v1/education-providers/130488"},
            "outcome": {"code": "3", "name": "Continued"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "130486", "successorUrn": "130488"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/130488"}]
  }
}
```

### Code 6.1: Predecessor - amalgamated

`131222` → `122244`. St Mary's Church of England Middle School closed, amalgamating into Belford First School.

```json
{
  "urn": "131222",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "e1e2ca61-e332-51a0-c081-9c13da10266a",
        "pattern": {"code": "3", "name": "Amalgamation"},
        "participants": [
          {
            "educationProvider": {"urn": "122244", "educationProviderName": "Belford First School", "url": "/v1/education-providers/122244"},
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {
              "urn": "131222",
              "educationProviderName": "St Mary's Church of England Middle School",
              "url": "/v1/education-providers/131222"
            },
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "131222", "successorUrn": "122244"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/122244"}]
  }
}
```

### Code 6.2: Successor - amalgamated

`117288` → `117236`. Redbourn Junior School closed, amalgamating into Redbourn Infants' and Nursery School.

```json
{
  "urn": "117288",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "3d6a4586-8ff1-db08-e084-404f6ed1de91",
        "pattern": {"code": "3", "name": "Amalgamation"},
        "participants": [
          {
            "educationProvider": {
              "urn": "117236",
              "educationProviderName": "Redbourn Infants' and Nursery School",
              "url": "/v1/education-providers/117236"
            },
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {"urn": "117288", "educationProviderName": "Redbourn Junior School", "url": "/v1/education-providers/117288"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "117288", "successorUrn": "117236"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/117236"}]
  }
}
```

### Code 2K: Result of Amalgamation

`143910` → `140046`. Home Farm School closed, amalgamating into Clay Hill School.

```json
{
  "urn": "143910",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "490f2d97-725a-03df-f410-f70bc104ba35",
        "pattern": {"code": "3", "name": "Amalgamation"},
        "participants": [
          {
            "educationProvider": {"urn": "140046", "educationProviderName": "Clay Hill School", "url": "/v1/education-providers/140046"},
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {"urn": "143910", "educationProviderName": "Home Farm School", "url": "/v1/education-providers/143910"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "143910", "successorUrn": "140046"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/140046"}]
  }
}
```

### Code 2F: Successor - Split School

`135886` → `145957`. NCEA Duke's Secondary School carried on, and NCEA Bishop's Primary School and NCEA Castle School opened from it. Duke's is a predecessor that continues.

```json
{
  "urn": "135886",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "b83d14c7-22c8-844f-bb1d-c4227cf3e536",
        "pattern": {"code": "4", "name": "Split"},
        "participants": [
          {
            "educationProvider": {"urn": "135886", "educationProviderName": "NCEA Duke's Secondary School", "url": "/v1/education-providers/135886"},
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {"urn": "145956", "educationProviderName": "NCEA Bishop's Primary School", "url": "/v1/education-providers/145956"},
            "outcome": {"code": "2", "name": "Opened"}
          },
          {
            "educationProvider": {"urn": "145957", "educationProviderName": "NCEA Castle School", "url": "/v1/education-providers/145957"},
            "outcome": {"code": "2", "name": "Opened"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "135886", "successorUrn": "145956"}, {"predecessorUrn": "135886", "successorUrn": "145957"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/145956"}, {"url": "/v1/education-providers/145957"}]
  }
}
```

### Code 1F: Predecessor - Split School

`145957` → `135886`. The same split, from NCEA Castle School.

```json
{
  "urn": "145957",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "b83d14c7-22c8-844f-bb1d-c4227cf3e536",
        "pattern": {"code": "4", "name": "Split"},
        "participants": [
          {
            "educationProvider": {"urn": "135886", "educationProviderName": "NCEA Duke's Secondary School", "url": "/v1/education-providers/135886"},
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {"urn": "145956", "educationProviderName": "NCEA Bishop's Primary School", "url": "/v1/education-providers/145956"},
            "outcome": {"code": "2", "name": "Opened"}
          },
          {
            "educationProvider": {"urn": "145957", "educationProviderName": "NCEA Castle School", "url": "/v1/education-providers/145957"},
            "outcome": {"code": "2", "name": "Opened"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "135886", "successorUrn": "145956"}, {"predecessorUrn": "135886", "successorUrn": "145957"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/135886"}]
  }
}
```

### Code 2O: Merged - change in age range

`116237` → `116236`. Park View Infant School closed into Park View Primary School, which changed its age range.

```json
{
  "urn": "116237",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "2a3a7c93-d05a-41d1-6322-3a31cb29241d",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "116236", "educationProviderName": "Park View Infant School", "url": "/v1/education-providers/116236"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "116237", "educationProviderName": "Park View Primary School", "url": "/v1/education-providers/116237"},
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "1", "name": "Age range changed"}]
          }
        ],
        "successionPairs": [{"predecessorUrn": "116236", "successorUrn": "116237"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/116236"}]
  }
}
```

### Code 2P: Merged - expansion of school capacity

`130490` → `135387`. South Sefton College closed into Hugh Baird College, which increased its capacity.

```json
{
  "urn": "130490",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "75bcb243-dc67-d8b9-bb95-a8277e94bde5",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "130490", "educationProviderName": "Hugh Baird College", "url": "/v1/education-providers/130490"},
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "2", "name": "Capacity increased"}]
          },
          {
            "educationProvider": {"urn": "135387", "educationProviderName": "South Sefton College", "url": "/v1/education-providers/135387"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "135387", "successorUrn": "130490"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/135387"}]
  }
}
```

### Code 2Q: Merged - expansion in school capacity and changer in age range

`105373` → `105374`. Bury Grammar School Girls closed into Bury Grammar Schools, which changed its age range and increased its capacity.

```json
{
  "urn": "105373",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "6bac79ed-7ac0-0d1b-42ac-2c233d783b6d",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "105373", "educationProviderName": "Bury Grammar Schools", "url": "/v1/education-providers/105373"},
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "1", "name": "Age range changed"}, {"code": "2", "name": "Capacity increased"}]
          },
          {
            "educationProvider": {"urn": "105374", "educationProviderName": "Bury Grammar School Girls", "url": "/v1/education-providers/105374"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "105374", "successorUrn": "105373"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/105374"}]
  }
}
```

### Code 2A: Expansion

`131441` → `133660`. Poplar Grove School closed into Brent River College, which increased its capacity. One closed and one continued, so the pattern is Merge.

```json
{
  "urn": "131441",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "44fe00aa-71b5-429c-69ef-07e23896070e",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "131441", "educationProviderName": "Poplar Grove School", "url": "/v1/education-providers/131441"},
            "outcome": {"code": "1", "name": "Closed"}
          },
          {
            "educationProvider": {"urn": "133660", "educationProviderName": "Brent River College", "url": "/v1/education-providers/133660"},
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "2", "name": "Capacity increased"}]
          }
        ],
        "successionPairs": [{"predecessorUrn": "131441", "successorUrn": "133660"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/133660"}]
  }
}
```

### Code 1I: Closure

`112445` → `121739`. Part of the Sedbergh merge in the [detail example](#detail-a-merge), from Casterton.

```json
{
  "urn": "112445",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "93e4a869-7f5d-7e36-b68b-acfd8c3324e0",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {
              "urn": "112445",
              "educationProviderName": "Casterton, Sedbergh Preparatory School",
              "url": "/v1/education-providers/112445"
            },
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "1", "name": "Age range changed"}]
          },
          {
            "educationProvider": {"urn": "112451", "educationProviderName": "Sedbergh School", "url": "/v1/education-providers/112451"},
            "outcome": {"code": "3", "name": "Continued"},
            "effects": [{"code": "2", "name": "Capacity increased"}]
          },
          {
            "educationProvider": {"urn": "121739", "educationProviderName": "Sedbergh Junior School", "url": "/v1/education-providers/121739"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "121739", "successorUrn": "112445"}, {"predecessorUrn": "121739", "successorUrn": "112451"}]
      }
    ],
    "precededBy": [{"url": "/v1/education-providers/121739"}]
  }
}
```

### Code 9: Other

`130529` → `130527`. The Other row adds nothing. The two colleges' Predecessor row, `130527` → `130529`, gives a Merge: Dearne Valley College closed into RNN Group.

```json
{
  "urn": "130529",
  "linkedEducationProviders": {
    "reorganisations": [
      {
        "reorganisationId": "3707cc2b-2501-8ffc-3b54-f84e4a1c8e01",
        "pattern": {"code": "2", "name": "Merge"},
        "participants": [
          {
            "educationProvider": {"urn": "130527", "educationProviderName": "RNN Group", "url": "/v1/education-providers/130527"},
            "outcome": {"code": "3", "name": "Continued"}
          },
          {
            "educationProvider": {"urn": "130529", "educationProviderName": "Dearne Valley College", "url": "/v1/education-providers/130529"},
            "outcome": {"code": "1", "name": "Closed"}
          }
        ],
        "successionPairs": [{"predecessorUrn": "130529", "successorUrn": "130527"}]
      }
    ],
    "succeededBy": [{"url": "/v1/education-providers/130527"}]
  }
}
```

### Code 5: Sixth Form Centre School

`132951` → `137667`. Sleaford Joint Sixth Form and Kesteven and Sleaford High School Selective Academy, from the sixth-form centre.

```json
{
  "urn": "132951",
  "linkedEducationProviders": {
    "associations": [
      {
        "associationType": {"code": "1", "name": "Sixth-form partnership"},
        "url": "/v1/education-providers/137667",
        "role": "Participating school",
        "dateLinked": "2018-07-02"
      }
    ]
  }
}
```

### Code 4: Sixth Form Centre Link

`137667` → `132951`. The same partnership, from the school.

```json
{
  "urn": "137667",
  "linkedEducationProviders": {
    "associations": [
      {
        "associationType": {"code": "1", "name": "Sixth-form partnership"},
        "url": "/v1/education-providers/132951",
        "role": "Sixth-form centre",
        "dateLinked": "2018-07-02"
      }
    ]
  }
}
```

### Code CC: Children's Centre Link

`20018` → `22924`. Abbey Children's Centre and Steers Mead Children's Centres, linked on 6 September 2017. This comes from the education provider's links tab in GIAS, because the 30 November 2026 links file has no `CC` rows.

```json
{
  "urn": "20018",
  "linkedEducationProviders": {
    "associations": [
      {
        "associationType": {"code": "2", "name": "Children's centre association"},
        "url": "/v1/education-providers/22924",
        "dateLinked": "2017-09-06"
      }
    ]
  }
}
```

### Code 0: Not applicable

This code records no relationship, so it creates nothing in `linkedEducationProviders`. There's no example: no BAU link in the 30 November 2026 links file uses it.


