# Education provider groups

This document defines the logical model for legal entities, responsibilities and organisation groups associated with education providers in the Education Provider Registry. Source records and migration lineage are outside the target domain model.

## Education provider groups ERD

The groups branch is shown separately so that the main education provider ERD remains readable. The diagrams show parties, roles and responsibilities; trader and partner links; and organisation groups and group identifiers. A legal entity can hold dated education-provider-party roles and can have dated responsibilities for education providers. A person can hold a school-sponsor role and permitted responsibilities. A federation or children's-centre grouping is instead a named group of education providers; it is not a legal entity in this model.

Group and legal-entity address associations are defined separately in the [Group addresses logical model](group-addresses-logical-model.md).

The model contains:

- legal entities, their legal form, charity status and external identifiers;
- dated education-provider-party roles held by a legal entity or, for a school sponsor, a person;
- dated academy-trust classifications for legal entities;
- dated responsibilities held by a legal entity or person for an education provider;
- dated membership of federations and children's-centre organisation groups;
- Dated children's-centre lead periods, separate from membership; and
- The group UIDs and Group IDs that identify roles and organisation groups.

### Parties, roles and responsibilities

This diagram contains the legal party, its recognised roles, its trust classifications and its responsibilities for individual education providers.

```mermaid
erDiagram
    LEGAL_ENTITY }o--o| LEGAL_ENTITY_TYPE : "has type"
    LEGAL_ENTITY }o--o| CHARITY_STATUS : "has charity status"
    LEGAL_ENTITY ||--o{ ORGANISATION_IDENTIFIER : "identified by"
    ORGANISATION_IDENTIFIER }o--|| ORGANISATION_IDENTIFIER_TYPE : "has type"
    PROVIDER_PARTY_ROLE }o--o| LEGAL_ENTITY : "held by"
    PROVIDER_PARTY_ROLE }o--o| PERSON : "held by (sponsor only)"
    PROVIDER_PARTY_ROLE }o--|| PROVIDER_PARTY_ROLE_TYPE : "has type"
    LEGAL_ENTITY ||--o{ ACADEMY_TRUST_CLASSIFICATION : "has trust classification"
    ACADEMY_TRUST_CLASSIFICATION }o--|| ACADEMY_TRUST_TYPE : "has type"
    PROVIDER ||--o{ PROVIDER_RESPONSIBILITY : "is subject of"
    PROVIDER_RESPONSIBILITY }o--|| PROVIDER_RESPONSIBILITY_TYPE : "has type"
    PROVIDER_RESPONSIBILITY }o--o| ACADEMY_TRUST_TYPE : "was trust type"
    PROVIDER_RESPONSIBILITY }o--o| LEGAL_ENTITY : "held by"
    PROVIDER_RESPONSIBILITY }o--o| PERSON : "held by"
    PROVIDER {
        uuid provider_id PK
        numeric urn UK
        string name
    }
    LEGAL_ENTITY {
        uuid legal_entity_id PK
        string name
        integer legal_entity_type_id FK
        integer charity_status_id FK
        date incorporation_date
        date dissolution_date
    }
    LEGAL_ENTITY_TYPE {
        integer legal_entity_type_id PK
        string name UK
    }
    CHARITY_STATUS {
        integer charity_status_id PK
        string name UK
    }
    ORGANISATION_IDENTIFIER {
        uuid organisation_identifier_id PK
        uuid legal_entity_id FK
        integer organisation_identifier_type_id FK
        string value
        boolean is_current
    }
    ORGANISATION_IDENTIFIER_TYPE {
        integer organisation_identifier_type_id PK
        string name UK
    }
    PROVIDER_PARTY_ROLE {
        uuid provider_party_role_id PK
        integer provider_party_role_type_id FK
        uuid legal_entity_id FK
        uuid person_id FK
        date start_date
        date end_date
    }
    PROVIDER_PARTY_ROLE_TYPE {
        integer provider_party_role_type_id PK
        string name UK
    }
    ACADEMY_TRUST_CLASSIFICATION {
        uuid academy_trust_classification_id PK
        uuid legal_entity_id FK
        integer academy_trust_type_id FK
        date start_date
        date end_date
        boolean is_current
    }
    ACADEMY_TRUST_TYPE {
        integer academy_trust_type_id PK
        string name UK
    }
    PROVIDER_RESPONSIBILITY {
        uuid provider_responsibility_id PK
        uuid provider_id FK
        integer responsibility_type_id FK
        uuid legal_entity_id FK
        uuid person_id FK
        integer academy_trust_type_id FK
        date start_date
        date end_date
        string end_date_basis
        date first_observed_date
        boolean is_current
    }
    PROVIDER_RESPONSIBILITY_TYPE {
        integer responsibility_type_id PK
        string name UK
    }
    PERSON {
        uuid person_id PK
    }
```

#### Why roles and responsibilities are separate

A role records the capacity in which a party is recognised across the education system. A responsibility records what that party does for one particular education provider. They are separate business facts with independent dates and different cardinality:

- One party can hold more than one role at the same time.
- One role can support responsibilities for many education providers.
- Responsibilities can start and end without changing the party's role.
- Ending one responsibility does not mean that the party has stopped holding the role.

##### Can a role be inferred from a responsibility?

Only partially. A responsibility can imply that a compatible party role must exist, but it cannot reliably determine the role's complete lifecycle. The responsibility is therefore useful validation evidence, not a replacement for the role record.

| Responsibility type | Implied role |
| --- | --- |
| `run_by_academy_trust` | Academy trust |
| `sponsored_by` | School sponsor |
| `supported_by_foundation_trust` | Foundation trust |
| `proprietor` | No corresponding party role in this model |

The role remains separately represented because it can start before the party becomes responsible for its first education provider, continue after its last responsibility ends, or exist while the party has no current education provider responsibilities. Group identifiers belong to the role. An umbrella-trust role has no education provider responsibility from which it could be inferred.

Taking the earliest and latest responsibility dates would only estimate the role period and could conceal gaps or missing data. For example, Northbridge Learning Limited can remain a school sponsor while it has no sponsor responsibility between Birch Academy and Dene Free School. The school-sponsor role remains one continuous record; the two education provider responsibilities remain separate records.

The following hypothetical scenario illustrates the distinction across all three tables. Northbridge Learning Limited becomes an academy trust in 2011 and remains one until 2030. The legal entity is classified as a SAT until 2016 and then as a MAT until 2030. The MAT classification begins while only Alder Academy is represented in the responsibility data; Cedar Academy joins in 2018. Northbridge is also recognised as a school sponsor between 2014 and 2026. During those role periods it runs two academies and sponsors two education providers, each for its own period.

The shared event sequence is:

