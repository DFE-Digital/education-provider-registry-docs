# Establishment associations: logical model

This slice records arrangements between establishments, such as a sixth-form centre and its participating schools. An association does not mean that provision moved or that an establishment opened or closed. Reorganisation, succession and provision transfer are covered by the [reorganisation model](establishment-reorganisation-logical-model.md).

## What the model separates

| Concept | What it records | Entity |
| --- | --- | --- |
| **Association** | An arrangement connecting two establishments | `establishment_association` |
| **Association type** | The kind of arrangement and the roles of its participants | `establishment_association_type` |

## Logical model

```mermaid
erDiagram
    ESTABLISHMENT ||--o{ ESTABLISHMENT_ASSOCIATION : "is first participant in"
    ESTABLISHMENT ||--o{ ESTABLISHMENT_ASSOCIATION : "is second participant in"
    ESTABLISHMENT_ASSOCIATION }o--|| ESTABLISHMENT_ASSOCIATION_TYPE : "has type"

    ESTABLISHMENT {
        uuid establishment_id PK
        integer urn UK
        string name
    }

    ESTABLISHMENT_ASSOCIATION {
        uuid establishment_association_id PK
        integer establishment_association_type_id FK
        uuid first_establishment_id FK
        uuid second_establishment_id FK
        date link_date
    }

    ESTABLISHMENT_ASSOCIATION_TYPE {
        integer establishment_association_type_id PK
        string name UK
    }
```

An establishment can take part in zero or more associations in either role. Each association has exactly two different establishments and one association type.

## Establishment association

`establishment_association` records one arrangement between two establishments. Reciprocal source observations describe the same arrangement, rather than two associations.

Business-friendly pattern:

```text
Which establishments are associated, how are they related, and what link date is recorded?
```

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `establishment_association_id` | Yes | Opaque technical key, retained when the same association is imported again. |
| `establishment_association_type_id` | Yes | The kind of arrangement. References association type. |
| `first_establishment_id` | Yes | The first participant. Its business role depends on the association type. |
| `second_establishment_id` | Yes | The second participant. It must differ from the first. |
| `link_date` | No | Source-recorded link date, where known and consistent. It is not a confirmed start or end date. |

- Both participants must exist in the establishment register.
- There is at most one association for the same type and participant pair, stored in the order defined below.
- First and second identify participant roles or storage order. They do not mean predecessor and successor.
- An association creates no reorganisation event, participant outcome or provision-transfer pair.
- A recorded association does not establish whether the arrangement is currently active. Start dates, end dates and changes to membership are not established by this slice.

### Participant roles

| Association type | First participant | Second participant | Direction |
| --- | --- | --- | --- |
| Sixth-form partnership | Sixth-form centre | Participating school | Roles distinguish the centre from its school; no succession is implied. |
| Children's centre association | Associated establishment | Associated establishment | Undirected. Store the lower URN first so reciprocal observations resolve to the same pair. |

### Link dates

Keep an unknown date null. Where one or more observations provide the same known date, retain it. If known dates conflict, leave `link_date` null and record a migration DQ warning. A missing date on one observation does not invalidate an agreed known date on another.

Preserve every source observation and its date in the migration evidence. Do not substitute an establishment's opening or closure date for a missing link date, or infer a membership period from it.

## Association type

`establishment_association_type` is a closed reference list with an integer key and a unique name, following the same pattern as `reorganisation_pattern`.

Business-friendly pattern:

```text
What kind of arrangement connects these establishments?
```

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `establishment_association_type_id` | Yes | Internal integer key. It is not a BAU LinkType code. |
| `name` | Yes | Unique business name for the kind of arrangement. |

| ID | Name | Meaning |
| --- | --- | --- |
| 1 | Sixth-form partnership | A sixth-form centre is associated with a participating school. |
| 2 | Children's centre association | Two establishments are connected by a children's centre association. |

## Source mapping

| BAU LinkType | Source observation | Association recorded |
| --- | --- | --- |
| `4` Sixth Form Centre Link | School → centre | Sixth-form partnership, with centre first and school second. |
| `5` Sixth Form Centre School | Centre → school | The same sixth-form partnership. A reciprocal `4` observation does not create another association. |
| `CC` Children's Centre Link | Establishment ↔ establishment | Undirected children's centre association, ordered by URN. |


## Examples

**Sleaford Joint Sixth Form**

132951 Sleaford Joint Sixth Form is the centre in three associations:

| Participating school | Association type | Recorded link date |
| --- | --- | --- |
| 136044 St George's Academy | Sixth-form partnership | 2 July 2010 |
| 137213 Carre's Grammar School | Sixth-form partnership | 10 August 2012 |
| 137667 Kesteven and Sleaford High School Selective Academy | Sixth-form partnership | 2 July 2018 |

Six reciprocal `4`/`5` observations become three associations. The dates record the source links; they do not establish when each school joined or left the arrangement.
