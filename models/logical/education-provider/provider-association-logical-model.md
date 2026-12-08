# Education provider associations: logical model

This slice records arrangements between education providers, such as a sixth-form centre and its participating schools. An association does not mean that provision moved or that an education provider opened or closed. Reorganisation, succession and provision transfer are covered by the [reorganisation model](provider-reorganisation-logical-model.md).

## What the model separates

| Concept | What it records | Entity |
| --- | --- | --- |
| **Association** | An arrangement connecting two education providers | `provider_association` |
| **Association type** | The kind of arrangement and the roles of its participants | `provider_association_type` |

## Logical model

```mermaid
erDiagram
    PROVIDER ||--o{ PROVIDER_ASSOCIATION : "is first participant in"
    PROVIDER ||--o{ PROVIDER_ASSOCIATION : "is second participant in"
    PROVIDER_ASSOCIATION }o--|| PROVIDER_ASSOCIATION_TYPE : "has type"

    PROVIDER {
        uuid provider_id PK
        integer urn UK
        string name
    }

    PROVIDER_ASSOCIATION {
        uuid provider_association_id PK
        integer provider_association_type_id FK
        uuid first_provider_id FK
        uuid second_provider_id FK
        date link_date
    }

    PROVIDER_ASSOCIATION_TYPE {
        integer provider_association_type_id PK
        string name UK
    }
```

An education provider can take part in zero or more associations in either role. Each association has exactly two different education providers and one association type.

## Education provider association

`provider_association` records one arrangement between two education providers. Reciprocal source observations describe the same arrangement, rather than two associations.

Business-friendly pattern:

```text
Which providers are associated, how are they related, and what link date is recorded?
```

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `provider_association_id` | Yes | Opaque technical key, retained when the same association is imported again. |
| `provider_association_type_id` | Yes | The kind of arrangement. References association type. |
| `first_provider_id` | Yes | The first participant. Its business role depends on the association type. |
| `second_provider_id` | Yes | The second participant. It must differ from the first. |
| `link_date` | No | Source-recorded link date, where known and consistent. It is not a confirmed start or end date. |

- Both participants must exist in the education provider register.
- There is at most one association for the same type and participant pair, stored in the order defined below.
- First and second identify participant roles or storage order. They do not mean predecessor and successor.
- An association creates no reorganisation event, participant outcome or provision-transfer pair.
- A recorded association does not establish whether the arrangement is currently active. Start dates, end dates and changes to membership are not established by this slice.

### Participant roles

| Association type | First participant | Second participant | Direction |
| --- | --- | --- | --- |
| Sixth-form partnership | Sixth-form centre | Participating school | Roles distinguish the centre from its school; no succession is implied. |
| Children's centre association | Associated education provider | Associated education provider | Undirected. Store the lower URN first so reciprocal observations resolve to the same pair. |

### Link dates

Keep an unknown date null. Where one or more observations provide the same known date, retain it. If known dates conflict, leave `link_date` null and record a migration DQ warning. A missing date on one observation does not invalidate an agreed known date on another.

Preserve every source observation and its date in the migration evidence. Do not substitute an education provider's opening or closure date for a missing link date, or infer a membership period from it.

## Association type

`provider_association_type` is a closed reference list with an integer key and a unique name, following the same pattern as `reorganisation_pattern`.

Business-friendly pattern:

```text
What kind of arrangement connects these providers?
```

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `provider_association_type_id` | Yes | Internal integer key. It is not a BAU LinkType code. |
| `name` | Yes | Unique business name for the kind of arrangement. |

| ID | Name | Meaning |
| --- | --- | --- |
| 1 | Sixth-form partnership | A sixth-form centre is associated with a participating school. |
| 2 | Children's centre association | Two education providers are connected by a children's centre association. |

## Source mapping

| BAU LinkType | Source observation | Association recorded |
| --- | --- | --- |
| `4` Sixth Form Centre Link | School → centre | Sixth-form partnership, with centre first and school second. |
| `5` Sixth Form Centre School | Centre → school | The same sixth-form partnership. A reciprocal `4` observation does not create another association. |
| `CC` Children's Centre Link | Education provider ↔ education provider | Undirected children's centre association, ordered by URN. |


## Examples

**Sleaford Joint Sixth Form**

132951 Sleaford Joint Sixth Form is the centre in three associations:

| Participating school | Association type | Recorded link date |
| --- | --- | --- |
| 136044 St George's Academy | Sixth-form partnership | 2 July 2010 |
| 137213 Carre's Grammar School | Sixth-form partnership | 10 August 2012 |
| 137667 Kesteven and Sleaford High School Selective Academy | Sixth-form partnership | 2 July 2018 |

Six reciprocal `4`/`5` observations become three associations. The dates record the source links; they do not establish when each school joined or left the arrangement.