| Date | Event | Table consequence |
| --- | --- | --- |
| 2011-01-01 | Northbridge becomes an academy trust and is classified as a SAT. | One academy-trust `provider_party_role` row and one legal-entity `academy_trust_classification` row start. |
| 2012-09-01 | Northbridge starts running Alder Academy. | One `provider_responsibility` row starts. |
| 2014-09-01 | Northbridge becomes a recognised school sponsor. | A second `provider_party_role` row starts. |
| 2015-09-01 | Northbridge starts sponsoring Birch Academy. | A second responsibility row starts. |
| 2016-09-01 | Northbridge changes from SAT to MAT. | The SAT classification row ends and a MAT classification row starts. The source relationship for Alder is now recorded as MAT, so its SAT responsibility row ends and a MAT responsibility row starts. |
| 2018-09-01 | Northbridge starts running Cedar Academy. | A third responsibility row starts while the MAT classification is in effect. |
| 2021-09-01 | Northbridge stops sponsoring Birch Academy. | The Birch responsibility row ends; the school-sponsor role continues. |
| 2022-01-01 | Northbridge stops running Alder Academy. | The Alder responsibility row ends; the academy-trust role and MAT classification continue. |
| 2022-09-01 | Northbridge starts sponsoring Dene Free School. | A fourth responsibility row starts. |
| 2026-09-01 | Northbridge stops being a school sponsor and stops sponsoring Dene Free School. | The school-sponsor role and Dene responsibility row end. |
| 2028-09-01 | Northbridge stops running Cedar Academy. | The Cedar responsibility row ends; the academy-trust role and MAT classification continue. |
| 2030-01-01 | Northbridge stops being an academy trust. | The academy-trust role and MAT classification row end. |

The three timelines can therefore be read together as follows:

```text
2011       2012       2014       2015       2016       2018       2021       2022       2026       2028       2030
|----------|----------|----------|----------|----------|----------|----------|----------|----------|----------|

Academy-trust role
|=============================================================================================================|

SAT classification
|==============================|
MAT classification
                              |================================================================================|

School-sponsor role
                       |====================================================================|

Runs Alder Academy
       |===============================================================|
Runs Cedar Academy
                                  |==========================================================================|
Sponsors Birch Academy
                                  |==========================================|
Sponsors Dene Free School
                                                                     |====================================|
```

The rows represented by this consolidated example are two role rows, two academy-trust classification rows and five education-provider-responsibility rows. The timelines share the same party, but they describe different facts: the role tables describe Northbridge's recognised capacities, the classification table describes the legal entity's SAT or MAT status, and the responsibility table describes its dated relationships with named education providers.

##### Education provider party role timeline

This timeline answers: "In what capacity was Northbridge Learning Limited recognised, and when?"

```text
2011-01-01          2014-09-01                         2026-09-01      2030-01-01
|-------------------|----------------------------------|---------------|

Academy-trust role
|======================================================================|
2011-01-01                                                          2030-01-01

School-sponsor role
                    |==================================|
                    2014-09-01                    2026-09-01
```

Each continuous role period becomes one row in `provider_party_role`:

| Row | Party | Role type | Start date | End date |
| --- | --- | --- | --- | --- |
| R1 | Northbridge Learning Limited | Academy trust | 2011-01-01 | 2030-01-01 |
| R2 | Northbridge Learning Limited | School sponsor | 2014-09-01 | 2026-09-01 |

There are two rows because Northbridge holds two different recognised roles. Neither row names an education provider. If Northbridge's academy-trust role ended and later restarted, the restarted period would require another row.

##### Academy trust classification timeline

This timeline answers: "How was Northbridge Learning Limited classified as an academy trust over time?" Northbridge is classified as a SAT when it first becomes an academy trust. On 1 September 2016 it becomes a MAT, even though it has only one academy at that point. Cedar Academy joins its responsibilities later, in 2018. The classification records the legal entity's SAT or MAT status; it is not calculated from the number of responsibility rows.

```text
2011-01-01          2016-09-01                                      2030-01-01
|-------------------|--------------------------------------------------|

Academy-trust role
|==================================================================|

SAT classification
|===================|
2011-01-01          2016-09-01

MAT classification
                    |=============================================|
                    2016-09-01                              2030-01-01
```

The classification timeline becomes two rows in `academy_trust_classification`, both linked to Northbridge Learning Limited:

| Row | Legal entity | Academy-trust type | Start date | End date | `is_current` at 2025-01-01 |
| --- | --- | --- | --- | --- | --- |
| C1 | Northbridge Learning Limited | SAT | 2011-01-01 | 2016-09-01 | False |
| C2 | Northbridge Learning Limited | MAT | 2016-09-01 | 2030-01-01 | True |

The SAT row ends on the first day the MAT row applies. The legal entity and its academy-trust role remain the same, so the classification change does not create a second `legal_entity` row or a second `provider_party_role` row. It is also valid for the MAT period to begin while only Alder Academy is represented in the responsibility data; the MAT classification is a recorded business classification, not an academy count calculation.

##### Education provider responsibility timeline

This timeline answers: "Which education provider was Northbridge Learning Limited responsible for, in what way, and when?"

```text
2011-01-01          2015-09-01      2018-09-01      2022-09-01      2030-01-01
|-------------------|---------------|---------------|---------------|

Runs Alder Academy
     |====================================|
     2012-09-01                      2022-01-01

Sponsors Birch Academy
                    |=======================|
                    2015-09-01         2021-09-01

Runs Cedar Academy
                               |===================================|
                               2018-09-01                     2028-09-01

Sponsors Dene Free School
                                                   |===============|
                                                   2022-09-01 2026-09-01
```

Each education-provider-specific period becomes one row in `provider_responsibility`. A run-by relationship is split when its recorded trust type changes.

For the same legal entity, a SAT responsibility and a MAT responsibility are separate education-provider-specific records. The entity's SAT and MAT classifications are two further records. Each of these four periods has independent start and end dates. Responsibility dates describe the relationship with an education provider; classification dates describe the legal entity's status. Dates may coincide when independently evidenced, as in this example, but are not automatically copied between the two timelines. An unknown boundary remains null. Independently evidenced overlapping periods must agree on the trust type; a contradiction is reported for resolution.

| Row | Party | Education provider | Responsibility type | Academy-trust type | Start date | End date | `is_current` at 2025-01-01 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| E1 | Northbridge Learning Limited | Alder Academy | `run_by_academy_trust` | SAT | 2012-09-01 | 2016-09-01 | False |
| E2 | Northbridge Learning Limited | Alder Academy | `run_by_academy_trust` | MAT | 2016-09-01 | 2022-01-01 | False |
| E3 | Northbridge Learning Limited | Birch Academy | `sponsored_by` | Null | 2015-09-01 | 2021-09-01 | False |
| E4 | Northbridge Learning Limited | Cedar Academy | `run_by_academy_trust` | MAT | 2018-09-01 | 2028-09-01 | True |
| E5 | Northbridge Learning Limited | Dene Free School | `sponsored_by` | Null | 2022-09-01 | 2026-09-01 | True |

