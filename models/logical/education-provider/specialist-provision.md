# Specialist provision

This document defines specialist provision, resourced provision and SEN unit measures.

The education provider's [SEN classifications](sen.md) are a separate direct
relationship. They do not identify which needs belong to a particular facility.

## Specialist Provision ERD

The specialist-provision branch is shown separately because it has its own internal structure and would make the main education provider ERD too dense.

```mermaid
erDiagram
    PROVIDER ||--o| SPECIALIST_PROVISION : "has"
    SPECIALIST_PROVISION }o--o| SPECIALIST_PROVISION_TYPE : "has type"
    SPECIALIST_PROVISION ||--o| RESOURCED_PROVISION : "has"
    SPECIALIST_PROVISION ||--o| SEN_UNIT_PROVISION : "has"

    PROVIDER {
        uuid provider_id PK
        numeric urn UK
        string name
    }

    SPECIALIST_PROVISION {
        uuid specialist_provision_id PK
        uuid provider_id FK, UK
        integer specialist_provision_type_id FK
    }

    SPECIALIST_PROVISION_TYPE {
        integer specialist_provision_type_id PK
        integer code UK
        string name
    }

    RESOURCED_PROVISION {
        uuid resourced_provision_id PK
        uuid specialist_provision_id FK, UK
        integer capacity
        integer pupil_count
    }

    SEN_UNIT_PROVISION {
        uuid sen_unit_provision_id PK
        uuid specialist_provision_id FK, UK
        integer capacity
        integer pupil_count
    }
```

## Specialist provision

`specialist_provision` is the education-provider-level container for specialist SEN
facilities and their measures.

Business-friendly pattern:

```text
Does this provider have specialist provision,
and if so which specialist facilities and measures apply?
```

- It is optional and at most one per education provider in this slice.
- The type classifier identifies resourced provision, SEN unit, or both.
- The detailed resourced and SEN-unit measures remain separate child concepts.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `specialist_provision_id` | Conditional | Technical key for the specialist-provision substructure. |
| `provider_id` | Yes | One-to-one owner relationship to `provider`. |
| `specialist_provision_type_id` | Conditional | Controlled value indicating resourced provision, SEN unit or both. |

## Specialist provision type

`specialist_provision_type` is controlled reference data for the kind of
specialist provision recorded.

Business-friendly pattern:

```text
Which specialist provision types are present at this provider?
```

- It classifies the specialist branch; it is not a substitute for the detailed measures.
- The value may indicate one provision type or both.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `specialist_provision_type_id` | Yes | Seeded integer reference-data identifier. |
| `name` | Yes | Human-readable specialist-provision-type label. |

## Resourced provision

`resourced_provision` records the designated capacity and pupil count for a
resourced provision facility.

Business-friendly pattern:

```text
How many designated places and pupils are in the resourced provision?
```

- It is separate from an SEN unit because the two are different operational concepts.
- A specialist provision branch may contain one resourced provision record.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `resourced_provision_id` | Yes | Technical key for the resourced-provision record. |
| `specialist_provision_id` | Yes | One-to-one owner relationship to `specialist_provision`. |
| `capacity` | Conditional | Designated places; non-negative integer. |
| `pupil_count` | Conditional | Pupils on roll; non-negative integer and no greater than capacity when both are present. |

## SEN unit provision

`sen_unit_provision` records the designated capacity and pupil count for a
separate SEN unit facility.

Business-friendly pattern:

```text
How many designated places and pupils are in the SEN unit?
```

- It is separate from resourced provision because it represents a distinct facility.
- A specialist provision branch may contain one SEN unit record.

| Column | Required | Meaning and rule |
| --- | --- | --- |
| `sen_unit_provision_id` | Yes | Technical key for the SEN-unit record. |
| `specialist_provision_id` | Yes | One-to-one owner relationship to `specialist_provision`. |
| `capacity` | Conditional | Designated places; non-negative integer. |
| `pupil_count` | Conditional | Pupils on roll; non-negative integer. |


### Specialist provision placement and measures

SEN unit and resourced provision facts sit below `SpecialistProvision`, not below `EducationAdmissionsAndProvision`. These are specialist facility facts about the education provider, not admissions-policy facts.

`SpecialistProvision` is the education-provider-level container for this branch of the model. It exists when the education provider has a recorded specialist SEN facility. The `SpecialistProvisionType` classifier records which kind of specialist provision is present:

- `Resourced provision`.
- `SEN unit`.
- `Resourced provision and SEN unit`.

`ResourcedProvision` and `SenUnitProvision` are modelled separately because they are not the same operational concept.

`ResourcedProvision` means the education provider has designated specialist resources for pupils with particular needs, usually within a mainstream setting. Pupils may access mainstream classes while receiving targeted specialist support. The model records the designated capacity and pupil count for that resourced provision.

`SenUnitProvision` means the education provider has a more distinct SEN unit provision, usually with dedicated places, staff or accommodation for pupils who need a more specialist setting. The model records the designated capacity and pupil count for that SEN unit provision.

An education provider can have one, the other, or both. The numeric measures are therefore separate child records because each provision type has its own capacity and pupil-count values.

```text
Provider
    -> SpecialistProvision
    -> SpecialistProvisionType
    -> ResourcedProvision
       - Capacity
       - PupilCount
    -> SenUnitProvision
       - Capacity
       - PupilCount
```


## E09 business fields and source mapping

E09 covers six business fields. The first five already existed in both models;
special classes completes the outstanding provision field:

1. Specialist provision type: BAU `typeOfReservedProvision_code`, mapped to
   resourced provision (1), SEN unit (2) or both (3).
2. Resourced provision capacity: `resourcedProvisionCapacity`.
3. Resourced provision pupil count: `resourcedProvisionOnRoll`.
4. SEN-unit capacity: `senUnitCapacity`.
5. SEN-unit pupil count: `senUnitOnRoll`.
6. Special classes: `specialClasses_code`, recorded as nullable
   `education_admissions_and_provision.has_special_classes`.

Special classes is an education-provision fact, separate from the specialist
facility type. BAU code 1 becomes true, 2 becomes false, and 0 (Not applicable),
9 (Unknown) or missing becomes null. False is a populated business value.
This follows the conceptual model's boolean special-class provision.

For example, the local BAU record for Netley Primary School & Centre for Autism
(100018) records both kinds of facility. Each has capacity 24 and pupil count
24; special classes is true. This school is the focused E09 migration sample.

The loader preserves known zero counts, leaves missing measures null and only
creates a measure child when at least one measure is recorded for that kind of
facility. Replaying a changed provision type clears obsolete current measure
blocks. The existing specialist parent identifier remains stable.
