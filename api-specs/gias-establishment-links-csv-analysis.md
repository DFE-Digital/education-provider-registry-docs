# GIAS establishment links CSV: non-archived LinkType coverage

Analysis date: 30 November 2026.

Establishment links file: **`links_edubasealldata20261130.csv`**.

Location: [docs/data/extract-data/links/links_edubasealldata20261130.csv](../../../../data/extract-data/links/links_edubasealldata20261130.csv).

## Finding

The CSV contains **17 of the 19 non-archived BAU LinkType values**, represented by their labels. It has no rows labelled **Not applicable (`0`)** or **Children's Centre Link (`CC`)**. It therefore does not show every non-archived code. Absence from this extract does not establish that a code is archived, unused in BAU or deliberately excluded by the export.

## Sources and method

- links_edubasealldata20261130.csv: 35,463 relationship observations with columns `URN`, `LinkURN`, `LinkName`, `LinkType` and `LinkEstablishedDate`.
- edubasealldata20260616.csv: the public status, opening date and closure date used to check both endpoints.
- Local BAU `gias_bau_test_local.dbo.LinkType`: the reference dictionary, queried on 30 November 2026 with `ISNULL(archived, 0) = 0`, returning 19 codes.

The CSV contains **labels, not codes or archive flags**. The codes below are resolved by exact label matching to the local BAU dictionary. All 17 distinct CSV labels match non-archived dictionary entries; none are unmatched. This comparison uses the local BAU snapshot, not a live production dictionary.

Counts are CSV rows, not unique events: reciprocal links count separately. Dates are parsed as `dd-MM-yyyy`. “Latest” means the maximum nonblank `LinkEstablishedDate`, including future dates. This field is a link date, not an audit timestamp or evidence of when a record was last created or updated. There is no time-of-day field and file order is not treated as chronological.

## Counts and latest dated links

URN pairs below are written **source `URN` → `LinkURN`**, preserving the CSV direction. For tied latest dates, up to three examples are shown in ascending numeric URN order; the tie count includes all rows on that date. These are examples, not a uniquely identifiable “last” record.

| BAU code | BAU label | CSV rows | Blank dates | Latest link date | Rows on latest date | Latest URN → linked URN examples | Latest CSV-consistent local BAU example (URN → linked URN; link date; local link ID) |
| --- | --- | ---: | ---: | --- | ---: | --- | --- |
| `2` | Successor | 17,260 | 4,173 | 2027-12-31 | 1 | 112826 → 152800 | 115575 → 146326; 2018-09-01; ID 30001 |
| `1` | Predecessor | 16,910 | 4,053 | 2028-01-01 | 1 | 152800 → 112826 | 146297 → 107953; 2018-09-01; ID 29938 |
| `1L` | Predecessor - merged | 298 | 1 | 2027-01-01 | 1 | 101282 → 101281 | 130488 → 130486; 2017-12-11; ID 28610 |
| `6` | Successor - merged | 248 | 0 | 2027-01-01 | 1 | 101281 → 101282 | 130486 → 130488; 2017-12-11; ID 28611 |
| `6.1` | Predecessor - amalgamated | 148 | 0 | 2026-09-01 | 6 | 152561 → 146586; 152561 → 146597; 152621 → 141662 | 131222 → 122244; 2018-08-31; ID 28712 |
| `6.2` | Successor - amalgamated | 137 | 0 | 2026-09-01 | 6 | 104554 → 152623; 104555 → 152623; 141662 → 152621 | 117288 → 117236; 2018-04-17; ID 29567 |
| `5` | Sixth Form Centre School | 137 | 29 | 2024-09-01 | 1 | 135416 → 150055 | 132951 → 137667; 2018-07-02; ID 29947 |
| `2K` | Result of Amalgamation | 115 | 0 | 2025-09-18 | 1 | 151312 → 149714 | 143910 → 140046; 2018-02-12; ID 28715 |
| `4` | Sixth Form Centre Link | 59 | 13 | 2024-09-01 | 1 | 150055 → 135416 | 137667 → 132951; 2018-07-02; ID 29946 |
| `2F` | Successor - Split School | 54 | 0 | 2026-09-01 | 3 | 136842 → 152660; 143421 → 152567; 143574 → 152568 | 135886 → 145957; 2018-07-01; ID 29929 |
| `1F` | Predecessor - Split School | 53 | 0 | 2026-09-01 | 2 | 152567 → 143421; 152660 → 136842 | 145957 → 135886; 2018-07-01; ID 29928 |
| `9` | Other | 15 | 0 | 2017-02-01 | 1 | 130529 → 130527 | 130529 → 130527; 2017-02-01; ID 27074 |
| `2Q` | Merged - expansion in school capacity and changer in age range | 9 | 0 | 2021-09-01 | 1 | 113924 → 113910 | 105373 → 105374; 2018-05-23; ID 29487 |
| `2O` | Merged - change in age range | 9 | 0 | 2018-01-01 | 5 | 104303 → 104307; 108429 → 138212; 116236 → 116237 | 116237 → 116236; 2018-01-01; ID 28548 |
| `2P` | Merged - expansion of school capacity | 5 | 0 | 2021-08-04 | 1 | 124473 → 124482 | 130490 → 135387; 2017-12-01; ID 28546 |
| `1I` | Closure | 3 | 0 | 2021-08-04 | 1 | 124482 → 124473 | 112445 → 121739; 2013-09-20; ID 17520 |
| `2A` | Expansion | 3 | 0 | 2014-10-21 | 2 | 131441 → 133660; 133660 → 131441 | 131441 → 133660; 2014-10-21; ID 19813 |
| `CC` | Children's Centre Link | 0 | 0 | — | — | Not present | No qualifying example |
| `0` | Not applicable | 0 | 0 | — | — | Not present | No qualifying example |
| **Total** | **17 labels present; 2 absent** | **35,463** | **8,269** | — | — | — | — |