The five responsibility rows overlap in different combinations, but they do not create extra role rows. Alder and Cedar are covered by the academy-trust role; Birch and Dene are covered by the school-sponsor role. The responsibility boundaries remain independent: Northbridge stops running Alder in 2022 but continues to hold its academy-trust role and continues running Cedar. It also stops sponsoring Birch before it starts sponsoring Dene, without ending and recreating its school-sponsor role.

This separation prevents the model from confusing "Northbridge is an academy trust" with "Northbridge runs Alder Academy". The first statement is a party-level role; the second is a dated relationship with a particular education provider.

#### Education provider

`provider` is the registered education provider that is run, sponsored, supported or owned by another party, or that belongs to an organisation group. It remains a distinct business object with its own URN and name.

This diagram shows the education provider only as the subject of a responsibility. Its full definition belongs to the core education provider model. For example, Manchester Creative and Media Academy is the education provider with URN `135905`; it is separate from MARCH 2016 LIMITED, the legal entity that operated it.

#### Legal entity

`legal_entity` identifies an organisation that is not an education provider. It represents academy trusts, sponsoring bodies, foundation trusts, umbrella trusts and proprietor bodies.

- One row represents one real-world legal entity. A SAT record, a MAT record and a sponsor record can resolve to the same row.
- An education provider remains an `provider`; the wider organisation concept is a union view, not a shared target table.
- Academy-trust type is not a legal-entity type.
- The current name is held here. Name history is not represented.

| Attribute | Required | Rule |
| --- | --- | --- |
| `legal_entity_id` | Yes | Generated opaque target identifier. |
| `name` | Yes | Current name; for a company, its registered name. |
| `legal_entity_type_id` | No | Controlled type where known. |
| `charity_status_id` | No | Registered, exempt, excepted or not a charity; null when unknown. |
| `incorporation_date` | No | Date of incorporation where incorporated. |
| `dissolution_date` | No | Date of dissolution where known from an authoritative register. |

The `legal_entity_type` vocabulary is: charitable company limited by guarantee; company limited by guarantee; private limited company; public limited company; limited liability partnership; charitable incorporated organisation; body incorporated by Royal Charter; unincorporated charitable trust; public body; overseas entity; sole trader; and traditional partnership.

Councils are legal entities of type Public body (9). Their effective links to DfE LA-code areas are defined by `local_authority_area_council_period` in the [geography model](geography.md). The same council can cover several area codes; changing the council for one area does not create a new area. A referenced council's type cannot be changed to a different or unknown form.

For example, MARCH 2016 LIMITED is represented once as a legal entity, regardless of the roles it has held or the education providers for which it has been responsible.

#### Legal entity type

`legal_entity_type` describes the legal form under which a legal entity exists. It answers the business question "what kind of organisation is this in law?", rather than "what does it do in education?"

For example, an academy trust may be a charitable company limited by guarantee. "Academy trust" is its education role, while "charitable company limited by guarantee" is its legal-entity type. Keeping these concepts separate allows the same legal form to be used by organisations with different education roles.

| Attribute | Required | Rule |
| --- | --- | --- |
| `legal_entity_type_id` | Yes | Stable reference to the controlled legal-form value. |
| `name` | Yes | Unique business-friendly name of the legal form. |

#### Charity status

`charity_status` records whether and how a legal entity is recognised as charitable. This is separate from legal form because organisations with the same legal form can have different charity statuses.

Examples include registered charity, exempt charity, excepted charity and not a charity. A null value on `legal_entity` means that the status is not known; it does not mean that the organisation is not charitable.

| Attribute | Required | Rule |
| --- | --- | --- |
| `charity_status_id` | Yes | Stable reference to the controlled charity-status value. |
| `name` | Yes | Unique business-friendly name of the charity status. |

#### Organisation identifier

`organisation_identifier` holds an identifier issued by an external authority for a legal entity.

- Identifier types are Companies House number, UKPRN and Charity Commission number.
- A legal entity can have several values of one type over time, but only one current value of a type.
- A current value is unique within its identifier type. A replaced value cannot be current for another legal entity.
- Each type/value pair has one retained ownership record, whether current or replaced. Its owner, type and value are not reassigned or overwritten. Replacement retires the old row using `is_current = false` and creates a new row for the new value; it does not delete the old ownership record. Corrections to recorded identity require a controlled administrative process rather than ordinary reassignment.
- Values are stored as text so leading zeroes are retained.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_identifier_id` | Yes | Generated opaque target identifier. |
| `legal_entity_id` | Yes | The owning legal entity. |
| `organisation_identifier_type_id` | Yes | Controlled identifier type. |
| `value` | Yes | Identifier as issued. |
| `is_current` | Yes | False when a value has been replaced. |

For example, MARCH 2016 LIMITED has Companies House number `06888873`. The identifier belongs to the legal entity, not to Manchester Creative and Media Academy and not to the entity's academy-trust role.

#### Organisation identifier type

`organisation_identifier_type` defines the external identifier schemes that can identify a legal entity. The current types are Companies House number, UKPRN and Charity Commission number.

The type gives meaning to the stored value. For example, `06888873` is meaningful as a Companies House number, while a UKPRN belongs to a different numbering scheme and issuing authority.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_identifier_type_id` | Yes | Stable reference to the identifier scheme. |
| `name` | Yes | Unique name of the identifier scheme. |

#### Education provider party role

`provider_party_role` records that a legal entity or person held a recognised role in relation to education providers for one continuous period.

- The role types are academy trust, foundation trust, umbrella trust and school sponsor.
- Every role has exactly one holder. Exactly one of `legal_entity_id` and `person_id` is set.
- A person can hold only a school-sponsor role.
- A party can hold the same role type more than once, but each row represents one continuous period. If a role ends and later starts again, the later period is a new row.
- Periods for the same party and role type cannot overlap. A gap between periods is allowed.
- Role assignability and role-retirement dates are not represented.

| Attribute | Required | Rule |
| --- | --- | --- |
| `provider_party_role_id` | Yes | Generated opaque target identifier. |
| `provider_party_role_type_id` | Yes | Academy trust, foundation trust, umbrella trust or school sponsor. |
| `legal_entity_id` | Conditional | The legal entity holding the role. |
| `person_id` | Conditional | The person holding the role; permitted only for school sponsor. |
| `start_date` | No | First date on which the role applies; null means unknown. |
| `end_date` | No | First date on which the role no longer applies. |

