-- Template. Generate the executable seed from the evidence-checked JSON mapping.
-- Mapping SHA256: 9df6fbf71c48ae0740664da5221f95f254bee0c93afb38d707619326aa48f5eb
BEGIN;
CREATE TEMP TABLE council_mapping_document ON COMMIT DROP AS
SELECT '{
    "schemaVersion":  1,
    "mappingScope":  "Stage 2b: all 206 captured BAU LA-code areas mapped; unknown historical boundaries remain null. This is not a complete history of every council.",
    "evidenceCheckedOn":  "2026-11-02",
    "evidenceCheckedBy":  "Codex, against the cited primary sources; not a claim of named stakeholder sign-off",
    "backfillComplete":  true,
    "sourceAreaCount":  206,
    "sourceAreaEvidence":  "Local BAU DfE LA-code area reference, as migrated by Stage 1",
    "councils":  [
                     {
                         "key":  "kent",
                         "legalEntityId":  "4eb78548-efa5-4688-85e2-0d3a01ecd786",
                         "name":  "Kent County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1996/1876/made"
                                          ]
                     },
                     {
                         "key":  "bucks-county",
                         "legalEntityId":  "5b5721c4-9f88-44cb-9302-e6130e8ed6e6",
                         "name":  "Buckinghamshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2020-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2019/957/made"
                                          ]
                     },
                     {
                         "key":  "bucks",
                         "legalEntityId":  "e4636164-5024-41ae-a628-fdda61a7ce3f",
                         "name":  "Buckinghamshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2019/957/made"
                                          ]
                     },
                     {
                         "key":  "bedford-county",
                         "legalEntityId":  "f36d53bd-7d85-4040-af96-d22cff0ef708",
                         "name":  "Bedfordshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2009-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2008/907"
                                          ]
                     },
                     {
                         "key":  "bedford",
                         "legalEntityId":  "3802ccd1-0803-4817-bfc8-5188ccbf06e2",
                         "name":  "Bedford Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2008/907"
                                          ]
                     },
                     {
                         "key":  "northants-county",
                         "legalEntityId":  "b05840c4-c612-478c-8243-56cc8542886f",
                         "name":  "Northamptonshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2021-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2020/156/body/2020-02-14"
                                          ]
                     },
                     {
                         "key":  "north",
                         "legalEntityId":  "058cc7ab-9391-4aa6-9ba4-93a8cd4e378b",
                         "name":  "North Northamptonshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2020/156/body/2020-02-14"
                                          ]
                     },
                     {
                         "key":  "west",
                         "legalEntityId":  "0e0e4de8-f04e-428a-ab29-ef1bc67cb376",
                         "name":  "West Northamptonshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2020/156/body/2020-02-14"
                                          ]
                     },
                     {
                         "key":  "cardiff",
                         "legalEntityId":  "3f20db79-36c9-4313-a9af-1420703adb73",
                         "name":  "County Council of the City and County of Cardiff",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://cardiff.moderngov.co.uk/ieIssueDetails.aspx?IId=42188\u0026Opt=3"
                                          ]
                     },
                     {
                         "key":  "planning-203",
                         "legalEntityId":  "e1a6327a-d009-4188-9e1b-7024a720b88f",
                         "name":  "City of London Corporation",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/203"
                                          ]
                     },
                     {
                         "key":  "planning-90",
                         "legalEntityId":  "b086cfb6-8e69-41bd-aabb-7c8280e0303c",
                         "name":  "London Borough of Camden",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/90"
                                          ]
                     },
                     {
                         "key":  "planning-150",
                         "legalEntityId":  "b59eda0d-f6e0-4ad9-8b0b-ac627e4025aa",
                         "name":  "Royal Borough of Greenwich",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/150"
                                          ]
                     },
                     {
                         "key":  "planning-163",
                         "legalEntityId":  "81c75ae1-8301-4525-a050-6955bdfa4779",
                         "name":  "London Borough of Hackney",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/163"
                                          ]
                     },
                     {
                         "key":  "planning-169",
                         "legalEntityId":  "287bdf12-6aef-4594-a075-78925c23bba6",
                         "name":  "London Borough of Hammersmith \u0026 Fulham",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/169"
                                          ]
                     },
                     {
                         "key":  "planning-181",
                         "legalEntityId":  "541af47a-2e3e-4d54-a5d7-6cea57348f64",
                         "name":  "London Borough of Islington",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/181"
                                          ]
                     },
                     {
                         "key":  "planning-182",
                         "legalEntityId":  "1a64cadb-fa10-49fe-bb99-3d2bfcfa0eee",
                         "name":  "Royal Borough of Kensington and Chelsea",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/182"
                                          ]
                     },
                     {
                         "key":  "planning-192",
                         "legalEntityId":  "f968439b-71db-4cb2-b232-1e7dbd92ecd1",
                         "name":  "London Borough of Lambeth",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/192"
                                          ]
                     },
                     {
                         "key":  "planning-198",
                         "legalEntityId":  "ae59b13a-8127-4417-83e4-9f7b677bf46f",
                         "name":  "London Borough of Lewisham",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/198"
                                          ]
                     },
                     {
                         "key":  "planning-329",
                         "legalEntityId":  "ee74e081-08c0-4a4b-b835-a777a0bf3da2",
                         "name":  "London Borough of Southwark",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/329"
                                          ]
                     },
                     {
                         "key":  "planning-350",
                         "legalEntityId":  "05bbf16c-664d-43de-82d9-127106fb01bf",
                         "name":  "London Borough of Tower Hamlets",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/350"
                                          ]
                     },
                     {
                         "key":  "planning-376",
                         "legalEntityId":  "fba0b2b9-b081-4a9a-9998-1f288138b0f4",
                         "name":  "London Borough of Wandsworth",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/376"
                                          ]
                     },
                     {
                         "key":  "planning-387",
                         "legalEntityId":  "a4f836d5-158f-4643-8ad1-55820a6d02f3",
                         "name":  "City of Westminster",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/387"
                                          ]
                     },
                     {
                         "key":  "planning-41",
                         "legalEntityId":  "2a01be7d-4171-45f3-982d-e6f4c7fb6d08",
                         "name":  "London Borough of Barking and Dagenham",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/41"
                                          ]
                     },
                     {
                         "key":  "planning-48",
                         "legalEntityId":  "b418bcfb-b7a1-4e06-8fc8-abefb368e2a8",
                         "name":  "London Borough of Barnet",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/48"
                                          ]
                     },
                     {
                         "key":  "planning-43",
                         "legalEntityId":  "c0f0dc1e-240a-44e0-a0d1-85557ea41bd4",
                         "name":  "London Borough of Bexley",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/43"
                                          ]
                     },
                     {
                         "key":  "planning-42",
                         "legalEntityId":  "a36e0503-0257-49c0-b2fe-fede9f990140",
                         "name":  "London Borough of Brent",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/42"
                                          ]
                     },
                     {
                         "key":  "planning-65",
                         "legalEntityId":  "d292b5da-c2c8-439f-943a-b77519e48a06",
                         "name":  "London Borough of Bromley",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/65"
                                          ]
                     },
                     {
                         "key":  "planning-100",
                         "legalEntityId":  "5a851616-ec93-498a-aed8-b9052dd78b2f",
                         "name":  "London Borough of Croydon",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/100"
                                          ]
                     },
                     {
                         "key":  "planning-115",
                         "legalEntityId":  "3b1ce9a8-2ab4-4215-a778-b95a5938afd5",
                         "name":  "London Borough of Ealing",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/115"
                                          ]
                     },
                     {
                         "key":  "planning-126",
                         "legalEntityId":  "af753f8e-2a47-466d-8fa2-1489b8ad9823",
                         "name":  "London Borough of Enfield",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/126"
                                          ]
                     },
                     {
                         "key":  "planning-175",
                         "legalEntityId":  "d34624f7-95b5-4629-acf9-7aa95160f7ba",
                         "name":  "London Borough of Haringey",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/175"
                                          ]
                     },
                     {
                         "key":  "planning-174",
                         "legalEntityId":  "97310377-f4c9-45cd-9acc-22f14a165640",
                         "name":  "London Borough of Harrow",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/174"
                                          ]
                     },
                     {
                         "key":  "planning-162",
                         "legalEntityId":  "682b27b6-fc2e-4734-ba33-ab96083bad02",
                         "name":  "London Borough of Havering",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/162"
                                          ]
                     },
                     {
                         "key":  "planning-167",
                         "legalEntityId":  "87b6ead5-d37e-48e1-a944-25b3364a3b13",
                         "name":  "London Borough of Hillingdon",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/167"
                                          ]
                     },
                     {
                         "key":  "planning-170",
                         "legalEntityId":  "d6d73dea-10eb-4b24-9cd9-e2ac8ade8e11",
                         "name":  "London Borough of Hounslow",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/170"
                                          ]
                     },
                     {
                         "key":  "planning-188",
                         "legalEntityId":  "f019d94a-2daa-4c8d-a45f-bf9e70cc0401",
                         "name":  "Royal Borough of Kingston upon Thames",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/188"
                                          ]
                     },
                     {
                         "key":  "planning-217",
                         "legalEntityId":  "6df12011-91bc-4df4-95cd-57f7a691cae9",
                         "name":  "London Borough of Merton",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/217"
                                          ]
                     },
                     {
                         "key":  "planning-246",
                         "legalEntityId":  "e55fed18-fbb5-4218-a6e2-46fefd8999a9",
                         "name":  "London Borough of Newham",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/246"
                                          ]
                     },
                     {
                         "key":  "planning-261",
                         "legalEntityId":  "97561530-a844-49d5-b345-235c69c66ae4",
                         "name":  "London Borough of Redbridge",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/261"
                                          ]
                     },
                     {
                         "key":  "planning-266",
                         "legalEntityId":  "90ddde1c-9c1c-4705-8495-c38da5c137f5",
                         "name":  "London Borough of Richmond upon Thames",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/266"
                                          ]
                     },
                     {
                         "key":  "planning-319",
                         "legalEntityId":  "eb5b0b5c-a949-4f27-87e2-47c2b20c2ab7",
                         "name":  "London Borough of Sutton",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/319"
                                          ]
                     },
                     {
                         "key":  "planning-366",
                         "legalEntityId":  "d2d454cd-322a-4885-adf8-5f5b1971c476",
                         "name":  "London Borough of Waltham Forest",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/366"
                                          ]
                     },
                     {
                         "key":  "planning-44",
                         "legalEntityId":  "942acd8c-ef18-4af1-8d40-0dadd1eadf5b",
                         "name":  "Birmingham City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/44"
                                          ]
                     },
                     {
                         "key":  "planning-96",
                         "legalEntityId":  "85561b92-9620-44b2-9f12-8a272704daa9",
                         "name":  "Coventry City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/96"
                                          ]
                     },
                     {
                         "key":  "planning-113",
                         "legalEntityId":  "bdb3bf08-b740-4014-bb5c-70f05595b43b",
                         "name":  "Dudley Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/113"
                                          ]
                     },
                     {
                         "key":  "planning-279",
                         "legalEntityId":  "bc6bda39-2166-4720-b426-7cf7e96085c4",
                         "name":  "Sandwell Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/279"
                                          ]
                     },
                     {
                         "key":  "planning-306",
                         "legalEntityId":  "ff00d301-1407-441c-8ec5-65271bf391ba",
                         "name":  "Solihull Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/306"
                                          ]
                     },
                     {
                         "key":  "planning-373",
                         "legalEntityId":  "04878a1d-d789-4d14-befd-70cbd533c7b3",
                         "name":  "Walsall Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/373"
                                          ]
                     },
                     {
                         "key":  "planning-374",
                         "legalEntityId":  "0e11f0eb-5761-406f-b9c8-fd01a4316870",
                         "name":  "City of Wolverhampton Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/374"
                                          ]
                     },
                     {
                         "key":  "planning-189",
                         "legalEntityId":  "fa3df49f-fa1f-4032-b8ec-d0f263dbee59",
                         "name":  "Knowsley Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/189"
                                          ]
                     },
                     {
                         "key":  "planning-202",
                         "legalEntityId":  "41193d0a-bf29-494a-aaaf-05ac1ede2322",
                         "name":  "Liverpool City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/202"
                                          ]
                     },
                     {
                         "key":  "planning-295",
                         "legalEntityId":  "33006a16-04f2-41a2-af19-d8a2876d6f04",
                         "name":  "St Helens Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/295"
                                          ]
                     },
                     {
                         "key":  "planning-290",
                         "legalEntityId":  "b4e1b686-613c-4013-8c3e-39ccebc94d37",
                         "name":  "Sefton Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/290"
                                          ]
                     },
                     {
                         "key":  "planning-384",
                         "legalEntityId":  "e740c0fb-4283-437f-bda2-52aafd1a7e6a",
                         "name":  "Wirral Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/384"
                                          ]
                     },
                     {
                         "key":  "planning-51",
                         "legalEntityId":  "e374c4f2-c99b-49a4-9449-ea94ecde7601",
                         "name":  "Bolton Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/51"
                                          ]
                     },
                     {
                         "key":  "planning-69",
                         "legalEntityId":  "49707b1a-f355-43aa-a184-e2fce887d9c9",
                         "name":  "Bury Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/69"
                                          ]
                     },
                     {
                         "key":  "planning-207",
                         "legalEntityId":  "56835c41-66a2-4764-b14b-92bb66468d42",
                         "name":  "Manchester City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/207"
                                          ]
                     },
                     {
                         "key":  "planning-249",
                         "legalEntityId":  "017b9add-c648-49b7-a4c7-65f7de7c6c25",
                         "name":  "Oldham Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/249"
                                          ]
                     },
                     {
                         "key":  "planning-260",
                         "legalEntityId":  "c87b6099-8be6-45c7-9d5c-433bcea32525",
                         "name":  "Rochdale Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/260"
                                          ]
                     },
                     {
                         "key":  "planning-301",
                         "legalEntityId":  "446693e4-33a8-411d-8979-0d79932e7bc4",
                         "name":  "Salford City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/301"
                                          ]
                     },
                     {
                         "key":  "planning-299",
                         "legalEntityId":  "5ae43dea-8870-4d5e-ad96-f5b307ad787a",
                         "name":  "Stockport Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/299"
                                          ]
                     },
                     {
                         "key":  "planning-332",
                         "legalEntityId":  "077d3abb-b97a-4cba-8774-a5858ee13eba",
                         "name":  "Tameside Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/332"
                                          ]
                     },
                     {
                         "key":  "planning-347",
                         "legalEntityId":  "b4503845-d24f-4dbc-a6b9-751293682f6f",
                         "name":  "Trafford Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/347"
                                          ]
                     },
                     {
                         "key":  "planning-367",
                         "legalEntityId":  "cda5f0fb-4753-4518-928e-0e5a0eff3271",
                         "name":  "Wigan Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/367"
                                          ]
                     },
                     {
                         "key":  "planning-50",
                         "legalEntityId":  "b502aae0-349b-404c-9752-c36e48ad9818",
                         "name":  "Barnsley Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/50"
                                          ]
                     },
                     {
                         "key":  "planning-109",
                         "legalEntityId":  "03e9b947-740c-413f-8245-823e7cc3b19b",
                         "name":  "Doncaster Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/109"
                                          ]
                     },
                     {
                         "key":  "planning-271",
                         "legalEntityId":  "a9f081bf-24a9-45f0-90e9-8ae9b823214e",
                         "name":  "Rotherham Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/271"
                                          ]
                     },
                     {
                         "key":  "planning-294",
                         "legalEntityId":  "2db035a6-7e30-42b0-b20e-94964aec2dee",
                         "name":  "Sheffield City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/294"
                                          ]
                     },
                     {
                         "key":  "planning-58",
                         "legalEntityId":  "5013072c-6e76-4a09-af30-90af79265c26",
                         "name":  "City of Bradford Metropolitan District Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/58"
                                          ]
                     },
                     {
                         "key":  "planning-88",
                         "legalEntityId":  "e5f200f3-b862-4aab-8bc0-3adc87d75171",
                         "name":  "Calderdale Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/88"
                                          ]
                     },
                     {
                         "key":  "planning-187",
                         "legalEntityId":  "fc67db5d-45ed-4644-a507-a40ecd9994b2",
                         "name":  "Kirklees Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/187"
                                          ]
                     },
                     {
                         "key":  "planning-195",
                         "legalEntityId":  "a7feafff-a347-4c85-8656-169875a689ad",
                         "name":  "Leeds City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/195"
                                          ]
                     },
                     {
                         "key":  "planning-370",
                         "legalEntityId":  "9b0fb1fb-1c56-4457-8af3-df326b9f98e6",
                         "name":  "Wakefield Metropolitan District Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/370"
                                          ]
                     },
                     {
                         "key":  "planning-142",
                         "legalEntityId":  "06c0ed0d-3e50-44af-87fd-974211357055",
                         "name":  "Gateshead Metropolitan Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/142"
                                          ]
                     },
                     {
                         "key":  "planning-228",
                         "legalEntityId":  "c8c3ec0b-e506-4584-83b4-8bc4dc3ff171",
                         "name":  "Newcastle City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/228"
                                          ]
                     },
                     {
                         "key":  "planning-242",
                         "legalEntityId":  "5034f523-bde4-4997-b61f-30853654a477",
                         "name":  "North Tyneside Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/242"
                                          ]
                     },
                     {
                         "key":  "planning-325",
                         "legalEntityId":  "a6ec94a0-0cea-404e-ba9a-09c01b9f11e8",
                         "name":  "South Tyneside Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/325"
                                          ]
                     },
                     {
                         "key":  "planning-303",
                         "legalEntityId":  "89b5e4f6-95eb-4a8f-854c-17c91059db2d",
                         "name":  "Sunderland City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/303"
                                          ]
                     },
                     {
                         "key":  "planning-178",
                         "legalEntityId":  "673cbcfa-6f5b-4fab-b24c-7cf3009e88fc",
                         "name":  "Council of the Isles of Scilly",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/178"
                                          ]
                     },
                     {
                         "key":  "wales-660",
                         "legalEntityId":  "db6491ce-a480-46c0-ae1a-f91303f671e8",
                         "name":  "Isle of Anglesey County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-661",
                         "legalEntityId":  "dea03165-a419-45c1-bbe8-894ab6602408",
                         "name":  "Gwynedd Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-662",
                         "legalEntityId":  "f1006fd8-7b85-42c7-bdca-469cc97fcba4",
                         "name":  "Conwy County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-663",
                         "legalEntityId":  "3309c091-6209-4bd2-81f3-e953e66624cb",
                         "name":  "Denbighshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-664",
                         "legalEntityId":  "f719db8a-a59c-4839-9eb8-4113ec0f5d0c",
                         "name":  "Flintshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-665",
                         "legalEntityId":  "e0400e07-fa7f-46c5-bf78-d5bb2475f3ac",
                         "name":  "Wrexham County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-666",
                         "legalEntityId":  "332c38fc-04d0-4f39-bc8e-b0f72c76bd43",
                         "name":  "Powys County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-667",
                         "legalEntityId":  "187c7041-14d8-4051-a649-d77ff5b10904",
                         "name":  "Ceredigion County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-668",
                         "legalEntityId":  "5ff98f3d-075e-4f15-a044-479c7d59d299",
                         "name":  "Pembrokeshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-669",
                         "legalEntityId":  "44258f9e-c5ca-4f47-826e-ea4448dc7b39",
                         "name":  "Carmarthenshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-670",
                         "legalEntityId":  "7c636518-736e-4660-a6bf-38cfcf2c9f39",
                         "name":  "Swansea Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-671",
                         "legalEntityId":  "a03546d3-1adf-445e-b96e-9a25fc2b92f9",
                         "name":  "Neath Port Talbot County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-672",
                         "legalEntityId":  "4dfd7688-147b-47b3-b883-e41426f22414",
                         "name":  "Bridgend County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-673",
                         "legalEntityId":  "8b0462a5-9181-4529-8769-aca7ba890465",
                         "name":  "Vale of Glamorgan Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-674",
                         "legalEntityId":  "cc3e154a-d2cb-4d25-9c3a-707887952b9b",
                         "name":  "Rhondda Cynon Taf County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-675",
                         "legalEntityId":  "4f8da841-6ab3-46e6-a645-0847978e78e2",
                         "name":  "Merthyr Tydfil County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-676",
                         "legalEntityId":  "e1de73cc-6c38-46d9-b9b9-0121f2a0bdf7",
                         "name":  "Caerphilly County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-677",
                         "legalEntityId":  "2d4707c3-cf6a-4990-8606-bf1c614e1339",
                         "name":  "Blaenau Gwent County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-678",
                         "legalEntityId":  "980fb43b-e022-4c74-974f-491a624704e5",
                         "name":  "Torfaen County Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-679",
                         "legalEntityId":  "0e8b54ba-0e91-4a63-8f9d-15a3720a4263",
                         "name":  "Monmouthshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "wales-680",
                         "legalEntityId":  "cc753e92-609b-4670-b990-9e54bd98759a",
                         "name":  "Newport City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.gov.wales/find-your-local-planning-authority"
                                          ]
                     },
                     {
                         "key":  "planning-38",
                         "legalEntityId":  "2753d56d-7daa-4111-bc63-f5b7470035bb",
                         "name":  "Bath and North East Somerset Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/38"
                                          ]
                     },
                     {
                         "key":  "planning-66",
                         "legalEntityId":  "deaf4026-684d-452c-b80c-ed5a9db7ade2",
                         "name":  "Bristol City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/66"
                                          ]
                     },
                     {
                         "key":  "planning-238",
                         "legalEntityId":  "51fadc3a-a181-43de-b550-52aa96da3e9c",
                         "name":  "North Somerset Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/238"
                                          ]
                     },
                     {
                         "key":  "planning-291",
                         "legalEntityId":  "c155281c-f98b-41bc-bb1a-1c2d8b044491",
                         "name":  "South Gloucestershire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/291"
                                          ]
                     },
                     {
                         "key":  "planning-172",
                         "legalEntityId":  "e7bf23da-dfb1-464a-843c-24a483893614",
                         "name":  "Hartlepool Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/172"
                                          ]
                     },
                     {
                         "key":  "planning-210",
                         "legalEntityId":  "7fd1ea14-0082-4dc3-b57b-b0b18b83776d",
                         "name":  "Middlesbrough Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/210"
                                          ]
                     },
                     {
                         "key":  "planning-259",
                         "legalEntityId":  "4c5b6bf7-ffb5-4cf9-ac1f-874721ea2a03",
                         "name":  "Redcar and Cleveland Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/259"
                                          ]
                     },
                     {
                         "key":  "planning-323",
                         "legalEntityId":  "a2e945f6-5f41-45b0-830b-f8c31901f5f5",
                         "name":  "Stockton-on-Tees Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/323"
                                          ]
                     },
                     {
                         "key":  "planning-185",
                         "legalEntityId":  "77a62ab9-ad2a-4a1e-9afe-4ffd731a0439",
                         "name":  "Hull City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/185"
                                          ]
                     },
                     {
                         "key":  "planning-131",
                         "legalEntityId":  "fa59d5bd-98f6-4a50-8082-2e7151bb13b8",
                         "name":  "East Riding of Yorkshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/131"
                                          ]
                     },
                     {
                         "key":  "planning-227",
                         "legalEntityId":  "26eeaff9-c310-43db-ad82-4c0bfda460b8",
                         "name":  "North East Lincolnshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/227"
                                          ]
                     },
                     {
                         "key":  "planning-234",
                         "legalEntityId":  "c2911c7b-31b4-44d7-8eab-2c65fcec2d92",
                         "name":  "North Lincolnshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/234"
                                          ]
                     },
                     {
                         "key":  "planning-10004",
                         "legalEntityId":  "53c392d9-9d44-4c5d-bf03-b2c39df95953",
                         "name":  "North Yorkshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/10004",
                                              "https://www.legislation.gov.uk/uksi/2022/328/made"
                                          ]
                     },
                     {
                         "key":  "planning-395",
                         "legalEntityId":  "fb889851-0b87-4fce-b606-bf250ef492a3",
                         "name":  "City of York Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/395"
                                          ]
                     },
                     {
                         "key":  "planning-204",
                         "legalEntityId":  "2cc7068d-e2c1-4f89-bcf7-d254640fccce",
                         "name":  "Luton Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/204"
                                          ]
                     },
                     {
                         "key":  "planning-76",
                         "legalEntityId":  "6fa0fa20-9beb-447f-bb7e-c55064758477",
                         "name":  "Central Bedfordshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/76"
                                          ]
                     },
                     {
                         "key":  "planning-215",
                         "legalEntityId":  "67b5f616-39fe-4b31-b116-924192c6859c",
                         "name":  "Milton Keynes City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/215"
                                          ]
                     },
                     {
                         "key":  "planning-105",
                         "legalEntityId":  "00081acf-dd3a-41c1-90d9-6be0dda47be2",
                         "name":  "Derbyshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/105"
                                          ]
                     },
                     {
                         "key":  "planning-107",
                         "legalEntityId":  "0604190a-2422-4c72-90b7-5684714a59ac",
                         "name":  "Derby City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/107"
                                          ]
                     },
                     {
                         "key":  "planning-110",
                         "legalEntityId":  "1b00df3e-1b56-4574-9bf9-cfd920c1e468",
                         "name":  "Dorset County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2019-04-01",
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/110",
                                              "https://www.legislation.gov.uk/uksi/2018/648/made"
                                          ]
                     },
                     {
                         "key":  "planning-254",
                         "legalEntityId":  "b522b97d-8d52-4b79-bf36-bf671af9336a",
                         "name":  "Borough of Poole",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2019-04-01",
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/254",
                                              "https://www.legislation.gov.uk/uksi/2018/648/made"
                                          ]
                     },
                     {
                         "key":  "planning-47",
                         "legalEntityId":  "2f9a996e-ad57-4f99-8f3e-2ce482a1927f",
                         "name":  "Bournemouth Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2019-04-01",
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/47",
                                              "https://www.legislation.gov.uk/uksi/2018/648/made"
                                          ]
                     },
                     {
                         "key":  "planning-112",
                         "legalEntityId":  "d5606470-d7c8-4ba5-9756-7a9895ebc1fd",
                         "name":  "Dorset Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/112"
                                          ]
                     },
                     {
                         "key":  "planning-54",
                         "legalEntityId":  "339df911-4d26-4c96-9952-39e09d8d3e16",
                         "name":  "Bournemouth, Christchurch and Poole Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/54"
                                          ]
                     },
                     {
                         "key":  "planning-114",
                         "legalEntityId":  "9bc31c3b-a426-4c3b-aa93-9857e76a029c",
                         "name":  "Durham County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/114"
                                          ]
                     },
                     {
                         "key":  "planning-102",
                         "legalEntityId":  "bbeb4921-d158-41b8-bc3f-cb69e816e97a",
                         "name":  "Darlington Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/102"
                                          ]
                     },
                     {
                         "key":  "planning-135",
                         "legalEntityId":  "22743a4f-933c-4f60-ba3b-514714ce8752",
                         "name":  "East Sussex County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/135"
                                          ]
                     },
                     {
                         "key":  "planning-49",
                         "legalEntityId":  "b28aa95b-78f3-43b0-88cb-eb3059f8d6e9",
                         "name":  "Brighton and Hove City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/49"
                                          ]
                     },
                     {
                         "key":  "planning-157",
                         "legalEntityId":  "e05aa0c3-07e2-45bd-a9ee-fd2e1e7ec3e2",
                         "name":  "Hampshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/157"
                                          ]
                     },
                     {
                         "key":  "planning-255",
                         "legalEntityId":  "025bb820-d1f3-4453-86b8-9f38b5215eee",
                         "name":  "Portsmouth City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/255"
                                          ]
                     },
                     {
                         "key":  "planning-318",
                         "legalEntityId":  "93ae56c8-97e3-4329-aa89-fb1aeb55b97d",
                         "name":  "Southampton City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/318"
                                          ]
                     },
                     {
                         "key":  "planning-196",
                         "legalEntityId":  "39ef0d98-239c-4f8f-9b5a-d8678df8c398",
                         "name":  "Leicestershire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/196"
                                          ]
                     },
                     {
                         "key":  "planning-193",
                         "legalEntityId":  "975790b4-4ee9-4441-a221-0542a7643960",
                         "name":  "Leicester City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/193"
                                          ]
                     },
                     {
                         "key":  "planning-276",
                         "legalEntityId":  "cc9bd538-c4e9-4d85-bf7b-71f1df6edc23",
                         "name":  "Rutland County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/276"
                                          ]
                     },
                     {
                         "key":  "planning-322",
                         "legalEntityId":  "dc951090-305e-42e5-aaa3-5ebccd8ef9f7",
                         "name":  "Staffordshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/322"
                                          ]
                     },
                     {
                         "key":  "planning-316",
                         "legalEntityId":  "78ccc4b3-472c-4e62-9d53-9bded5d55fe3",
                         "name":  "Stoke-on-Trent City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/316"
                                          ]
                     },
                     {
                         "key":  "planning-368",
                         "legalEntityId":  "5ef4014b-53b5-4283-95d9-02a053ecee56",
                         "name":  "Wiltshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/368"
                                          ]
                     },
                     {
                         "key":  "planning-328",
                         "legalEntityId":  "b1de0c81-1379-4d63-809d-ff0776e9290a",
                         "name":  "Swindon Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/328"
                                          ]
                     },
                     {
                         "key":  "planning-57",
                         "legalEntityId":  "f23d827d-4352-4a1e-ae6c-29d10933bec9",
                         "name":  "Bracknell Forest Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/57"
                                          ]
                     },
                     {
                         "key":  "planning-377",
                         "legalEntityId":  "9b0cbf0f-1631-4130-a947-614ee98dc9e0",
                         "name":  "Royal Borough of Windsor and Maidenhead",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/377"
                                          ]
                     },
                     {
                         "key":  "planning-358",
                         "legalEntityId":  "b36730b2-e5cb-4c99-8f59-735407239472",
                         "name":  "West Berkshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/358"
                                          ]
                     },
                     {
                         "key":  "planning-262",
                         "legalEntityId":  "fab48b2f-1c2e-4ced-a086-c500ac4df2d5",
                         "name":  "Reading Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/262"
                                          ]
                     },
                     {
                         "key":  "planning-302",
                         "legalEntityId":  "cdd84a97-ddf2-4fbb-a7f2-d18b16870e62",
                         "name":  "Slough Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/302"
                                          ]
                     },
                     {
                         "key":  "planning-380",
                         "legalEntityId":  "2ac7c2b6-53da-440a-a313-41c78eb35ad6",
                         "name":  "Wokingham Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/380"
                                          ]
                     },
                     {
                         "key":  "planning-71",
                         "legalEntityId":  "bad2d713-bd8e-4c56-9435-ac404e51109a",
                         "name":  "Cambridgeshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/71"
                                          ]
                     },
                     {
                         "key":  "planning-257",
                         "legalEntityId":  "b952d053-4fe3-4a17-bb21-8c1578788b48",
                         "name":  "Peterborough City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/257"
                                          ]
                     },
                     {
                         "key":  "historic-875",
                         "legalEntityId":  "fcf0f52a-1c8a-4090-a361-bcebfe4f6986",
                         "name":  "Cheshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2009-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/2008/634/made"
                                          ]
                     },
                     {
                         "key":  "planning-156",
                         "legalEntityId":  "de79e58e-3465-45fa-8168-5f9f1ad00232",
                         "name":  "Halton Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/156"
                                          ]
                     },
                     {
                         "key":  "planning-385",
                         "legalEntityId":  "2252b68e-9ecd-4199-bd4f-ba1961a25fc5",
                         "name":  "Warrington Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/385"
                                          ]
                     },
                     {
                         "key":  "planning-108",
                         "legalEntityId":  "5fe408d9-fb14-4acf-999d-f8caa9098401",
                         "name":  "Devon County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/108"
                                          ]
                     },
                     {
                         "key":  "planning-253",
                         "legalEntityId":  "5827756d-86e3-4de5-8469-3f283f7720c4",
                         "name":  "Plymouth City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/253"
                                          ]
                     },
                     {
                         "key":  "planning-344",
                         "legalEntityId":  "ef858f6b-3d2d-4d2a-a458-6e855b6aca27",
                         "name":  "Torbay Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/344"
                                          ]
                     },
                     {
                         "key":  "planning-133",
                         "legalEntityId":  "d58456a8-eb8a-4d44-bd48-9611fff6b332",
                         "name":  "Essex County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/133"
                                          ]
                     },
                     {
                         "key":  "planning-308",
                         "legalEntityId":  "b360b238-6c52-4832-9043-6233078322b2",
                         "name":  "Southend-on-Sea Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/308"
                                          ]
                     },
                     {
                         "key":  "planning-343",
                         "legalEntityId":  "324b4c97-a6f7-42b1-a0bb-691448804347",
                         "name":  "Thurrock Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/343"
                                          ]
                     },
                     {
                         "key":  "planning-164",
                         "legalEntityId":  "4dfdecda-ac8c-4253-abce-0354105dcd9a",
                         "name":  "Herefordshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/164"
                                          ]
                     },
                     {
                         "key":  "planning-381",
                         "legalEntityId":  "49d316d6-6cc0-45f3-a869-8380cea33cf5",
                         "name":  "Worcestershire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/381"
                                          ]
                     },
                     {
                         "key":  "planning-212",
                         "legalEntityId":  "705c1c08-2b8d-48fb-9fae-52ee96575424",
                         "name":  "Medway Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/212"
                                          ]
                     },
                     {
                         "key":  "planning-191",
                         "legalEntityId":  "bbd501c2-2def-4e0c-b22a-ceb523d5ab56",
                         "name":  "Lancashire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/191"
                                          ]
                     },
                     {
                         "key":  "planning-39",
                         "legalEntityId":  "bc6f073b-9831-466b-8488-b97fbf19f2b4",
                         "name":  "Blackburn with Darwen Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/39"
                                          ]
                     },
                     {
                         "key":  "planning-55",
                         "legalEntityId":  "f8e65d35-b2db-4c0c-9f32-9069cf5525d0",
                         "name":  "Blackpool Borough Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/55"
                                          ]
                     },
                     {
                         "key":  "planning-241",
                         "legalEntityId":  "5fb139ce-a696-4ac2-ba3a-445b361c206a",
                         "name":  "Nottinghamshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/241"
                                          ]
                     },
                     {
                         "key":  "planning-231",
                         "legalEntityId":  "1f7e5cff-981d-4a19-b175-7976651532a0",
                         "name":  "Nottingham City Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/231"
                                          ]
                     },
                     {
                         "key":  "planning-297",
                         "legalEntityId":  "64f34b7e-3413-4bcf-817a-c8024a243b32",
                         "name":  "Shropshire Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/297"
                                          ]
                     },
                     {
                         "key":  "planning-340",
                         "legalEntityId":  "4c61a1bf-474a-4530-9e9b-783f74eef813",
                         "name":  "Telford \u0026 Wrekin Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/340"
                                          ]
                     },
                     {
                         "key":  "planning-79",
                         "legalEntityId":  "6f9bc24c-f6ca-4cbe-9946-8eeb13fc4884",
                         "name":  "Cheshire East Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/79",
                                              "https://www.legislation.gov.uk/uksi/2008/634/made"
                                          ]
                     },
                     {
                         "key":  "planning-87",
                         "legalEntityId":  "c6224d1d-e1dd-44f2-b9b4-79c6b57aab94",
                         "name":  "Cheshire West and Chester Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/87",
                                              "https://www.legislation.gov.uk/uksi/2008/634/made"
                                          ]
                     },
                     {
                         "key":  "historic-901",
                         "legalEntityId":  "f8cd82a7-4c45-483b-9ba6-75d46fff8ab6",
                         "name":  "Avon County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "1996-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1995/493/made"
                                          ]
                     },
                     {
                         "key":  "historic-903",
                         "legalEntityId":  "ea046f10-de23-4dda-b3bf-2ca12e876bf2",
                         "name":  "Berkshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "1998-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1996/1879/made"
                                          ]
                     },
                     {
                         "key":  "historic-907",
                         "legalEntityId":  "3944a193-a6f9-4a9a-aad6-219c83ff71ff",
                         "name":  "Cleveland County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "1996-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1995/187/made"
                                          ]
                     },
                     {
                         "key":  "planning-92",
                         "legalEntityId":  "6c429195-ac5d-4622-843c-fe13aedbc0e0",
                         "name":  "Cornwall Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/92"
                                          ]
                     },
                     {
                         "key":  "planning-89",
                         "legalEntityId":  "052e2cf5-ebd4-4a10-af22-01dd41afe5c7",
                         "name":  "Cumbria County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "2023-04-01",
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/89",
                                              "https://www.legislation.gov.uk/uksi/2022/331/made"
                                          ]
                     },
                     {
                         "key":  "planning-146",
                         "legalEntityId":  "c0bab65a-1dda-451f-9012-638ae1078ebe",
                         "name":  "Gloucestershire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/146"
                                          ]
                     },
                     {
                         "key":  "historic-918",
                         "legalEntityId":  "dc82f36a-c010-405b-ac23-985fc21c7cb3",
                         "name":  "Hereford and Worcester County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "1998-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1996/1867/made"
                                          ]
                     },
                     {
                         "key":  "planning-173",
                         "legalEntityId":  "df867651-16f1-4266-91f9-4509f3a9ac50",
                         "name":  "Hertfordshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/173"
                                          ]
                     },
                     {
                         "key":  "historic-920",
                         "legalEntityId":  "97939759-3e3b-4c4a-a2b4-9ff9ebbc145c",
                         "name":  "Humberside County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  "1996-04-01",
                         "evidenceUrls":  [
                                              "https://www.legislation.gov.uk/uksi/1995/600/made"
                                          ]
                     },
                     {
                         "key":  "planning-179",
                         "legalEntityId":  "35d541a2-f11c-4778-99e8-4d779bd9da62",
                         "name":  "Isle of Wight Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/179"
                                          ]
                     },
                     {
                         "key":  "planning-201",
                         "legalEntityId":  "6b2e2c44-71c7-4ab6-800c-7202af3a9df3",
                         "name":  "Lincolnshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/201"
                                          ]
                     },
                     {
                         "key":  "planning-230",
                         "legalEntityId":  "a95ba826-f1eb-4c64-80a2-9f147d9a4a7f",
                         "name":  "Norfolk County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/230"
                                          ]
                     },
                     {
                         "key":  "planning-220",
                         "legalEntityId":  "de51de93-8ce1-49e2-8740-929dcc6cfccf",
                         "name":  "Northumberland County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/220"
                                          ]
                     },
                     {
                         "key":  "planning-250",
                         "legalEntityId":  "ba306a61-57b7-401a-891a-21302c0debf9",
                         "name":  "Oxfordshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/250"
                                          ]
                     },
                     {
                         "key":  "planning-10003",
                         "legalEntityId":  "fbd8faf4-3dbe-4410-81c0-ce0891128d5a",
                         "name":  "Somerset Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/10003",
                                              "https://www.legislation.gov.uk/uksi/2022/329/article/3/made"
                                          ]
                     },
                     {
                         "key":  "planning-289",
                         "legalEntityId":  "1a88dac3-1035-481a-89e9-a53036c47a51",
                         "name":  "Suffolk County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/289"
                                          ]
                     },
                     {
                         "key":  "planning-312",
                         "legalEntityId":  "30783fab-3dcc-4091-b26a-af8907c0dfd1",
                         "name":  "Surrey County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/312"
                                          ]
                     },
                     {
                         "key":  "planning-354",
                         "legalEntityId":  "a1e1223a-8442-424c-8b9f-59714899a9b0",
                         "name":  "Warwickshire County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/354"
                                          ]
                     },
                     {
                         "key":  "planning-389",
                         "legalEntityId":  "cf576508-e284-4938-9c4d-ea3439e92f75",
                         "name":  "West Sussex County Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/389"
                                          ]
                     },
                     {
                         "key":  "planning-10000",
                         "legalEntityId":  "1c20b22f-1f5c-41d6-a3ff-3696e4522a15",
                         "name":  "Cumberland Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/10000",
                                              "https://www.legislation.gov.uk/uksi/2022/331/made"
                                          ]
                     },
                     {
                         "key":  "planning-10001",
                         "legalEntityId":  "41272cc4-45fc-499e-bf6c-ffe78ce50b9b",
                         "name":  "Westmorland and Furness Council",
                         "legalEntityTypeId":  9,
                         "incorporationDate":  null,
                         "dissolutionDate":  null,
                         "evidenceUrls":  [
                                              "https://www.planning.data.gov.uk/entity/10001",
                                              "https://www.legislation.gov.uk/uksi/2022/331/made"
                                          ]
                     }
                 ],
    "areas":  [
                  {
                      "areaCode":  201,
                      "areaName":  "City of London",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "22188ad3-5b9e-41e4-8c69-384d892075e6",
                                          "councilId":  "e1a6327a-d009-4188-9e1b-7024a720b88f",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  202,
                      "areaName":  "Camden",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "9e68bebb-561d-45b5-9404-0c7aa1ae2075",
                                          "councilId":  "b086cfb6-8e69-41bd-aabb-7c8280e0303c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  203,
                      "areaName":  "Greenwich",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "7c33384f-61a2-4f35-ac6a-fd4e3395be55",
                                          "councilId":  "b59eda0d-f6e0-4ad9-8b0b-ac627e4025aa",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  204,
                      "areaName":  "Hackney",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "14177ffc-bb4b-4977-bfa9-baf11f4474c6",
                                          "councilId":  "81c75ae1-8301-4525-a050-6955bdfa4779",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  205,
                      "areaName":  "Hammersmith and Fulham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "469279e6-c539-45c9-9629-507667ddc8fb",
                                          "councilId":  "287bdf12-6aef-4594-a075-78925c23bba6",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  206,
                      "areaName":  "Islington",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "eb7d56e8-a6a2-4b0d-b096-733d749ae302",
                                          "councilId":  "541af47a-2e3e-4d54-a5d7-6cea57348f64",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  207,
                      "areaName":  "Kensington and Chelsea",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "3e614576-cd6d-42d1-abe0-c578b7de799f",
                                          "councilId":  "1a64cadb-fa10-49fe-bb99-3d2bfcfa0eee",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  208,
                      "areaName":  "Lambeth",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "31192324-3797-4260-bc32-136bfc85a95a",
                                          "councilId":  "f968439b-71db-4cb2-b232-1e7dbd92ecd1",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  209,
                      "areaName":  "Lewisham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e4390ff3-3247-46c6-b4bb-f15b8cfbcbe2",
                                          "councilId":  "ae59b13a-8127-4417-83e4-9f7b677bf46f",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  210,
                      "areaName":  "Southwark",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "5678925e-3e64-4ed4-9141-5feb3a3b8424",
                                          "councilId":  "ee74e081-08c0-4a4b-b835-a777a0bf3da2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  211,
                      "areaName":  "Tower Hamlets",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "4a589292-ea90-4c7d-a346-0fdfd170af7e",
                                          "councilId":  "05bbf16c-664d-43de-82d9-127106fb01bf",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  212,
                      "areaName":  "Wandsworth",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1e87890c-55e6-412e-a247-51a41821e582",
                                          "councilId":  "fba0b2b9-b081-4a9a-9998-1f288138b0f4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  213,
                      "areaName":  "Westminster",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "c443a31d-cc09-4651-999c-03ffd8ddcafa",
                                          "councilId":  "a4f836d5-158f-4643-8ad1-55820a6d02f3",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  301,
                      "areaName":  "Barking and Dagenham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "4e754ac0-b8bd-4e63-8a85-dbe77b682ff9",
                                          "councilId":  "2a01be7d-4171-45f3-982d-e6f4c7fb6d08",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  302,
                      "areaName":  "Barnet",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "262ee09c-094a-48d1-b692-88806f6e0ece",
                                          "councilId":  "b418bcfb-b7a1-4e06-8fc8-abefb368e2a8",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  303,
                      "areaName":  "Bexley",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "efd5e4d5-83cd-483c-80d2-e77de4b35d1a",
                                          "councilId":  "c0f0dc1e-240a-44e0-a0d1-85557ea41bd4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  304,
                      "areaName":  "Brent",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "d58aaaa8-f5c4-4331-9e45-8638d2b44051",
                                          "councilId":  "a36e0503-0257-49c0-b2fe-fede9f990140",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  305,
                      "areaName":  "Bromley",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "28f5227b-7b68-4ec9-b822-b215e0cb5f60",
                                          "councilId":  "d292b5da-c2c8-439f-943a-b77519e48a06",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  306,
                      "areaName":  "Croydon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "dc2b2db1-f55e-48ed-8d48-a522ac4b7563",
                                          "councilId":  "5a851616-ec93-498a-aed8-b9052dd78b2f",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  307,
                      "areaName":  "Ealing",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "c1ddfcec-96d0-489c-a30a-134e65bc21ea",
                                          "councilId":  "3b1ce9a8-2ab4-4215-a778-b95a5938afd5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  308,
                      "areaName":  "Enfield",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "08b4a0ab-49b8-4807-918f-00427be54afb",
                                          "councilId":  "af753f8e-2a47-466d-8fa2-1489b8ad9823",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  309,
                      "areaName":  "Haringey",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "d5cecb12-fff1-4435-a08f-200592751b62",
                                          "councilId":  "d34624f7-95b5-4629-acf9-7aa95160f7ba",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  310,
                      "areaName":  "Harrow",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "9c7e1427-1a32-4d56-8425-debb21ddc5fb",
                                          "councilId":  "97310377-f4c9-45cd-9acc-22f14a165640",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  311,
                      "areaName":  "Havering",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "87d808b0-7ae0-41bd-8a62-15167a0f5a15",
                                          "councilId":  "682b27b6-fc2e-4734-ba33-ab96083bad02",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  312,
                      "areaName":  "Hillingdon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f8c2f78d-35a2-4af7-8ce4-8ffe543ebf32",
                                          "councilId":  "87b6ead5-d37e-48e1-a944-25b3364a3b13",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  313,
                      "areaName":  "Hounslow",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a92b12ce-cc1c-4166-a7b0-b05873cb6882",
                                          "councilId":  "d6d73dea-10eb-4b24-9cd9-e2ac8ade8e11",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  314,
                      "areaName":  "Kingston upon Thames",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "3f67a566-78f8-4317-936f-afcb8a9f74e9",
                                          "councilId":  "f019d94a-2daa-4c8d-a45f-bf9e70cc0401",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  315,
                      "areaName":  "Merton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "70421737-5242-4cd6-ba58-437ae162d24f",
                                          "councilId":  "6df12011-91bc-4df4-95cd-57f7a691cae9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  316,
                      "areaName":  "Newham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "9a27eabf-8fc0-47c3-8cc6-c876b87b5a9f",
                                          "councilId":  "e55fed18-fbb5-4218-a6e2-46fefd8999a9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  317,
                      "areaName":  "Redbridge",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "90b2a825-08dc-4286-9f27-c51025a8e460",
                                          "councilId":  "97561530-a844-49d5-b345-235c69c66ae4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  318,
                      "areaName":  "Richmond upon Thames",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "17c34561-0785-44c8-9bdf-a56936b579f6",
                                          "councilId":  "90ddde1c-9c1c-4705-8495-c38da5c137f5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  319,
                      "areaName":  "Sutton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2496caf0-0485-495d-a9a8-ecebfdd7081d",
                                          "councilId":  "eb5b0b5c-a949-4f27-87e2-47c2b20c2ab7",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  320,
                      "areaName":  "Waltham Forest",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "8fe6b81f-1e2a-4fc1-8f99-4f01aa521b01",
                                          "councilId":  "d2d454cd-322a-4885-adf8-5f5b1971c476",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  330,
                      "areaName":  "Birmingham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6d7be1de-e582-4379-82b3-52a651b7ca5f",
                                          "councilId":  "942acd8c-ef18-4af1-8d40-0dadd1eadf5b",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  331,
                      "areaName":  "Coventry",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "4f185830-9aef-4b43-8415-713b306d9853",
                                          "councilId":  "85561b92-9620-44b2-9f12-8a272704daa9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  332,
                      "areaName":  "Dudley",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b045b40c-f5a3-4259-add7-29203da70b36",
                                          "councilId":  "bdb3bf08-b740-4014-bb5c-70f05595b43b",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  333,
                      "areaName":  "Sandwell",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "712f9348-68b6-42c9-a81f-0139d6f9445f",
                                          "councilId":  "bc6bda39-2166-4720-b426-7cf7e96085c4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  334,
                      "areaName":  "Solihull",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "eb90577b-fb22-49ad-88ab-450e5b57d4e7",
                                          "councilId":  "ff00d301-1407-441c-8ec5-65271bf391ba",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  335,
                      "areaName":  "Walsall",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "cf8e81d8-500f-457f-9eac-fdbb3c9b6a97",
                                          "councilId":  "04878a1d-d789-4d14-befd-70cbd533c7b3",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  336,
                      "areaName":  "Wolverhampton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "202617f6-fffe-4975-b5b0-65b79a20144e",
                                          "councilId":  "0e11f0eb-5761-406f-b9c8-fd01a4316870",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  340,
                      "areaName":  "Knowsley",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "fb3c91af-d4c2-456b-b126-69ce8ec03111",
                                          "councilId":  "fa3df49f-fa1f-4032-b8ec-d0f263dbee59",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  341,
                      "areaName":  "Liverpool",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "26e9b014-9d16-468f-a0a5-8096f4cb7422",
                                          "councilId":  "41193d0a-bf29-494a-aaaf-05ac1ede2322",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  342,
                      "areaName":  "St. Helens",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b4cd29cf-805e-4ac3-8ff9-fbfc7e23a0b9",
                                          "councilId":  "33006a16-04f2-41a2-af19-d8a2876d6f04",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  343,
                      "areaName":  "Sefton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "5f3810c3-5e7c-4125-bdc7-d010d49bbea9",
                                          "councilId":  "b4e1b686-613c-4013-8c3e-39ccebc94d37",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  344,
                      "areaName":  "Wirral",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "648d019e-c24f-4d58-9f42-79a0dd1cd961",
                                          "councilId":  "e740c0fb-4283-437f-bda2-52aafd1a7e6a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  350,
                      "areaName":  "Bolton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1a5c3bda-103c-4f5e-8e68-6ac487ad3377",
                                          "councilId":  "e374c4f2-c99b-49a4-9449-ea94ecde7601",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  351,
                      "areaName":  "Bury",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e84bc2bc-f8c2-40a4-80eb-befcf7def6c9",
                                          "councilId":  "49707b1a-f355-43aa-a184-e2fce887d9c9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  352,
                      "areaName":  "Manchester",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "59ef7cc9-edfc-4102-af49-3bbdc828fcc7",
                                          "councilId":  "56835c41-66a2-4764-b14b-92bb66468d42",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  353,
                      "areaName":  "Oldham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2752aff9-a48a-4da4-949c-cedb0c55a26a",
                                          "councilId":  "017b9add-c648-49b7-a4c7-65f7de7c6c25",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  354,
                      "areaName":  "Rochdale",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "44d8139c-192c-41b7-b88a-969a3b67b22a",
                                          "councilId":  "c87b6099-8be6-45c7-9d5c-433bcea32525",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  355,
                      "areaName":  "Salford",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b9549963-6ac0-4eef-a420-1a7f2cf0c986",
                                          "councilId":  "446693e4-33a8-411d-8979-0d79932e7bc4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  356,
                      "areaName":  "Stockport",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "d96696c2-c6eb-48ad-be85-19c26aa058e9",
                                          "councilId":  "5ae43dea-8870-4d5e-ad96-f5b307ad787a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  357,
                      "areaName":  "Tameside",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e91ac3ba-50fc-4274-8392-df2137cea1ef",
                                          "councilId":  "077d3abb-b97a-4cba-8774-a5858ee13eba",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  358,
                      "areaName":  "Trafford",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f818203a-743a-460f-8d73-721ff6a36c68",
                                          "councilId":  "b4503845-d24f-4dbc-a6b9-751293682f6f",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  359,
                      "areaName":  "Wigan",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "ece0f094-d7ac-4c34-97ff-85329f4de924",
                                          "councilId":  "cda5f0fb-4753-4518-928e-0e5a0eff3271",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  370,
                      "areaName":  "Barnsley",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e25fc786-37bd-4c4b-8227-667a41ff7e0c",
                                          "councilId":  "b502aae0-349b-404c-9752-c36e48ad9818",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  371,
                      "areaName":  "Doncaster",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "fd662202-1bbc-45b7-8a5b-0c14701e840a",
                                          "councilId":  "03e9b947-740c-413f-8245-823e7cc3b19b",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  372,
                      "areaName":  "Rotherham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "59d67913-b1af-46ef-81ce-d4c7909a5f28",
                                          "councilId":  "a9f081bf-24a9-45f0-90e9-8ae9b823214e",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  373,
                      "areaName":  "Sheffield",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "c804fab4-f837-4759-b69e-44a03b3e4450",
                                          "councilId":  "2db035a6-7e30-42b0-b20e-94964aec2dee",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  380,
                      "areaName":  "Bradford",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f3745ff4-f373-4aae-bcb6-c6fe7d58aec5",
                                          "councilId":  "5013072c-6e76-4a09-af30-90af79265c26",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  381,
                      "areaName":  "Calderdale",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "0ce205fe-5ac1-4951-9852-5b25357cfba5",
                                          "councilId":  "e5f200f3-b862-4aab-8bc0-3adc87d75171",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  382,
                      "areaName":  "Kirklees",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "46d7f2c5-307a-4ac0-93d2-bbd9a0f7e254",
                                          "councilId":  "fc67db5d-45ed-4644-a507-a40ecd9994b2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  383,
                      "areaName":  "Leeds",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b892c36d-a317-4257-8708-ede11bfa8bc2",
                                          "councilId":  "a7feafff-a347-4c85-8656-169875a689ad",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  384,
                      "areaName":  "Wakefield",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "103b2f56-c476-4143-b4d3-d7784d6ed825",
                                          "councilId":  "9b0fb1fb-1c56-4457-8af3-df326b9f98e6",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  390,
                      "areaName":  "Gateshead",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a7ca4080-1a2e-44df-b4a5-be4199f67148",
                                          "councilId":  "06c0ed0d-3e50-44af-87fd-974211357055",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  391,
                      "areaName":  "Newcastle upon Tyne",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "37ecaabe-c743-480f-a051-6650e380cfe5",
                                          "councilId":  "c8c3ec0b-e506-4584-83b4-8bc4dc3ff171",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  392,
                      "areaName":  "North Tyneside",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "4de74482-85a3-440c-9c2b-dd50fc09d777",
                                          "councilId":  "5034f523-bde4-4997-b61f-30853654a477",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  393,
                      "areaName":  "South Tyneside",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "353c36cc-201e-4e5b-9f7a-d1446d65ae51",
                                          "councilId":  "a6ec94a0-0cea-404e-ba9a-09c01b9f11e8",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  394,
                      "areaName":  "Sunderland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "019c049e-2f13-4cf1-9f31-64935bccf3f3",
                                          "councilId":  "89b5e4f6-95eb-4a8f-854c-17c91059db2d",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  420,
                      "areaName":  "Isles Of Scilly",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "32326126-8b2a-4830-b849-d71121f9a26a",
                                          "councilId":  "673cbcfa-6f5b-4fab-b24c-7cf3009e88fc",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  660,
                      "areaName":  "Isle of Anglesey",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2888063b-d150-45e6-a55b-754acd5d6ad4",
                                          "councilId":  "db6491ce-a480-46c0-ae1a-f91303f671e8",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  661,
                      "areaName":  "Gwynedd",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2e14e92a-bd33-475b-bc7d-42221e532d79",
                                          "councilId":  "dea03165-a419-45c1-bbe8-894ab6602408",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  662,
                      "areaName":  "Conwy",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "92ce3418-db11-4135-a7d5-c8d64ba4bea9",
                                          "councilId":  "f1006fd8-7b85-42c7-bdca-469cc97fcba4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  663,
                      "areaName":  "Denbighshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f95bc2d4-57f9-42e8-8161-4641697e0a2d",
                                          "councilId":  "3309c091-6209-4bd2-81f3-e953e66624cb",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  664,
                      "areaName":  "Flintshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b3d3d143-80d2-42b8-b3ca-795c6c1d670a",
                                          "councilId":  "f719db8a-a59c-4839-9eb8-4113ec0f5d0c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  665,
                      "areaName":  "Wrexham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6f872a7f-8826-40ac-84a6-9ffef846b2d2",
                                          "councilId":  "e0400e07-fa7f-46c5-bf78-d5bb2475f3ac",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  666,
                      "areaName":  "Powys",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "8e8400fa-64dd-414e-8969-92f639ba30b9",
                                          "councilId":  "332c38fc-04d0-4f39-bc8e-b0f72c76bd43",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  667,
                      "areaName":  "Ceredigion",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "63495093-d848-437b-b1df-7da017a80c15",
                                          "councilId":  "187c7041-14d8-4051-a649-d77ff5b10904",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  668,
                      "areaName":  "Pembrokeshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f270b8b7-2eac-4641-8e8b-69f1b3307cdf",
                                          "councilId":  "5ff98f3d-075e-4f15-a044-479c7d59d299",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  669,
                      "areaName":  "Carmarthenshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f426e9a9-baeb-4e1e-8a5c-de51c3f1bc05",
                                          "councilId":  "44258f9e-c5ca-4f47-826e-ea4448dc7b39",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  670,
                      "areaName":  "Swansea",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "0c260aed-fb0c-43a0-b68d-6ed812008ce9",
                                          "councilId":  "7c636518-736e-4660-a6bf-38cfcf2c9f39",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  671,
                      "areaName":  "Neath Port Talbot",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f88deb59-12e4-4a3d-98fd-45aae1854712",
                                          "councilId":  "a03546d3-1adf-445e-b96e-9a25fc2b92f9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  672,
                      "areaName":  "Bridgend",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "3bb3b2ad-e689-406b-9213-5761dec5cb35",
                                          "councilId":  "4dfd7688-147b-47b3-b883-e41426f22414",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  673,
                      "areaName":  "Vale of Glamorgan",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6f997d49-9fe3-4ca3-9766-231075c9ddf4",
                                          "councilId":  "8b0462a5-9181-4529-8769-aca7ba890465",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  674,
                      "areaName":  "Rhondda Cynon Taf",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "92de4e00-1b2e-470f-8044-878d7454be08",
                                          "councilId":  "cc3e154a-d2cb-4d25-9c3a-707887952b9b",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  675,
                      "areaName":  "Merthyr Tydfil",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a7066660-a749-438f-ba7a-87fbdd3c5e2c",
                                          "councilId":  "4f8da841-6ab3-46e6-a645-0847978e78e2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  676,
                      "areaName":  "Caerphilly",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "9aff9f4e-fbfc-445a-bc2e-6c01ecde4f08",
                                          "councilId":  "e1de73cc-6c38-46d9-b9b9-0121f2a0bdf7",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  677,
                      "areaName":  "Blaenau Gwent",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "93cb8783-9c95-41a0-9ded-f449e6e30280",
                                          "councilId":  "2d4707c3-cf6a-4990-8606-bf1c614e1339",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  678,
                      "areaName":  "Torfaen",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b4792b2f-fe25-48e6-bb2f-4d1a2251338e",
                                          "councilId":  "980fb43b-e022-4c74-974f-491a624704e5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  679,
                      "areaName":  "Monmouthshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "30458455-f09a-44e6-bbaa-09b366913204",
                                          "councilId":  "0e8b54ba-0e91-4a63-8f9d-15a3720a4263",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  680,
                      "areaName":  "Newport",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "0985e368-6f73-4fa2-86e8-23828dcd127e",
                                          "councilId":  "cc753e92-609b-4670-b990-9e54bd98759a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  681,
                      "areaName":  "Cardiff",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "8f32ee7c-f167-45df-b092-53c6d407847d",
                                          "councilId":  "3f20db79-36c9-4313-a9af-1420703adb73",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  800,
                      "areaName":  "Bath and North East Somerset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "d353f342-21b4-4a00-bf05-e4966f316341",
                                          "councilId":  "2753d56d-7daa-4111-bc63-f5b7470035bb",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  801,
                      "areaName":  "Bristol, City of",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b9a41bc9-ffc2-41d2-8742-fdfd925a06a0",
                                          "councilId":  "deaf4026-684d-452c-b80c-ed5a9db7ade2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  802,
                      "areaName":  "North Somerset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2fc9755d-e1ab-4133-a2af-50abdeb45a77",
                                          "councilId":  "51fadc3a-a181-43de-b550-52aa96da3e9c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  803,
                      "areaName":  "South Gloucestershire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2c5d646e-fe30-4163-a478-45f6dc2a54e3",
                                          "councilId":  "c155281c-f98b-41bc-bb1a-1c2d8b044491",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  805,
                      "areaName":  "Hartlepool",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e592c4cb-ab4f-40e8-ac35-448a9cfb9fd4",
                                          "councilId":  "e7bf23da-dfb1-464a-843c-24a483893614",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  806,
                      "areaName":  "Middlesbrough",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "9d366fd4-1c26-4e23-af92-cf8a68995a59",
                                          "councilId":  "7fd1ea14-0082-4dc3-b57b-b0b18b83776d",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  807,
                      "areaName":  "Redcar and Cleveland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "376f577b-3932-44c4-b324-2538a701d487",
                                          "councilId":  "4c5b6bf7-ffb5-4cf9-ac1f-874721ea2a03",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  808,
                      "areaName":  "Stockton-on-Tees",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "27353d83-6fcf-4966-9747-309b9b97876a",
                                          "councilId":  "a2e945f6-5f41-45b0-830b-f8c31901f5f5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  810,
                      "areaName":  "Kingston upon Hull, City of",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6440ca32-e188-41a4-9ffc-8aa393e85452",
                                          "councilId":  "77a62ab9-ad2a-4a1e-9afe-4ffd731a0439",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  811,
                      "areaName":  "East Riding of Yorkshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "cbda95ec-69bf-43c0-87ac-6bf5064f8b4e",
                                          "councilId":  "fa59d5bd-98f6-4a50-8082-2e7151bb13b8",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  812,
                      "areaName":  "North East Lincolnshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "55df8a39-8458-40ad-bac4-9a927044aa6c",
                                          "councilId":  "26eeaff9-c310-43db-ad82-4c0bfda460b8",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  813,
                      "areaName":  "North Lincolnshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2b4c0cf4-042c-466d-8823-1c3741ecfb54",
                                          "councilId":  "c2911c7b-31b4-44d7-8eab-2c65fcec2d92",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  815,
                      "areaName":  "North Yorkshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates. The county council continued as the unitary council; no new legal identity is created.",
                      "periods":  [
                                      {
                                          "periodId":  "b7083685-1255-43fb-ad3a-2f01b3a431b9",
                                          "councilId":  "53c392d9-9d44-4c5d-bf03-b2c39df95953",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  816,
                      "areaName":  "York",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6810a09e-5fc5-40c1-a7ca-05aaf0cabbdd",
                                          "councilId":  "fb889851-0b87-4fce-b606-bf250ef492a3",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  820,
                      "areaName":  "Pre LGR (2009) Bedfordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "a8d3d3ec-2cb0-450e-9848-57df1b406d62",
                                          "councilId":  "f36d53bd-7d85-4040-af96-d22cff0ef708",
                                          "startDate":  null,
                                          "endDate":  "2009-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  821,
                      "areaName":  "Luton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e5000980-c3ee-4f54-a53b-2c3e657271c4",
                                          "councilId":  "2cc7068d-e2c1-4f89-bcf7-d254640fccce",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  822,
                      "areaName":  "Bedford",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "09fdab57-6bdc-4b76-be44-6996a39246b3",
                                          "councilId":  "3802ccd1-0803-4817-bfc8-5188ccbf06e2",
                                          "startDate":  "2009-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  823,
                      "areaName":  "Central Bedfordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b39a1c36-9634-4034-9903-e91fad345b9b",
                                          "councilId":  "6fa0fa20-9beb-447f-bb7e-c55064758477",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  825,
                      "areaName":  "Buckinghamshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "78773f8b-e30e-47b5-91ef-6feaa2ffd634",
                                          "councilId":  "5b5721c4-9f88-44cb-9302-e6130e8ed6e6",
                                          "startDate":  null,
                                          "endDate":  "2020-04-01",
                                          "isCurrent":  false
                                      },
                                      {
                                          "periodId":  "eff9595a-f7e0-4a7c-aca3-b6232f2e02ed",
                                          "councilId":  "e4636164-5024-41ae-a628-fdda61a7ce3f",
                                          "startDate":  "2020-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  826,
                      "areaName":  "Milton Keynes",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1cde2a1b-e6a8-4665-b471-a4b7aec68c43",
                                          "councilId":  "67b5f616-39fe-4b31-b116-924192c6859c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  830,
                      "areaName":  "Derbyshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "548470ac-50d4-4f0c-975f-6c9275798cdb",
                                          "councilId":  "00081acf-dd3a-41c1-90d9-6be0dda47be2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  831,
                      "areaName":  "Derby",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "57868f69-4141-409b-8c4c-2b5384f1a1de",
                                          "councilId":  "0604190a-2422-4c72-90b7-5684714a59ac",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  835,
                      "areaName":  "Pre-LGR 2019 Dorset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "11da55b4-9e64-4f21-8a17-528b83e6fa9a",
                                          "councilId":  "1b00df3e-1b56-4574-9bf9-cfd920c1e468",
                                          "startDate":  null,
                                          "endDate":  "2019-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  836,
                      "areaName":  "Pre-LGR 2019 Poole",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a1b800b0-c7e9-4fd3-bb64-8b1e3f57fb62",
                                          "councilId":  "b522b97d-8d52-4b79-bf36-bf671af9336a",
                                          "startDate":  null,
                                          "endDate":  "2019-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  837,
                      "areaName":  "Pre-LGR 2019 Bournemouth",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "c1b62fc8-9836-4181-8d2b-ababf08a46e6",
                                          "councilId":  "2f9a996e-ad57-4f99-8f3e-2ce482a1927f",
                                          "startDate":  null,
                                          "endDate":  "2019-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  838,
                      "areaName":  "Dorset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2333dc42-f745-4892-b72c-bae0883ed4d3",
                                          "councilId":  "d5606470-d7c8-4ba5-9756-7a9895ebc1fd",
                                          "startDate":  "2019-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  839,
                      "areaName":  "Bournemouth, Christchurch and Poole",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1dd7edc3-3734-490d-8c5f-2305b7c2b840",
                                          "councilId":  "339df911-4d26-4c96-9952-39e09d8d3e16",
                                          "startDate":  "2019-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  840,
                      "areaName":  "County Durham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "c8bc4723-4f4f-4d73-802a-16f5cda87a95",
                                          "councilId":  "9bc31c3b-a426-4c3b-aa93-9857e76a029c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  841,
                      "areaName":  "Darlington",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e8dbda76-869d-4c8b-9f60-8c2b4f9ebf4e",
                                          "councilId":  "bbeb4921-d158-41b8-bc3f-cb69e816e97a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  845,
                      "areaName":  "East Sussex",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "ad5b991f-3166-45c3-8440-237817c23c79",
                                          "councilId":  "22743a4f-933c-4f60-ba3b-514714ce8752",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  846,
                      "areaName":  "Brighton and Hove",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "3226060a-b1bd-4b33-b5bb-c37d6a74b56e",
                                          "councilId":  "b28aa95b-78f3-43b0-88cb-eb3059f8d6e9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  850,
                      "areaName":  "Hampshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "63e7a326-2131-4ebe-ad69-2ad5c35da478",
                                          "councilId":  "e05aa0c3-07e2-45bd-a9ee-fd2e1e7ec3e2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  851,
                      "areaName":  "Portsmouth",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e8dcf13a-1eed-4c8a-8d44-de4a9b0a6fe0",
                                          "councilId":  "025bb820-d1f3-4453-86b8-9f38b5215eee",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  852,
                      "areaName":  "Southampton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e436cf17-735e-4f4f-80f6-e53b7bbb7a82",
                                          "councilId":  "93ae56c8-97e3-4329-aa89-fb1aeb55b97d",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  855,
                      "areaName":  "Leicestershire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2f7c0c71-4b91-4a50-9f31-304855540b80",
                                          "councilId":  "39ef0d98-239c-4f8f-9b5a-d8678df8c398",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  856,
                      "areaName":  "Leicester",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "671507ad-9f02-48c6-9b30-bd72d3fa52b3",
                                          "councilId":  "975790b4-4ee9-4441-a221-0542a7643960",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  857,
                      "areaName":  "Rutland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "ca284ee4-f01c-4ccc-af01-c9b82c0ee0c6",
                                          "councilId":  "cc9bd538-c4e9-4d85-bf7b-71f1df6edc23",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  860,
                      "areaName":  "Staffordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "25079d47-2721-48ae-8a6d-7ea21b48a6c9",
                                          "councilId":  "dc951090-305e-42e5-aaa3-5ebccd8ef9f7",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  861,
                      "areaName":  "Stoke-on-Trent",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "716b95e1-44a7-401b-bbe1-2dc30b7f1b7c",
                                          "councilId":  "78ccc4b3-472c-4e62-9d53-9bded5d55fe3",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  865,
                      "areaName":  "Wiltshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a4e44a8a-2afa-4e52-ac91-067836ae17ec",
                                          "councilId":  "5ef4014b-53b5-4283-95d9-02a053ecee56",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  866,
                      "areaName":  "Swindon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "0366605a-b3e3-467b-9599-11f021822c42",
                                          "councilId":  "b1de0c81-1379-4d63-809d-ff0776e9290a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  867,
                      "areaName":  "Bracknell Forest",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "ed622b0c-666a-4b0d-a52a-e5e5f57d9861",
                                          "councilId":  "f23d827d-4352-4a1e-ae6c-29d10933bec9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  868,
                      "areaName":  "Windsor and Maidenhead",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "44e6c3ff-f63f-4b56-bdad-d78241c1c3ca",
                                          "councilId":  "9b0cbf0f-1631-4130-a947-614ee98dc9e0",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  869,
                      "areaName":  "West Berkshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "539ea0ce-5ae0-4349-9b6f-71882467ff24",
                                          "councilId":  "b36730b2-e5cb-4c99-8f59-735407239472",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  870,
                      "areaName":  "Reading",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "85b96f10-f419-4b68-bc9e-b2b5c643886c",
                                          "councilId":  "fab48b2f-1c2e-4ced-a086-c500ac4df2d5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  871,
                      "areaName":  "Slough",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "874f6aa5-f574-4495-ae8a-c01eaa399a3f",
                                          "councilId":  "cdd84a97-ddf2-4fbb-a7f2-d18b16870e62",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  872,
                      "areaName":  "Wokingham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "6fed8956-f93e-471e-a835-1a8953450dfa",
                                          "councilId":  "2ac7c2b6-53da-440a-a313-41c78eb35ad6",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  873,
                      "areaName":  "Cambridgeshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "981206c6-877e-42cb-8e44-09fbebc228a1",
                                          "councilId":  "bad2d713-bd8e-4c56-9435-ac404e51109a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  874,
                      "areaName":  "Peterborough",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "8fd41e24-a48e-40c9-86ac-a03f650de002",
                                          "councilId":  "b952d053-4fe3-4a17-bb21-8c1578788b48",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  875,
                      "areaName":  "Pre LGR (2009) Cheshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "101de4f4-4144-4a72-8d93-361ad5ba6746",
                                          "councilId":  "fcf0f52a-1c8a-4090-a361-bcebfe4f6986",
                                          "startDate":  null,
                                          "endDate":  "2009-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  876,
                      "areaName":  "Halton",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "0b54dba0-5f84-4184-924b-39fc7eea6f0f",
                                          "councilId":  "de79e58e-3465-45fa-8168-5f9f1ad00232",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  877,
                      "areaName":  "Warrington",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "82e54c87-1f46-4bfb-a0ed-71dac3ee8583",
                                          "councilId":  "2252b68e-9ecd-4199-bd4f-ba1961a25fc5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  878,
                      "areaName":  "Devon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "bdf1bfc4-cb59-4985-b256-6df68e49a351",
                                          "councilId":  "5fe408d9-fb14-4acf-999d-f8caa9098401",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  879,
                      "areaName":  "Plymouth",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "3850ecda-1881-48f9-ba7c-ac5cc305312b",
                                          "councilId":  "5827756d-86e3-4de5-8469-3f283f7720c4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  880,
                      "areaName":  "Torbay",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "605db2e3-79b2-421a-a18f-821c72e41814",
                                          "councilId":  "ef858f6b-3d2d-4d2a-a458-6e855b6aca27",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  881,
                      "areaName":  "Essex",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "434f6324-e6e4-40d3-9c36-70c209631654",
                                          "councilId":  "d58456a8-eb8a-4d44-bd48-9611fff6b332",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  882,
                      "areaName":  "Southend-on-Sea",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f8c8c376-4f71-4881-84f2-4587668e41b1",
                                          "councilId":  "b360b238-6c52-4832-9043-6233078322b2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  883,
                      "areaName":  "Thurrock",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "bd38cee4-5cf7-470b-a06d-b302def4089d",
                                          "councilId":  "324b4c97-a6f7-42b1-a0bb-691448804347",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  884,
                      "areaName":  "Herefordshire, County of",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e6641fa5-5535-4fca-b3a8-36afc0983ac1",
                                          "councilId":  "4dfdecda-ac8c-4253-abce-0354105dcd9a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  885,
                      "areaName":  "Worcestershire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "46747818-72bd-4e74-b356-ab5dd46cdae5",
                                          "councilId":  "49d316d6-6cc0-45f3-a869-8380cea33cf5",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  886,
                      "areaName":  "Kent",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "3b0bb043-b305-4af7-9334-01ad1265506f",
                                          "councilId":  "4eb78548-efa5-4688-85e2-0d3a01ecd786",
                                          "startDate":  "1998-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  887,
                      "areaName":  "Medway",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "178df9b9-e7fb-4c78-b39d-bcfdb281b0c3",
                                          "councilId":  "705c1c08-2b8d-48fb-9fae-52ee96575424",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  888,
                      "areaName":  "Lancashire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "f1c30044-265f-4e2c-9ba6-65650304d7ad",
                                          "councilId":  "bbd501c2-2def-4e0c-b22a-ceb523d5ab56",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  889,
                      "areaName":  "Blackburn with Darwen",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2c34847f-71d7-466d-8997-0de95f681d6f",
                                          "councilId":  "bc6f073b-9831-466b-8488-b97fbf19f2b4",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  890,
                      "areaName":  "Blackpool",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "13ed281e-ff01-4a96-9967-c38d76cd6ec3",
                                          "councilId":  "f8e65d35-b2db-4c0c-9f32-9069cf5525d0",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  891,
                      "areaName":  "Nottinghamshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "551de912-a535-43ae-81b4-46c60ffc7610",
                                          "councilId":  "5fb139ce-a696-4ac2-ba3a-445b361c206a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  892,
                      "areaName":  "Nottingham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "4989e1d3-9d5a-4a5e-9309-7db83dc7d08e",
                                          "councilId":  "1f7e5cff-981d-4a19-b175-7976651532a0",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  893,
                      "areaName":  "Shropshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e8f6b81e-4546-48d1-b5f3-325bf5a06808",
                                          "councilId":  "64f34b7e-3413-4bcf-817a-c8024a243b32",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  894,
                      "areaName":  "Telford and Wrekin",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e91d1599-14ee-46fd-9119-d517749ffcb2",
                                          "councilId":  "4c61a1bf-474a-4530-9e9b-783f74eef813",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  895,
                      "areaName":  "Cheshire East",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "d677058b-a579-41ce-9bcf-eb56e5d93f3a",
                                          "councilId":  "6f9bc24c-f6ca-4cbe-9946-8eeb13fc4884",
                                          "startDate":  "2009-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  896,
                      "areaName":  "Cheshire West and Chester",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1a74ed23-94b1-4a4b-9807-1240376d44ef",
                                          "councilId":  "c6224d1d-e1dd-44f2-b9b4-79c6b57aab94",
                                          "startDate":  "2009-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  901,
                      "areaName":  "Pre LGR (1996) Avon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e9dc2aa7-b28e-45f4-8657-68fb25b6792c",
                                          "councilId":  "f8cd82a7-4c45-483b-9ba6-75d46fff8ab6",
                                          "startDate":  null,
                                          "endDate":  "1996-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  902,
                      "areaName":  "Pre LGR (1997) Bedfordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "564c3c83-9bf5-45e2-bf3e-c62cef6ac6d4",
                                          "councilId":  "f36d53bd-7d85-4040-af96-d22cff0ef708",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  903,
                      "areaName":  "Pre LGR (1998) Berkshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "631eef63-7d37-4d0e-b5bd-85cf2c2518a2",
                                          "councilId":  "ea046f10-de23-4dda-b3bf-2ca12e876bf2",
                                          "startDate":  null,
                                          "endDate":  "1998-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  904,
                      "areaName":  "Pre LGR (1997) Buckinghamshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "0d1950e4-a1ec-4c7f-a872-e741d7a7e008",
                                          "councilId":  "5b5721c4-9f88-44cb-9302-e6130e8ed6e6",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  905,
                      "areaName":  "Pre LGR (1998) Cambridgeshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 873; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "0b2ed288-a662-447a-8525-e00a534e02d9",
                                          "councilId":  "bad2d713-bd8e-4c56-9435-ac404e51109a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  906,
                      "areaName":  "Pre LGR (1998) Cheshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 875; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "3228af35-eddc-4e7b-b811-628012324266",
                                          "councilId":  "fcf0f52a-1c8a-4090-a361-bcebfe4f6986",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  907,
                      "areaName":  "Pre LGR (1996) Cleveland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "5929fbb2-70b0-4863-be39-73e40410e3f4",
                                          "councilId":  "3944a193-a6f9-4a9a-aad6-219c83ff71ff",
                                          "startDate":  null,
                                          "endDate":  "1996-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  908,
                      "areaName":  "Cornwall",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "06493854-c2ea-46c5-b508-cbde99a27456",
                                          "councilId":  "6c429195-ac5d-4622-843c-fe13aedbc0e0",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  909,
                      "areaName":  "Pre-LGR 2023 Cumbria",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "39f4a1a1-87b5-4fb9-8836-c4245167ae03",
                                          "councilId":  "052e2cf5-ebd4-4a10-af22-01dd41afe5c7",
                                          "startDate":  null,
                                          "endDate":  "2023-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  910,
                      "areaName":  "Pre LGR (1997) Derbyshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 830; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "8bc4c899-f335-49e8-b053-ce7d442bbfcf",
                                          "councilId":  "00081acf-dd3a-41c1-90d9-6be0dda47be2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  911,
                      "areaName":  "Pre LGR (1998) Devon",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 878; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "579e35a1-a7f7-41a3-900f-8341e9aaca4e",
                                          "councilId":  "5fe408d9-fb14-4acf-999d-f8caa9098401",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  912,
                      "areaName":  "Pre LGR (1997) Dorset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 835; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "5382cfac-c5b2-48e4-8586-cbda219f5aa4",
                                          "councilId":  "1b00df3e-1b56-4574-9bf9-cfd920c1e468",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  913,
                      "areaName":  "Pre LGR (1997) Durham",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 840; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "c64d7b88-fcc5-4826-8fde-43a0ae90a542",
                                          "councilId":  "9bc31c3b-a426-4c3b-aa93-9857e76a029c",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  914,
                      "areaName":  "Pre LGR (1997) East Sussex",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 845; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "eaaf5f30-c020-4809-9465-d9f156fb299f",
                                          "councilId":  "22743a4f-933c-4f60-ba3b-514714ce8752",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  915,
                      "areaName":  "Pre LGR (1998) Essex",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 881; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "c90fc534-e79c-435a-9ac2-13041cca14bb",
                                          "councilId":  "d58456a8-eb8a-4d44-bd48-9611fff6b332",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  916,
                      "areaName":  "Gloucestershire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "1ce60817-0b96-4508-ae24-66c96bee5187",
                                          "councilId":  "c0bab65a-1dda-451f-9012-638ae1078ebe",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  917,
                      "areaName":  "Pre LGR (1997) Hampshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 850; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "d82cc44f-d032-4f22-b3d2-653a40a6cd58",
                                          "councilId":  "e05aa0c3-07e2-45bd-a9ee-fd2e1e7ec3e2",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  918,
                      "areaName":  "Pre LGR (1998) Hereford \u0026 Worcester",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e5a0e914-fd48-4014-a8ea-26726c819e6c",
                                          "councilId":  "dc82f36a-c010-405b-ac23-985fc21c7cb3",
                                          "startDate":  null,
                                          "endDate":  "1998-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  919,
                      "areaName":  "Hertfordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "233ecd5d-c10e-4539-9be5-6f5011aef6c8",
                                          "councilId":  "df867651-16f1-4266-91f9-4509f3a9ac50",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  920,
                      "areaName":  "Pre LGR (1996) Humberside",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a5036635-11b5-468f-b148-489cdc583f14",
                                          "councilId":  "97939759-3e3b-4c4a-a2b4-9ff9ebbc145c",
                                          "startDate":  null,
                                          "endDate":  "1996-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  921,
                      "areaName":  "Isle of Wight",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "524a68e9-6044-4b9c-b138-73a7863fab53",
                                          "councilId":  "35d541a2-f11c-4778-99e8-4d779bd9da62",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  922,
                      "areaName":  "Pre LGR (1998) Kent",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "bd289413-106b-465c-98a8-6f648d794e0a",
                                          "councilId":  "4eb78548-efa5-4688-85e2-0d3a01ecd786",
                                          "startDate":  null,
                                          "endDate":  "1998-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  923,
                      "areaName":  "Pre LGR (1998) Lancashire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 888; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "255496f4-221c-4202-825f-eda84c647b3d",
                                          "councilId":  "bbd501c2-2def-4e0c-b22a-ceb523d5ab56",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  924,
                      "areaName":  "Pre LGR (1997) Leicestershire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 855; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "cb5bbd71-910e-464a-a259-896cea97c863",
                                          "councilId":  "39ef0d98-239c-4f8f-9b5a-d8678df8c398",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  925,
                      "areaName":  "Lincolnshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a22ba674-5d8b-4c38-bfdb-595d9f8324df",
                                          "councilId":  "6b2e2c44-71c7-4ab6-800c-7202af3a9df3",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  926,
                      "areaName":  "Norfolk",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "b31edfb9-7b22-4bc9-b174-3491d795338a",
                                          "councilId":  "a95ba826-f1eb-4c64-80a2-9f147d9a4a7f",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  927,
                      "areaName":  "Pre LGR (1996) North Yorkshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 815; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "cd5ae02d-e380-4a58-a365-c5da4ab0e2ab",
                                          "councilId":  "53c392d9-9d44-4c5d-bf03-b2c39df95953",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  928,
                      "areaName":  "Pre-LGR 2021 Northamptonshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "69603b1c-87b1-467d-8e45-2d84c701198c",
                                          "councilId":  "b05840c4-c612-478c-8243-56cc8542886f",
                                          "startDate":  null,
                                          "endDate":  "2021-04-01",
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  929,
                      "areaName":  "Northumberland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "048f18df-1356-447c-8014-a5375618ed67",
                                          "councilId":  "de51de93-8ce1-49e2-8740-929dcc6cfccf",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  930,
                      "areaName":  "Pre LGR (1998) Nottinghamshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 891; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "4e60185b-befc-4c75-a324-f26cc5f020c3",
                                          "councilId":  "5fb139ce-a696-4ac2-ba3a-445b361c206a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  931,
                      "areaName":  "Oxfordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "cfbb8d0c-154c-453e-8b03-3bded857465c",
                                          "councilId":  "ba306a61-57b7-401a-891a-21302c0debf9",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  932,
                      "areaName":  "Pre LGR (1998) Shropshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 893; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "0afb0a12-f5ef-42f9-920d-b0968e2750e0",
                                          "councilId":  "64f34b7e-3413-4bcf-817a-c8024a243b32",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  933,
                      "areaName":  "Somerset",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates. The county council continued as the unitary council; no new legal identity is created.",
                      "periods":  [
                                      {
                                          "periodId":  "9ced8a97-a695-408c-84a6-0e2c09cac013",
                                          "councilId":  "fbd8faf4-3dbe-4410-81c0-ce0891128d5a",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  934,
                      "areaName":  "Pre LGR (1997) Staffordshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 860; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "33959df8-c672-4ac7-b067-afb49a15307e",
                                          "councilId":  "dc951090-305e-42e5-aaa3-5ebccd8ef9f7",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  935,
                      "areaName":  "Suffolk",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "ac19a791-30b8-4bb8-9d19-d20c3cb857da",
                                          "councilId":  "1a88dac3-1035-481a-89e9-a53036c47a51",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  936,
                      "areaName":  "Surrey",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "a4dc9d2b-ed7e-43f2-afd4-aa8c3b46c995",
                                          "councilId":  "30783fab-3dcc-4091-b26a-af8907c0dfd1",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  937,
                      "areaName":  "Warwickshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "890e3832-06af-4de5-9179-5d0bce6d5a9c",
                                          "councilId":  "a1e1223a-8442-424c-8b9f-59714899a9b0",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  938,
                      "areaName":  "West Sussex",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e56b56ee-615f-4d3d-a887-2bc2b18f4580",
                                          "councilId":  "cf576508-e284-4938-9c4d-ea3439e92f75",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  939,
                      "areaName":  "Pre LGR (1997) Wiltshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Historical area code: same continuing council identity as area 865; not a new body. Exact area-period boundaries are unknown.",
                      "periods":  [
                                      {
                                          "periodId":  "6be64525-0202-4f90-a71a-89663bbdc0b7",
                                          "councilId":  "5ef4014b-53b5-4283-95d9-02a053ecee56",
                                          "startDate":  null,
                                          "endDate":  null,
                                          "isCurrent":  false
                                      }
                                  ]
                  },
                  {
                      "areaCode":  940,
                      "areaName":  "North Northamptonshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "f3b2527e-e391-45e7-93cb-c539eb5f1605",
                                          "councilId":  "058cc7ab-9391-4aa6-9ba4-93a8cd4e378b",
                                          "startDate":  "2021-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  941,
                      "areaName":  "West Northamptonshire",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identity and known effective dates checked against cited sources and the BAU area labels. Null dates remain unknown; no complete early history is asserted.",
                      "periods":  [
                                      {
                                          "periodId":  "afc4f192-222a-4fd2-9970-c46898e3828a",
                                          "councilId":  "0e0e4de8-f04e-428a-ab29-ef1bc67cb376",
                                          "startDate":  "2021-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  942,
                      "areaName":  "Cumberland",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "e16d3c31-b28a-42d9-a406-cfa4c5bdda93",
                                          "councilId":  "1c20b22f-1f5c-41d6-a3ff-3696e4522a15",
                                          "startDate":  "2023-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  },
                  {
                      "areaCode":  943,
                      "areaName":  "Westmorland and Furness",
                      "reviewStatus":  "evidence_checked",
                      "reviewNote":  "Council identified using the captured BAU area and cited government organisation source. Unknown effective boundaries remain null; register start dates are not legal formation dates.",
                      "periods":  [
                                      {
                                          "periodId":  "2a813012-c757-4d9f-a804-7b3348208867",
                                          "councilId":  "41272cc4-45fc-499e-bf6c-ffe78ce50b9b",
                                          "startDate":  "2023-04-01",
                                          "endDate":  null,
                                          "isCurrent":  true
                                      }
                                  ]
                  }
              ]
}
'::jsonb AS document;

CREATE TEMP TABLE council_seed_entities ON COMMIT DROP AS
SELECT c.* FROM council_mapping_document d,
jsonb_to_recordset(d.document->'councils') AS c(
    "legalEntityId" uuid, name text, "legalEntityTypeId" integer,
    "incorporationDate" date, "dissolutionDate" date, "evidenceUrls" jsonb);

CREATE TEMP TABLE council_seed_periods ON COMMIT DROP AS
SELECT (a->>'areaCode')::integer AS area_code, p.*
FROM council_mapping_document d,
LATERAL jsonb_array_elements(d.document->'areas') a,
LATERAL jsonb_to_recordset(a->'periods') AS p(
    "periodId" uuid, "councilId" uuid, "startDate" date, "endDate" date, "isCurrent" boolean)
WHERE a->>'reviewStatus' = 'evidence_checked';

DO $$
BEGIN
    IF (SELECT (document->>'backfillComplete')::boolean FROM council_mapping_document)
       AND EXISTS (SELECT 1 FROM council_mapping_document d,
                   LATERAL jsonb_array_elements(d.document->'areas') a
                   WHERE a->>'reviewStatus' IS DISTINCT FROM 'evidence_checked'
                      OR coalesce(jsonb_array_length(a->'periods'),0)=0)
    THEN RAISE EXCEPTION 'Completed council backfill contains unresolved areas'; END IF;

    IF (SELECT (document->>'schemaVersion')::integer FROM council_mapping_document) IS DISTINCT FROM 1
       OR EXISTS (SELECT 1 FROM council_seed_entities WHERE "legalEntityTypeId" IS DISTINCT FROM 9
                  OR "legalEntityId" IS NULL OR nullif(btrim(name),'') IS NULL
                  OR coalesce(jsonb_array_length("evidenceUrls"),0) = 0)
       OR EXISTS (SELECT "legalEntityId" FROM council_seed_entities GROUP BY 1 HAVING count(*) > 1)
       OR EXISTS (SELECT "periodId" FROM council_seed_periods GROUP BY 1 HAVING count(*) > 1)
       OR EXISTS (SELECT 1 FROM council_seed_periods p LEFT JOIN council_seed_entities c
                  ON c."legalEntityId"=p."councilId" WHERE c."legalEntityId" IS NULL)
    THEN RAISE EXCEPTION 'Invalid council mapping identities, forms or evidence'; END IF;

    IF EXISTS (
        SELECT 1 FROM council_mapping_document d, LATERAL jsonb_array_elements(d.document->'areas') a
        LEFT JOIN education_provider.local_authority_area t ON t.code=(a->>'areaCode')::integer
        WHERE t.code IS NULL OR t.name IS DISTINCT FROM a->>'areaName'
           OR a->>'reviewStatus' NOT IN ('evidence_checked','pending')
           OR (a->>'reviewStatus'='pending' AND jsonb_array_length(a->'periods')<>0)
           OR (a->>'reviewStatus'='evidence_checked' AND jsonb_array_length(a->'periods')=0)
    ) OR (SELECT count(*) FROM education_provider.local_authority_area) <>
         (SELECT jsonb_array_length(document->'areas') FROM council_mapping_document) +
         (SELECT count(DISTINCT l.entity_id) FROM migration.council_reorganisation_lineage l
          JOIN migration.council_reorganisation e USING(event_id)
          WHERE e.status='applied' AND l.entity_kind='local_authority_area' AND l.action='created')
       OR (SELECT count(DISTINCT (a->>'areaCode')::integer)
           FROM council_mapping_document d,LATERAL jsonb_array_elements(d.document->'areas') a) <>
          (SELECT jsonb_array_length(document->'areas') FROM council_mapping_document)
    THEN RAISE EXCEPTION 'Council mapping area scope or labels changed; source review required'; END IF;

    IF EXISTS (
        SELECT 1 FROM council_seed_entities c JOIN education_provider.legal_entity t
        ON t.legal_entity_id=c."legalEntityId"
        WHERE t.name IS DISTINCT FROM c.name OR t.legal_entity_type_id IS DISTINCT FROM 9
           OR t.incorporation_date IS DISTINCT FROM c."incorporationDate"
           OR t.dissolution_date IS DISTINCT FROM c."dissolutionDate"
    ) OR EXISTS (
        SELECT 1 FROM council_seed_entities c JOIN education_provider.legal_entity t
        ON lower(btrim(t.name))=lower(btrim(c.name)) AND t.legal_entity_id<>c."legalEntityId"
    ) THEN RAISE EXCEPTION 'Council identity collision or changed decision; review required'; END IF;

    IF EXISTS (
        SELECT 1 FROM council_seed_periods p JOIN education_provider.local_authority_area_council_period t
        ON t.local_authority_area_council_period_id=p."periodId"
        JOIN education_provider.local_authority_area a USING(local_authority_area_id)
        WHERE (a.code IS DISTINCT FROM p.area_code OR t.legal_entity_id IS DISTINCT FROM p."councilId"
           OR t.start_date IS DISTINCT FROM p."startDate" OR t.end_date IS DISTINCT FROM p."endDate"
           OR t.is_current IS DISTINCT FROM p."isCurrent") AND NOT EXISTS(
               SELECT 1 FROM migration.council_reorganisation_lineage l JOIN migration.council_reorganisation e USING(event_id)
               WHERE e.status='applied' AND l.entity_kind='council_period' AND l.entity_id=p."periodId"
                 AND a.code=p.area_code AND t.legal_entity_id=p."councilId"
                 AND l.action='changed' AND (l.before_row->>'local_authority_area_id')::uuid=t.local_authority_area_id
                 AND (l.before_row->>'legal_entity_id')::uuid=p."councilId"
                 AND (l.before_row->>'start_date')::date IS NOT DISTINCT FROM p."startDate"
                 AND (l.before_row->>'end_date')::date IS NOT DISTINCT FROM p."endDate"
                 AND (l.before_row->>'is_current')::boolean=p."isCurrent")
    ) THEN RAISE EXCEPTION 'Council period changed; review required'; END IF;
END $$;

INSERT INTO education_provider.legal_entity(legal_entity_id,name,legal_entity_type_id,incorporation_date,dissolution_date)
SELECT "legalEntityId",name,9,"incorporationDate","dissolutionDate" FROM council_seed_entities
ON CONFLICT (legal_entity_id) DO NOTHING;

INSERT INTO education_provider.local_authority_area_council_period
    (local_authority_area_council_period_id,local_authority_area_id,legal_entity_id,start_date,end_date,is_current)
SELECT p."periodId",a.local_authority_area_id,p."councilId",p."startDate",p."endDate",p."isCurrent"
FROM council_seed_periods p JOIN education_provider.local_authority_area a ON a.code=p.area_code
ON CONFLICT (local_authority_area_council_period_id) DO NOTHING;
COMMIT;