Labels reproduce BAU spelling, including “changer” in `2Q`.

The **CSV-consistent local BAU example** column uses these stricter criteria, checked on 30 November 2026:

1. The directed `URN` → `LinkURN` pair and LinkType must exist in both local BAU and the links CSV. The local LinkType must be non-archived.
2. The link date must agree between the two sources, with blank dates treated as missing in both. Different dates disqualify the example.
3. Both establishments must exist in local BAU and the establishment fields CSV. For each endpoint, `EstablishmentStatus (code)`, `OpenDate` and `CloseDate` must agree, treating blank and database null dates as equivalent.
4. Exclude any pair involving **101857**, as requested, because it is unsuitable for this comparison.
5. From qualifying links, choose the greatest nonnull link date, breaking date ties by highest local `EstablishmentLink.id`. If all qualifying links are undated, label the example Undated; if none qualify, show No qualifying example.

All 17 types present in the links CSV have a qualifying example under these checks. Codes `0` and `CC` have none because they are absent from that extract. The original CSV counts and latest-example column are unchanged; the stricter checks apply to the final column only.

The public extracts have different snapshot dates: establishment fields are from **16 June 2026**, while links are from **30 November 2026**. Agreement establishes consistency with these supplied public extracts, not a fresh verification against the live website or a guarantee that the migration creates a reorganisation. Participant shape, chronology and other migration checks still apply.

## Date and completeness observations

- **8,269 rows (23.3%) have blank dates.** Every nonblank date parses successfully. Undated observations cannot be ordered against the dated observations to identify the most recent record.
- **108 rows are dated after 30 November 2026:** 87 Successor, 19 Predecessor, one Predecessor - merged and one Successor - merged. Future dates may describe planned changes; the CSV alone does not confirm their business status.
- The latest Predecessor observation, **152800 → 112826**, is dated **1 January 2028**. The reciprocal Successor observation, **112826 → 152800**, is dated **31 December 2027**. Preserve the two source dates rather than assuming reciprocal links share one date.
- The file has **30,721 distinct source URNs** and **30,990 distinct URNs across both endpoints**. Some linked establishments do not appear as source URNs. Reciprocal rows are not guaranteed.
- There are **no exact duplicate rows** across the five CSV fields. Reciprocal observations are distinct rows and are not duplicates.
- The presence of recent amalgamation, split and merged observations shows these labels appear in the current extract. An older latest date for another label does not prove that it is retired.

## Implications for modelling

Use this file as public establishment-to-establishment relationship evidence, retaining the label, both URNs and each recorded link date. Resolve codes through the BAU dictionary rather than treating the CSV label as a code.

The extract is not a complete LinkType dictionary and does not contain an explicit event identifier, participant outcomes or an audit history. Join establishment details for lifecycle evidence and group observations carefully before deriving reorganisation events. A link row is not necessarily a separate reorganisation.

To explain the missing `0` and `CC` values, inspect the export selection rules or compare this extract with a BAU snapshot from the same date. The coverage counts alone cannot distinguish export filtering from a lack of qualifying source rows.