The school-sponsor role means that DfE recognises the party as a school sponsor. It does not, by itself, assert formal approval, sponsorship of a particular education provider or governance rights over an academy trust. Sponsorship of a particular education provider is recorded separately as an `provider_responsibility`. Formal approval and trust-level governance rights are outside this model.

For example, MARCH 2016 LIMITED held an academy-trust role. That role describes its recognised function in the education system; the separate responsibility record says that it ran Manchester Creative and Media Academy.

#### Education provider party role type

`provider_party_role_type` defines the recognised roles a legal entity or, where permitted, a person can hold in relation to education providers. The controlled values are academy trust, foundation trust, umbrella trust and school sponsor.

The type describes a party's general capacity. It does not identify a particular education provider. For example, being recognised as a school sponsor is a role; sponsoring a named academy is a separate responsibility.

| Attribute | Required | Rule |
| --- | --- | --- |
| `provider_party_role_type_id` | Yes | Stable reference to the role type. |
| `name` | Yes | Unique business-friendly name of the role type. |

#### Academy trust classification

`academy_trust_classification` records the SAT, MAT or secure-SAT status held by a legal entity for a period.

- The types are single-academy trust, multi-academy trust and secure single-academy trust.
- Classifications exist only for legal entities acting as academy trusts. Every such legal entity has at least one classification.
- Classification periods for one legal entity cannot overlap.
- A SAT-to-MAT change creates two classification periods for one legal entity. It does not create a second legal-entity record.
- The classification is recorded, not derived from the number of academies.

| Attribute | Required | Rule |
| --- | --- | --- |
| `academy_trust_classification_id` | Yes | Generated opaque target identifier. |
| `legal_entity_id` | Yes | The legal entity whose academy-trust status is being classified. |
| `academy_trust_type_id` | Yes | Single-academy trust, multi-academy trust or secure single-academy trust. |
| `start_date` | No | First date on which the classification applies; null means unknown. |
| `end_date` | No | First date on which the classification no longer applies. |
| `is_current` | Yes | Whether the classification is currently asserted. This is not derived from dates. |

##### Date semantics

The two records represent separate lifecycle facts:

| Record | Meaning | What causes a new period? |
| --- | --- | --- |
| `provider_party_role` | When did this party hold a recognised academy-trust role? | The academy-trust role ends, or it ends and later restarts. |
| `academy_trust_classification` | When was this legal entity a SAT, MAT or secure SAT? | The recorded academy-trust type changes. |

The classification is a legal-entity status, rather than a second legal entity or a party role. Neither classification period says when the trust ran a particular academy; that period belongs to `provider_responsibility`.

The dates follow these rules:

- A classification cannot exist without its legal entity.
- Classification periods for the same legal entity do not overlap.
- Successive classifications can meet on the same date because periods are half open: the earlier classification ends on the first day the later classification applies.
- Ending a classification does not end the legal entity or its academy-trust role when another classification starts immediately.
- Null dates mean that the classification boundary is unknown.
- At most one classification for a legal entity is current. Current academy responsibilities held by the same legal entity must agree on their recorded SAT, MAT or secure-SAT type. That shared value identifies the matching classification as current, even where the classification dates are unknown.

#### Academy trust type

`academy_trust_type` defines the classifications that can apply to an academy-trust legal entity. The values are single-academy trust, multi-academy trust and secure single-academy trust.

This reference data supports changes over time without changing the identity of the legal entity. For example, a trust can move from a single-academy-trust classification to a multi-academy-trust classification while retaining one continuous academy-trust role.

| Attribute | Required | Rule |
| --- | --- | --- |
| `academy_trust_type_id` | Yes | Stable reference to the academy-trust classification. |
| `name` | Yes | Unique business-friendly name of the classification. |

#### Education provider responsibility

`provider_responsibility` records that a party runs, sponsors, supports or maintains an education provider, or is its proprietor, for a period.

There is one row per party, education provider, responsibility type and period. Exactly one of `legal_entity_id` and `person_id` is set. A person can hold only a sponsor responsibility. A proprietor is a legal entity; a reviewed individual proprietor uses a sole-trader representation with an optional known-person link.

For a `run_by_academy_trust` responsibility, `academy_trust_type_id` records whether the source relationship is SAT, MAT or secure SAT. It is null for every other responsibility type. This is an education-provider-specific fact: it says how the legal entity was recorded while responsible for that education provider. It does not replace the separately dated legal-entity status in `academy_trust_classification`.

A change in the recorded trust type creates a separate responsibility period even when the legal entity and its academy-trust role remain the same. The SAT and MAT responsibility periods and the SAT and MAT classification periods are four independently dated records. A classification transition does not, by itself, establish the end date of an education provider responsibility. An archived responsibility can have an unknown end date and `is_current = false`; null does not mean that it continues indefinitely.

For trust and sponsor links, `is_current` follows the source link's current or archived state. For automatically derived maintenance, it requires an open eligible English school and a council period current at the source observation date. It is not a generic calculation from nullable dates.

| Attribute | Required | Rule |
| --- | --- | --- |
| `provider_responsibility_id` | Yes | Generated opaque target identifier. |
| `provider_id` | Yes | The existing education provider. |
| `responsibility_type_id` | Yes | Controlled responsibility type. |
| `legal_entity_id` | Conditional | Responsible legal entity. |
| `person_id` | Conditional | Responsible person, where permitted. |
| `academy_trust_type_id` | Conditional | SAT, MAT or secure SAT for `run_by_academy_trust`; null for every other responsibility type. |
| `start_date` | No | First date on which the responsibility applies; null means unknown. |
| `end_date` | No | First date on which it no longer applies. |
| `end_date_basis` | No | `evidenced` or `inferred`, where supported. It is null when the end is unknown. A basis is recorded only when supported by evidence. |
| `first_observed_date` | No | Earliest source observation supporting the assertion. It can be later than a reconstructed historical end. It is not the business start or load date. |
| `is_current` | Yes | Whether this relationship is current under its source or derivation rule. |

| Responsibility type | Meaning |
| --- | --- |
| `run_by_academy_trust` | The academy trust runs the academy or free school and is accountable for it. |
| `sponsored_by` | The legal entity or person recorded as the education provider's sponsor. |
| `supported_by_foundation_trust` | The foundation trust that supports a foundation school. |
| `proprietor` | The legal entity responsible for managing an independent school, non-maintained special school or city technology college. This does not model ownership of premises or a proprietor company. |
| `maintained_by_local_authority` | The council maintaining an eligible English school. It does not imply that the council holds every employer, admissions or premises responsibility. |

Maintenance has responsibility type 5. Its holder must be a Public body council with at least one area period. At most one maintenance period per school is current; fully dated maintenance periods cannot overlap. A council holding maintenance must retain at least one council-area link, including when a link is replaced within a transaction.

