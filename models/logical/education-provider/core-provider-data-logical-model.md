# Core Education Provider Data Logical Model

## Purpose

This is the first logical-model slice for the Education Provider Registry. It defines the minimum data needed to identify and describe an education provider for the anonymous Find and Share journeys.

The geographical LA reference is `local_authority_area`, the DfE LA-code area used in LAESTAB. Councils and maintenance responsibilities are separate concepts; this reference does not identify a school's operator or maintainer.



## Logical Model

The [SEN entities](sen.md) add a direct many-to-many education provider classification through `provider_sen`, separate from the specialist facility branch. For this slice, SEN `00` (Not Applicable) creates no association; archived SEN values are excluded and the target has no archive column.

The [inspection reference entities](inspection-reference.md) record a provider's current inspectorate, report URL and inspection visit dates. Each entry in the shared `inspectorate` reference list links to the Overseas or Independent context through `inspectorate_category_id` and the `inspectorate_category` reference list.

Optional references use null for Unknown, Not applicable and missing source values. These are not rows in the business reference lists. Null alone does not distinguish the reasons for absence; use the source or migration evidence when that distinction is needed. Meaningful values such as None, No boarders, No nursery classes and Not approved remain recorded values.

```mermaid
erDiagram
    PROVIDER }o--|| PROVIDER_TYPE : "has type"
    PROVIDER_TYPE }o--|| PROVIDER_TYPE_CATEGORY : "belongs to"
    PROVIDER_TYPE }o--o| ACADEMY_ROUTE : "has route"
    PROVIDER }o--o| EDUCATION_PHASE : "has phase"
    PROVIDER }o--o| FURTHER_EDUCATION_TYPE : "has further-education type"
    PROVIDER }o--o| SECTION_41_APPROVAL_STATUS : "has Section 41 status"
    PROVIDER }o--o| RELIGIOUS_CHARACTER : "has religious character"
    PROVIDER }o--o| RELIGIOUS_ETHOS : "has religious ethos"
    PROVIDER }o--o| DIOCESE : "has diocese"
    PROVIDER ||--o| EDUCATION_ADMISSIONS_AND_PROVISION : "has"
    PROVIDER ||--o| CAPACITY_AND_PUPIL_MEASURES : "has"
    PROVIDER ||--o| SPECIALIST_PROVISION : "has"
    PROVIDER ||--o{ PROVIDER_SEN : "records SEN"
    SEN ||--o{ PROVIDER_SEN : "classifies"
    PROVIDER ||--o| PROVIDER_CONTACT : "has contact"
    PROVIDER ||--o| PROVIDER_INSPECTION : "has inspection reference"
    PROVIDER_INSPECTION }o--o| INSPECTORATE : "names inspectorate"
    INSPECTORATE }o--|| INSPECTORATE_CATEGORY : "belongs to"
    PROVIDER ||--o| PROVIDER_LIFECYCLE : "has lifecycle"
    PROVIDER ||--o| PROVIDER_GEOGRAPHY : "has geography"
    PROVIDER_GEOGRAPHY }o--o| GOVERNMENT_OFFICE_REGION : "uses region"
    PROVIDER_LIFECYCLE }o--|| PROVIDER_STATUS : "has status"
    PROVIDER_LIFECYCLE }o--o| REASON_PROVIDER_OPENED : "has opening reason"
    PROVIDER_LIFECYCLE }o--o| REASON_PROVIDER_CLOSED : "has closing reason"
    EDUCATION_ADMISSIONS_AND_PROVISION }o--o| GENDER_OF_ENTRY_TYPE : "has gender of entry"
    EDUCATION_ADMISSIONS_AND_PROVISION }o--o| ADMISSIONS_POLICY : "has admissions policy"
    EDUCATION_ADMISSIONS_AND_PROVISION }o--o| BOARDING_PROVISION : "has boarding provision"
    EDUCATION_ADMISSIONS_AND_PROVISION }o--o| NURSERY_PROVISION : "has nursery provision"
    EDUCATION_ADMISSIONS_AND_PROVISION }o--o| SIXTH_FORM_PROVISION : "has sixth-form provision"
    EDUCATION_ADMISSIONS_AND_PROVISION ||--o| STATUTORY_AGE_RANGE : "has"

    PROVIDER {
        uuid provider_id PK
        numeric urn UK
        integer provider_number
        numeric ukprn
        string name
        string ofsted_link
        integer provider_type_id FK
        integer education_phase_id FK
        integer further_education_type_id FK
        integer section_41_approval_status_id FK
        integer religious_character_id FK
        integer religious_ethos_id FK
        integer diocese_id FK
    }

    PROVIDER_SEN {
        uuid provider_sen_id PK
        uuid provider_id FK
        integer sen_id FK
    }

    SEN {
        integer sen_id PK
        string code UK
        string name
    }

    FURTHER_EDUCATION_TYPE {
        integer further_education_type_id PK
        string code UK
        string name
    }

    SECTION_41_APPROVAL_STATUS {
        integer section_41_approval_status_id PK
        string code UK
        string name
    }

    RELIGIOUS_CHARACTER {
        integer religious_character_id PK
        string code UK
        string name
    }

    RELIGIOUS_ETHOS {
        integer religious_ethos_id PK
        string code UK
        string name
    }

    DIOCESE {
        integer diocese_id PK
        string code UK
        string name
    }

    PROVIDER_GEOGRAPHY {
        uuid provider_geography_id PK
        uuid provider_id FK, UK
        uuid local_authority_area_id FK
        uuid government_office_region_id FK
    }

    GOVERNMENT_OFFICE_REGION {
        uuid government_office_region_id PK
        string code UK
        string name
    }

    PROVIDER_TYPE {
        integer provider_type_id PK
        string code UK
        string name
        integer provider_type_category_id FK
        integer academy_route_id FK
    }

    PROVIDER_TYPE_CATEGORY {
        integer provider_type_category_id PK
        integer code
        string name UK
    }

    ACADEMY_ROUTE {
        integer academy_route_id PK
        string name UK
    }

    EDUCATION_PHASE {
        integer education_phase_id PK
        integer code
        string name
    }

    PROVIDER_CONTACT {
        uuid provider_contact_id PK
        uuid provider_id FK, UK
        string website
        string telephone_number
    }

    PROVIDER_LIFECYCLE {
        uuid provider_lifecycle_id PK
        uuid provider_id FK, UK
        integer provider_status_id FK
        date open_date
        date close_date
        integer reason_provider_opened_id FK
        integer reason_provider_closed_id FK
        date last_changed_date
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

    PROVIDER_STATUS {
        integer provider_status_id PK
        integer code UK
        string name
    }

    REASON_PROVIDER_OPENED {
        integer reason_provider_opened_id PK
        string code
        string name
    }

    REASON_PROVIDER_CLOSED {
        integer reason_provider_closed_id PK
        string code
        string name
    }

    GENDER_OF_ENTRY_TYPE {
        integer gender_of_entry_type_id PK
        integer code UK
        string name
    }

    ADMISSIONS_POLICY {
        integer admissions_policy_id PK
        integer code UK
        string name
    }

    BOARDING_PROVISION {
        integer boarding_provision_id PK
        integer code UK
        string name
    }

    NURSERY_PROVISION {
        integer nursery_provision_id PK
        integer code UK
        string name
    }

    SIXTH_FORM_PROVISION {
        integer sixth_form_provision_id PK
        integer code UK
        string name
    }

    EDUCATION_ADMISSIONS_AND_PROVISION {
        uuid education_admissions_and_provision_id PK
        uuid provider_id FK, UK
        integer gender_of_entry_type_id FK
        integer admissions_policy_id FK
        integer boarding_provision_id FK
        integer nursery_provision_id FK
        integer sixth_form_provision_id FK
        boolean has_special_classes
    }

    CAPACITY_AND_PUPIL_MEASURES {
        uuid capacity_and_pupil_measures_id PK
        uuid provider_id FK, UK
        integer school_capacity
        integer pupil_count
        integer free_school_meal_measure
        integer special_pupils_with_statement_or_ehc_plan
        integer special_pupils_without_statement_or_ehc_plan
        date special_pupil_census_date
        date census_date
    }

    SPECIALIST_PROVISION {
        uuid specialist_provision_id PK
        uuid provider_id FK, UK
    }

    STATUTORY_AGE_RANGE {
        uuid statutory_age_range_id PK
        uuid education_admissions_and_provision_id FK, UK
        integer lower_statutory_age
        integer upper_statutory_age
    }
```

## Model detail

Each education provider records one detailed administrative type, with its published DfE code. Category and academy route are obtained through that type; they are not stored on the education provider. The nine detailed academy types share the Academies category and use two routes where applicable. The eight converter and sponsor-led types require their specified route; Academy secure 16 to 19 and all non-academy types have no route. All types use the eleven BAU type-group categories, including Free Schools, Special schools and Local authority maintained schools.

Type and category keys are independent integer identities starting at 1. Category contains its internal ID, unique integer BAU code and unique name; route contains only its integer key and unique name. Conceptual academy types are projected from detailed type codes, independently of BAU category. The complete field definitions, nine academy mappings and applicability rules are in [Identity and classification](identity-and-classification.md#education-provider-type). The physical schema and migrations use the same structure.

The detailed entity definitions are split into focused documents:

- [Identity and classification](identity-and-classification.md)
- [Education provider geography](geography.md)
- [Education provision and measures](education-provision-and-measures.md)
- [Location, contact and sites](location-contact-and-sites.md)
- [Inspection reference](inspection-reference.md)
- [Specialist provision](specialist-provision.md)

The Mermaid ERD above remains the overview of the complete logical model. Read the linked document for the detailed entities, rules and BAU mappings in that branch.