Automatic derivation covers Community school, Community special school, Foundation special school, Voluntary aided school, Voluntary controlled school, Foundation school, Pupil referral unit and Maintained nursery school. It uses the observed LA code only. We do not infer earlier school membership of another area from that current code. Welsh-coded schools receive no automatic maintenance, including those with English maintained-school types.

The start is the later supported school opening and council-area effective start. Unknown boundaries remain null; formation is a boundary check, never a substitute effective date. The end is the earlier supported closure and council-area end. A closure-derived end is inferred; an effective transfer end is evidenced. Tied sources are both retained. Closed schools keep supported historical maintenance, including after a later type change.

Reviewed council reorganisations record the effective successor periods and education-provider-to-area allocations. They preserve earlier responsibilities and their observation evidence. Accepted event periods govern geography and maintenance when ordinary source observations are replayed. Contradictory boundaries and conflicting newer observations require explicit review.

For example, the `run_by_academy_trust` responsibility links MARCH 2016 LIMITED to Manchester Creative and Media Academy for the period in which that company operated the academy. The row also records SAT or MAT where the source group type supplies it, and whether that relationship is current.

#### Education provider responsibility type

`provider_responsibility_type` defines the kinds of responsibility that a party can have for a specific education provider. The controlled values are `run_by_academy_trust`, `sponsored_by`, `supported_by_foundation_trust`, `proprietor` and `maintained_by_local_authority`.

The type makes the relationship explicit. The same legal entity can have different responsibilities for different education providers, or even several distinct responsibilities across its wider portfolio. For example, Outwood Grange Academies Trust can run academies, sponsor education providers and act as the proprietor of an independent school.

| Attribute | Required | Rule |
| --- | --- | --- |
| `responsibility_type_id` | Yes | Stable reference to the responsibility type. |
| `name` | Yes | Unique business-friendly name of the responsibility type. |

#### Person

`person` represents an individual who can hold a permitted role or responsibility. The full person record belongs to the people model; this diagram includes only its identifier so that relationships can refer to it without duplicating personal data.

A person can hold a school-sponsor role and a sponsor responsibility. A person cannot hold an academy-trust, foundation-trust or umbrella-trust role, or hold a proprietor responsibility directly.

### Reported proprietor names

`provider_proprietor_reference` preserves names reported by BAU `EstablishmentProprietors` for a provider when a reviewed proprietor responsibility has not been resolved. It holds a UUID `provider_proprietor_reference_id`, required `provider_id`, unique text `source_record_key` (the BAU row ID), required `name`, and required `source_observed_date`. A provider can have multiple reported proprietor names. Replay resolves by source row key and preserves the reference ID; source removals clear the corresponding reference.

This is a reported-name reference, not a resolved legal entity, legal form, individual identity or dated proprietor responsibility. Blank and obfuscated names are excluded. The model validation app prefers an existing current proprietor responsibility; otherwise it displays the reported names. Legal entities and reviewed proprietor responsibilities continue to follow the identity rules above.

### Sole traders and partnership members

The model has two optional relationships for traders and partners. `legal_entity_sole_trader` links a Sole trader (type 11) to one known person; its `person_id` is unique, so the same individual cannot acquire another trading identity through this link. No subtype row exists when the person is unknown. `legal_entity_partner` records dated membership of a Traditional partnership (type 12), targeting exactly one person or eligible incorporated body. Current memberships are unique per partnership and endpoint, including unknown dates. Fully known periods for the same endpoint cannot overlap. Person and body endpoints remain different even if their UUID values coincide.

```mermaid
erDiagram
    LEGAL_ENTITY ||--o| LEGAL_ENTITY_SOLE_TRADER : "known trader"
    PERSON ||--o| LEGAL_ENTITY_SOLE_TRADER : "individual"
    LEGAL_ENTITY ||--o{ LEGAL_ENTITY_PARTNER : "traditional partnership"
    LEGAL_ENTITY o|--o{ LEGAL_ENTITY_PARTNER : "eligible body partner"
    PERSON o|--o{ LEGAL_ENTITY_PARTNER : "person partner"
    LEGAL_ENTITY_SOLE_TRADER {
        uuid legal_entity_id PK,FK
        uuid person_id FK,UK
    }
    LEGAL_ENTITY_PARTNER {
        uuid legal_entity_partner_id PK
        uuid partnership_legal_entity_id FK
        uuid partner_legal_entity_id FK
        uuid partner_person_id FK
        date start_date
        date end_date
        boolean is_current
    }
```

Eligible partner bodies have legal forms 1 to 7. Sole-trader representations, ordinary partnerships, unincorporated trusts, public bodies, overseas forms and unknown forms are not eligible body endpoints. An LLP (type 5) can be a partner body but cannot be the parent whose members are described. An unincorporated charitable trust (type 8) is a legal entity; trustee relationships are outside this model. These legal-form rules apply to all these relationships, including a change to an unknown legal form. The database schema doesn't enforce them; we'll check them in validation or in the application. Fewer than two distinct current partners is a warning rather than a constraint.

Individual proprietors are represented by sole-trader legal entities, using the evidenced trading name or otherwise the personal name. Reviewed classification, identity and name selection are separate assertions. The proprietor holds responsibilities and reviewed addresses without requiring an anonymous person record. Trader and partner person links refer only to known individuals. A change of partners creates a new proprietor identity only when the regulatory change is treated as a change of proprietor.

### Organisation groups and group identifiers

This diagram contains federations and children's-centre groups, their education provider memberships, children's-centre lead periods and identifiers issued for role or organisation-group records. `PROVIDER_PARTY_ROLE` is shown as the endpoint for role identifiers; its attributes are defined in the first diagram.

```mermaid
erDiagram
    PROVIDER_PARTY_ROLE ||--o{ GROUP_IDENTIFIER : "identified by"
    ORGANISATION_GROUP ||--o{ GROUP_IDENTIFIER : "identified by"
    GROUP_IDENTIFIER }o--|| GROUP_IDENTIFIER_TYPE : "has type"
    GROUP_IDENTIFIER }o--|| GROUP_IDENTIFIER_ISSUER : "issued by"
    ORGANISATION_GROUP }o--|| ORGANISATION_GROUP_TYPE : "has type"
    ORGANISATION_GROUP }o--o| LOCAL_AUTHORITY_AREA : "records LA-code area"
    ORGANISATION_GROUP ||--o{ ORGANISATION_GROUP_MEMBER : "has"
    PROVIDER ||--o{ ORGANISATION_GROUP_MEMBER : "is"
    ORGANISATION_GROUP_MEMBER ||--o{ ORGANISATION_GROUP_MEMBER_LEAD_PERIOD : "has lead periods"

    PROVIDER_PARTY_ROLE {
        uuid provider_party_role_id PK
    }
    ORGANISATION_GROUP {
        uuid organisation_group_id PK
        string name
        integer organisation_group_type_id FK
        uuid local_authority_area_id FK
        date open_date
        date close_date
    }
    ORGANISATION_GROUP_TYPE {
        integer organisation_group_type_id PK
        string name UK
    }
    ORGANISATION_GROUP_MEMBER {
        uuid organisation_group_member_id PK
        uuid organisation_group_id FK
        uuid provider_id FK
        date joined_date
        date left_date
    }
    ORGANISATION_GROUP_MEMBER_LEAD_PERIOD {
        uuid organisation_group_member_lead_period_id PK
        uuid organisation_group_member_id FK
        date start_date
        date end_date
        boolean is_current
    }
    GROUP_IDENTIFIER {
        uuid group_identifier_id PK
        uuid provider_party_role_id FK
        uuid organisation_group_id FK
        integer group_identifier_type_id FK
        integer group_identifier_issuer_id FK
        string value
        boolean is_current
    }
    GROUP_IDENTIFIER_TYPE {
        integer group_identifier_type_id PK
        string name UK
    }
    GROUP_IDENTIFIER_ISSUER {
        integer group_identifier_issuer_id PK
        string name UK
    }
    PROVIDER {
        uuid provider_id PK
        numeric urn UK
        string name
    }
    LOCAL_AUTHORITY_AREA {
        uuid local_authority_area_id PK
        integer code UK
        string name
    }
```

#### Education provider party role

`provider_party_role` is described beneath the first ERD. In this diagram it is an identifier owner: a GIAS group UID or Group ID can identify a particular role held by a party.

For example, Outwood Grange Academies Trust has separate academy-trust and school-sponsor roles. Each role has its own GIAS group identifiers even though both roles are held by the same legal entity.

#### Organisation group

`organisation_group` is a named group of education providers with its own lifecycle but no legal identity.

- It is used only for federations, children's-centre groups and children's-centre collaborations.
- It is not a legal entity and has neither a legal-entity type nor organisation identifiers. Its group UID, and any Group ID, are held in `group_identifier`.
- Children's-centre groups and collaborations are coordinated by a local authority; federations are not.
- Status is derived from dates.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_group_id` | Yes | Generated opaque target identifier. |
| `name` | Yes | Current name. |
| `organisation_group_type_id` | Yes | Federation, children's-centre group or children's-centre collaboration. |
| `local_authority_area_id` | Conditional | Required for children's-centre types and absent for federations. |
| `open_date` | No | First date on which the group existed, where known. |
| `close_date` | No | First date on which the group no longer existed, where known. |

For example, a federation is represented as an organisation group because it groups schools for governance purposes but is not itself a company, charity or other legal entity.

#### Organisation group type

`organisation_group_type` defines the kinds of non-legal grouping represented by `organisation_group`. The controlled values are federation, children's-centre group and children's-centre collaboration.

The type determines which business rules apply. For example, a federation must have maintained-school members, while a children's-centre group is coordinated by a local authority and can identify a lead centre.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_group_type_id` | Yes | Stable reference to the organisation-group type. |
| `name` | Yes | Unique business-friendly name of the group type. |

#### Organisation group member

`organisation_group_member` records that an education provider belongs to an organisation group for a period.

Only education providers can be group members.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_group_member_id` | Yes | Generated opaque target identifier. |
| `organisation_group_id` | Yes | The organisation group. |
| `provider_id` | Yes | The member education provider. |
| `joined_date` | No | First date on which membership applies; null means unknown. |
| `left_date` | No | First date on which membership no longer applies. |

For example, two maintained schools in a federation each have their own education provider record and URN. Their membership rows link both education providers to the same federation and retain the dates on which each membership applied.

#### Organisation group member lead period

`organisation_group_member_lead_period` records one continuous spell during which a member is designated as its group's lead. It belongs to the membership, not directly to the education provider, and does not create a legal entity or education provider responsibility. Lead designation applies only to children's-centre groups.

| Attribute | Required | Rule |
| --- | --- | --- |
| `organisation_group_member_lead_period_id` | Yes | Generated opaque identifier for this spell as lead. |
| `organisation_group_member_id` | Yes | The membership to which this designation applies. The group is determined by that membership. |
| `start_date` | No | First day the member was lead; null means unknown. This is independent of the membership joined date. |
| `end_date` | No | First day the member was no longer lead; null means unknown, not proof of an indefinite designation. |
| `is_current` | Yes | Explicit current-state assertion. A source snapshot may identify the current lead without supplying either business boundary. |

One membership can have several lead periods. Becoming lead again creates a new period rather than overwriting the earlier one. A handover ends one member's period and starts the next member's period on the same date, without ending either membership. Where both dates are known, the end must be later than the start, periods must not overlap within a group, and designation must fall within the known membership boundaries.

Source observation dates remain separate migration evidence linked through the membership. A BAU `ccLinkType = LEAD` snapshot creates a current lead assertion with unknown start and end dates unless separate evidence supplies those dates. Neither the membership joined date nor the snapshot date becomes a lead start date. A later `STANDARD` observation can retire that assertion but does not establish its business end date. Incomplete periods require review before claiming a historical lead on a particular date.

#### Group identifier

`group_identifier` holds the group UIDs and Group IDs that identify an education-provider-party role or an organisation group.

- **Owner:** exactly one of `provider_party_role_id` and `organisation_group_id` is set. A group identifier never belongs to a legal entity or person directly: Outwood Grange Academies Trust is one legal entity whose academy-trust role holds UID `4119` and Group ID `TR01585`, and whose school-sponsor role holds UID `4118` and Group ID `SP00396`.
- **Types:** group UID and Group ID.
- **One scheme, two issuers:** there is one group UID scheme. Values issued by GIAS have issuer GIAS; values issued by Education Provider Registry have issuer Education Provider Registry.
- **Several values per owner:** a SAT-to-MAT consolidation gives one academy-trust role two UIDs, for example `2224` (the SAT record) and `17488` (the MAT record), and one Group ID, `TR00125`, stored once. The current value is the one the owner is known by now; the others are kept so that old references still resolve.
- **Uniqueness:** a group UID is unique across all owners and both issuers. A Group ID is unique across owners.
- **Values** are stored as text, as issued. A Group ID keeps its prefix, such as `TR`, `SP` or `UT`.
- Proprietors have no GIAS group record, so they have no group identifier.

| Attribute | Required | Rule |
| --- | --- | --- |
| `group_identifier_id` | Yes | Generated opaque target identifier. |
| `provider_party_role_id` | Conditional | The owning role. |
| `organisation_group_id` | Conditional | The owning organisation group. |
| `group_identifier_type_id` | Yes | Group UID or Group ID. |
| `group_identifier_issuer_id` | Yes | GIAS or Education Provider Registry. |
| `value` | Yes | The identifier as issued. |
| `is_current` | Yes | True for the value the owner is known by now. False for a value kept so that old references still resolve. |

#### Group identifier type

`group_identifier_type` defines which GIAS or Education Provider Registry group-identifier scheme a value belongs to. The current types are Group UID and Group ID.

A Group UID is the numeric identifier for a GIAS group record. A Group ID is the prefixed business identifier, such as `TR01385` for an academy-trust role or `SP00396` for a school-sponsor role. The type prevents values from different schemes being treated as interchangeable.

| Attribute | Required | Rule |
| --- | --- | --- |
| `group_identifier_type_id` | Yes | Stable reference to the group-identifier scheme. |
| `name` | Yes | Unique name of the scheme. |

#### Group identifier issuer

`group_identifier_issuer` records which service allocated a group identifier. The issuers are GIAS and Education Provider Registry.

Identifier type and issuer are separate facts. For example, an academy-trust role can hold Group UID `3839` and Group ID `TR01385`, both with GIAS as their issuer.

| Attribute | Required | Rule |
| --- | --- | --- |
| `group_identifier_issuer_id` | Yes | Stable reference to the issuing service. |
| `name` | Yes | Unique business-friendly name of the issuer. |

#### Education provider

`provider` is described beneath the first ERD. In this diagram it is a member of an organisation group, such as a maintained school belonging to a federation or a children's centre belonging to a children's-centre group.

The education provider keeps its own identity throughout changes in group membership. Joining or leaving a federation changes the membership record, not the education provider's URN or identity.

#### Local authority area

`local_authority_area` is the DfE LA-code area recorded for a children's-centre group or collaboration. It is not the council legal entity. `local_authority_area_council_period` identifies the council through a dated period where that mapping has been resolved.

For example, a children's-centre collaboration retains its recorded LA-code area. Its current council can be looked up through the area's current period. A missing period is an unresolved mapping, not permission to infer a council from a name. Federations do not use this area association, because the model does not assign a single LA owner to a federation.


## Model scope

### Included concepts

- Legal entities that run, sponsor, support or maintain education providers, or are their proprietors.
- Legal entity type, charity status and external identifiers.
- Known trader links and dated membership of traditional partnerships.
- Dated academy-trust, foundation-trust, umbrella-trust and school-sponsor roles.
- Dated single-academy trust, multi-academy trust and secure single-academy trust classifications.
- Responsibilities held by academy trusts, sponsors, foundation trusts, proprietors and maintaining councils.
- Federations, children's-centre groups and children's-centre collaborations, with their education provider members.
- Group UIDs and Group IDs for roles and organisation groups.

### Excluded attributes and relationships

- Group and legal-entity address associations, which are defined in the separate address model.
- Other contacts, head-of-group details and proprietor contact details.
- Name history.
- The employer, admissions authority and premises responsibilities beyond maintenance.
- General legal-entity succession relationships.
- Person identity attributes and trustee relationships.
- Umbrella-trust relationships and user-permission scopes.
- Group-ID issuance rules for new academy trusts.
- Role assignability and role-retirement dates.

### Source representation

GIAS group UIDs and Group IDs are target data. They are business identifiers used by group pages, search, extracts and links. They are held in [`group_identifier`](#group-identifier) against the role or organisation group they identify.

Source names, source type codes, source links and identity-resolution evidence are migration lineage and are outside the target model.

A GIAS group identifier identifies a role or an organisation group, never a legal entity directly. Several GIAS records can resolve to one legal entity, and each keeps its own identifiers on its own role.

## Derived views

The following are views of responsibilities and memberships. Current operational views use `is_current`; they do not have to infer present status from incomplete dates. Historical on-date views continue to use the responsibility dates.

| View | Definition |
| --- | --- |
| Current academy trust's academies | Current `run_by_academy_trust` responsibilities, grouped by legal entity. |
| Current sponsor's academies | Current `sponsored_by` responsibilities, grouped by party. |
| Current foundation trust's schools | Current `supported_by_foundation_trust` responsibilities. |
| Current proprietor's schools | Current `proprietor` responsibilities, grouped by party. |
| Academy count check | Number of academies per academy trust; a data-quality check, not a way to set trust type. |
| Group lookup | The role or organisation group identified by a group UID or Group ID, whether current or not, and for a role its holder. |

An on-date view has three states:

- **Known in effect:** the start is known and on or before the date.
- **Possibly in effect:** the start is unknown; this distinction is retained as migration evidence rather than as live-service data.
- **Not in effect:** otherwise, including after a known end date.

## Cardinality and integrity rules

1. Every education-provider-party role has exactly one party. A person may hold only a school-sponsor role.
2. Each `provider_party_role` row represents one continuous period. A party holds at most one role of each type in effect on a date. If the role ends and later starts again, create a second role row. Periods for the same party and role type cannot overlap, but a gap is allowed.
3. A role's start date cannot be after its end date. A null start date means unknown, not "since the beginning".
4. Academy-trust classifications exist only for legal entities acting as academy trusts. Every such legal entity has at least one classification. One legal entity may have successive classifications, but its classification periods cannot overlap. At most one classification is current.
5. A classification's start date cannot be after its end date. A source conflict is reported; it does not invent a date to make records agree.
6. Every education provider responsibility has exactly one party. A person may be the party only for `sponsored_by`.
7. Responsibility start dates cannot be after end dates. A null start date means unknown, not "since the beginning".
8. For `run_by_academy_trust`, the party is a legal entity holding an academy-trust role and `academy_trust_type_id` is required. The value records SAT, MAT or secure SAT for that education provider relationship. Where independently evidenced classification dates overlap the responsibility period, the values must agree. An education provider has at most one current run-by relationship. An open academy or free school must have one.
9. For every responsibility other than `run_by_academy_trust`, `academy_trust_type_id` is null.
10. `is_current` on a trust or sponsor responsibility follows the source relationship. Maintenance uses the separately documented derivation rule. Only one current `run_by_academy_trust` responsibility can exist for an education provider. Current academy responsibilities held by one legal entity must agree on their trust type; that value identifies one current SAT, MAT or secure-SAT classification for the legal entity. A conflict is reported for resolution.
11. For `sponsored_by`, an education provider has at most one current responsibility, and only academy and free-school education provider types may have one. A sponsor holds a school-sponsor role covering the responsibility; a conflict or missing role is reported as a warning.
12. For `supported_by_foundation_trust`, the party is a legal entity holding a foundation-trust role. An education provider has at most one current responsibility, and only foundation and foundation-special education provider types may have one. A responsibility outside the role period is reported as a warning. The legal-form and charity-status check is also a warning where the necessary evidence is unavailable.
13. An education provider may have more than one current proprietor. Only independent school types, non-maintained special schools and city technology colleges may have a proprietor. Open other independent schools and other independent special schools must have at least one.
14. An education provider is in at most one organisation group of each type on a date. Federation members are maintained schools; children's-centre group and collaboration members are children's centres.
15. An open federation has at least two members.
16. A children's-centre group has at most one current lead period, across all its members. Its fully known lead periods cannot overlap. Each lead period belongs to one membership and lies within that membership's known boundaries. Repeated designations use separate periods. Current designation is derived from a membership's lead period with `is_current = true`; no duplicate flag is stored on membership. Absence of such a row means no current lead is recorded, not confirmed non-lead status. Unknown lead boundaries do not establish historical coverage and require review, not invented dates.
17. `local_authority_area_id` is required for children's-centre group types and absent for federations. Every member of a children's-centre group or collaboration is in the group's local authority; a member in another local authority is reported as a warning, because local-government reorganisation can move a centre.
18. No stored collection restates a responsibility: an academy trust's academies are not organisation-group memberships.
19. A relationship falls within the lifetime of its party or group where those dates are known. A conflict is reported; it does not invent a date to satisfy the rule.
20. A possible overlap involving an unknown start date is reported as a warning. Known-date overlaps block loading.
21. Every group identifier has exactly one owner: an education-provider-party role or an organisation group.
22. A group UID is unique across all owners, whatever its issuer. A Group ID is unique across owners.
23. An owner has at most one current value of each group-identifier type.
24. Every migrated role or organisation group whose source record has a GIAS group UID keeps that UID, with issuer GIAS. A group UID with issuer Education Provider Registry is allocated from the range for its owner's kind.

## Date convention

All dated relationships use a half-open period. The start date is the first day that the relationship applies; the end or left date is the first day it no longer applies. Successive periods can therefore meet on the same day without a gap or overlap.

- A placeholder source date becomes null, not a factual business date.
- Responsibilities record `end_date_basis` and `first_observed_date` where supported. Source observations, derivation inputs and inference rules are retained separately as migration evidence.
- An end or left date is `evidenced` when a source records it, and `inferred` when it is derived from the closure of an education provider, party or group. An inferred end is an upper bound: the relationship may have ended earlier.
- Audit timestamps record when a target row was entered separately from these business dates.

## Source correspondence

Source tables and fields correspond to target concepts as follows; they do not define target entities or identifiers.

| Source data | Target concept | Mapping outcome |
| --- | --- | --- |
| Academy-trust records | `legal_entity`, `provider_party_role`, `academy_trust_classification`, `organisation_identifier` | Resolve to the real legal entity. Create an academy-trust role and a SAT, MAT or secure-SAT classification row where the source identifies the type. Classification boundaries remain null unless independently evidenced. Mark the classification matching a current academy responsibility as current. Authoritative Companies House, UKPRN and Charity Commission identifiers become organisation identifiers. |
| Academy-trust links | `provider_responsibility` | Create `run_by_academy_trust` relationships after identity resolution. Populate `academy_trust_type_id` from the source group type and `is_current` from the source link's current or archived state. |
| Sponsor records and links | `legal_entity` or `person`, `provider_party_role`, then `provider_responsibility` | Resolve the sponsor party and create a school-sponsor role for each continuous role period. Create `sponsored_by` responsibilities only for evidenced education provider links. The role does not assert formal approval or governance rights. |
| Foundation-trust records and links | `legal_entity`, `provider_party_role`, then `provider_responsibility` | Create a foundation-trust role for each continuous role period and `supported_by_foundation_trust` responsibilities for evidenced links. |
| Umbrella-trust records | `legal_entity`, `provider_party_role` | Create a legal entity and an umbrella-trust role. No education provider responsibility follows without relationship evidence. |
| Proprietor names and proprietor records | `legal_entity`, then `provider_responsibility` | Reviewed Individual Proprietor becomes a sole trader; reviewed partnerships and LLPs retain their own legal forms. Names or contacts alone do not establish classification. Explicit source keys, accepted identities, observed names and reviewed address purposes are retained in migration evidence. |
| Observed English maintained-school type, LA code, school dates and council periods | `provider_responsibility` type 5 | Derive maintenance only for supported intersections. Preserve source observations, inferred boundaries and stable derivation identities in migration evidence. Welsh-coded schools are excluded. |
| Federation and children's-centre records | `organisation_group` | Create the appropriate group type and lifecycle. |
| Federation and children's-centre links | `organisation_group_member`, `organisation_group_member_lead_period` | Create dated memberships. An explicit children's-centre lead code also creates a current lead period with unknown business boundaries unless separately evidenced; retain observation dates in migration evidence. |
| Group UIDs and Group IDs | `group_identifier` | Keep each value exactly as issued, with its issuer, against the role or organisation group that the source record resolves to. SAT and MAT records of one company put both UIDs on one role, with the MAT's current; a shared Group ID is stored once. Values are verified against their issuing source. |
| Source group relationships | Migration lineage only | May support identity resolution but do not create a target group-to-group relationship. |

## Physical-model boundary

The physical schema contains the target tables represented in the ERDs: `legal_entity`, `legal_entity_type`, `legal_entity_sole_trader`, `legal_entity_partner`, `charity_status`, `organisation_identifier_type`, `organisation_identifier`, `provider_party_role_type`, `provider_party_role`, `academy_trust_type`, `academy_trust_classification`, `provider_responsibility_type`, `provider_responsibility`, `organisation_group_type`, `organisation_group`, `organisation_group_member`, `organisation_group_member_lead_period`, `group_identifier_type`, `group_identifier_issuer` and `group_identifier`. Physical types, sequences and allocation mechanisms are specified by the physical schema.

The physical lead-period table also stores `organisation_group_id` so PostgreSQL can enforce group-wide non-overlap and one-current-lead constraints. A composite foreign key ensures that this value matches the owning membership. The database schema doesn't check that lead periods fall within membership boundaries. We'll check that in validation or in the application. Ordinary-writer permissions prevent group-type changes and organisation-identifier rewriting or deletion. Exceptional protected-data corrections require an authorised function with a reason and transactional before/after audit; it rejects group-type changes that would invalidate existing lead periods. Current lead status is queried from the period table. Explicit source STANDARD/LEAD assertions remain in migration evidence; absence of a current lead row does not prove a source assertion of non-lead. Current status must be changed explicitly; passing a business date does not automatically update it. Fully known ranges use inclusive starts and exclusive ends; incomplete ranges are retained for review, not treated as unbounded dates.

The group structures reference education provider, local-authority-area and person records by their opaque identifiers. Council-area periods are defined in the geography model. Migration lineage is outside the target domain schema.
