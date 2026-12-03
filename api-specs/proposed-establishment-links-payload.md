# Proposed establishment `links` payload

**Status:** proposal for validation. This document does not change the
published contract in [published-establishment-api-spec.md](published-establishment-api-spec.md).

## Purpose and scope

Add a `links` object to an establishment payload so API clients can display the
reorganisation graph currently shown by the timeline prototype: reorganisations,
their participants and effects, succession and provision-transfer relationships,
source link observations, and direct establishment associations.

Here, “associates” means the prototype's **associations**: recorded links such
as sixth-form partnerships and children's-centre associations. They are separate
from reorganisation events.

The GIAS link CSV analysis provides representative source-link observations, not
complete reorganisation records. A link row is not, by itself, proof of an event,
its participants, outcomes, effects or classification. The examples below must
therefore be treated as source-observation examples, not as asserted event
payloads.

## Proposed shape

The initial proposal is to add `links` to establishment detail responses. Keep
the current collection response unchanged until payload size and collection
semantics have been validated.

```json
{
  "urn": "115575",
  "establishmentName": "Chesterton Primary School",
  "links": {
    "connected": false,
    "truncated": false,
    "items": [],
    "associations": [],
    "sourceObservations": [
      {
        "fromUrn": "115575",
        "toUrn": "146326",
        "linkType": {
          "code": "2",
          "name": "Successor"
        },
        "dateLinked": "2018-09-01"
      }
    ]
  }
}
```

`items` contains timeline entries. It can contain a reorganisation, a
standalone succession, or a standalone provision transfer. `associations`
contains direct ongoing associations. `sourceObservations` contains directed GIAS observations relevant to the
establishment and its returned items/associations; an observation is evidence,
not an event. Whether to include incoming observations as well as outgoing
observations is a validation point. `connected` records whether connected-event
traversal was requested; `truncated` reports that a safety limit stopped that
traversal.

Following the existing representation rules, omit `links` when it has no
meaningful data and omit empty arrays. Preserve `false` for `connected` and
`truncated` when `links` is present.

### Timeline item fields

| Property | Meaning |
| --- | --- |
| `kind` | `reorganisation`, `succession`, or `provisionTransfer`. |
| `pattern` | Reorganisation pattern name, when `kind` is `reorganisation`. |
| `cause` | Reorganisation cause name when recorded. |
| `title` | Optional display title derived from the pattern and participants; it is not a source fact. |
| `date` | Reviewed event/pair date, or the prototype's derived lifecycle date. |
| `dateSource` | `reviewed`, `opening`, `closure`, or `lifecycle`; explains the origin of `date`. |
| `direct` | Whether the requested establishment participates directly. |
| `via` | Establishment through which a connected item was found; omit for direct items. |
| `participants` | Complete participant list for the event, not only the requested establishment. |
| `relationships` | Directed succession or provision-transfer edges between participants. |
| `sourceLinks` | Relevant source observations connecting participants, including each source label and link date. |
| `note` | Recorded event description or standalone-pair note, when present. |
| `warnings` | Derived presentation warnings, such as a closed event outcome with a currently open establishment. These are not authoritative migration DQ records. |

Each participant should contain an `establishment` reference (`urn`,
`establishmentName`, and the root-relative `url`), the event `outcome`, its
`side` (`from` or `to`), any `effects`, and available lifecycle facts: status,
open/close dates and opening/closure reasons. The requested URN identifies the
focused establishment; do not add a request-specific `isEntered` fact to the
published record.

Each relationship contains a `kind` (`succession` or `provisionTransfer`) and
`fromUrn`/`toUrn` references. Keep the event or pair date separate from the
underlying `dateLinked` observations. As in the prototype, a source link date
must not replace a reviewed event date or a derived establishment lifecycle
date.

### Association fields

An association contains its `type`, optional `linkDate`, and both participating
establishments with their roles and available lifecycle facts. The sixth-form
roles are `Sixth-form centre` and `Participating school`; other association
types may use `Associated establishment`. A source link date does not establish
membership start or end dates.

### Source observation fields

| Property | Meaning |
| --- | --- |
| `fromUrn` | The CSV's source `URN`; preserve its direction. |
| `toUrn` | The CSV's `LinkURN`; do not reorder by numeric value. |
| `linkType` | Proposed source code/name pair, resolved by exact label match to the BAU LinkType dictionary. The public CSV itself contains labels, not codes. |
| `dateLinked` | The recorded link date, or omit it when blank. It is not an audit timestamp. |

Do not expose database surrogate IDs or the local BAU `EstablishmentLink.id`.
Use decimal URNs as strings and root-relative establishment URLs, consistently
with the existing API payload rules.

## Source-link payload examples

Each object below is a proposed `sourceObservations[]` fragment, using the
**CSV-consistent local BAU example** for that LinkType in
[gias-establishment-links-csv-analysis.md](../../docs/transformation/data/modelling/reorganisation/gias-establishment-links-csv-analysis.md).
The code is resolved from the local BAU dictionary; it is not a CSV column.
These objects do not assert that a reorganisation was created for the link.

| Code | BAU label | Example payload |
| --- | --- | --- |
| `2` | Successor | `{"fromUrn":"115575","toUrn":"146326","linkType":{"code":"2","name":"Successor"},"dateLinked":"2018-09-01"}` |
| `1` | Predecessor | `{"fromUrn":"146297","toUrn":"107953","linkType":{"code":"1","name":"Predecessor"},"dateLinked":"2018-09-01"}` |
| `1L` | Predecessor - merged | `{"fromUrn":"130488","toUrn":"130486","linkType":{"code":"1L","name":"Predecessor - merged"},"dateLinked":"2017-12-11"}` |
| `6` | Successor - merged | `{"fromUrn":"130486","toUrn":"130488","linkType":{"code":"6","name":"Successor - merged"},"dateLinked":"2017-12-11"}` |
| `6.1` | Predecessor - amalgamated | `{"fromUrn":"131222","toUrn":"122244","linkType":{"code":"6.1","name":"Predecessor - amalgamated"},"dateLinked":"2018-08-31"}` |
| `6.2` | Successor - amalgamated | `{"fromUrn":"117288","toUrn":"117236","linkType":{"code":"6.2","name":"Successor - amalgamated"},"dateLinked":"2018-04-17"}` |
| `5` | Sixth Form Centre School | `{"fromUrn":"132951","toUrn":"137667","linkType":{"code":"5","name":"Sixth Form Centre School"},"dateLinked":"2018-07-02"}` |
| `2K` | Result of Amalgamation | `{"fromUrn":"143910","toUrn":"140046","linkType":{"code":"2K","name":"Result of Amalgamation"},"dateLinked":"2018-02-12"}` |
| `4` | Sixth Form Centre Link | `{"fromUrn":"137667","toUrn":"132951","linkType":{"code":"4","name":"Sixth Form Centre Link"},"dateLinked":"2018-07-02"}` |
| `2F` | Successor - Split School | `{"fromUrn":"135886","toUrn":"145957","linkType":{"code":"2F","name":"Successor - Split School"},"dateLinked":"2018-07-01"}` |
| `1F` | Predecessor - Split School | `{"fromUrn":"145957","toUrn":"135886","linkType":{"code":"1F","name":"Predecessor - Split School"},"dateLinked":"2018-07-01"}` |
| `9` | Other | `{"fromUrn":"130529","toUrn":"130527","linkType":{"code":"9","name":"Other"},"dateLinked":"2017-02-01"}` |
| `2Q` | Merged - expansion in school capacity and changer in age range | `{"fromUrn":"105373","toUrn":"105374","linkType":{"code":"2Q","name":"Merged - expansion in school capacity and changer in age range"},"dateLinked":"2018-05-23"}` |
| `2O` | Merged - change in age range | `{"fromUrn":"116237","toUrn":"116236","linkType":{"code":"2O","name":"Merged - change in age range"},"dateLinked":"2018-01-01"}` |
| `2P` | Merged - expansion of school capacity | `{"fromUrn":"130490","toUrn":"135387","linkType":{"code":"2P","name":"Merged - expansion of school capacity"},"dateLinked":"2017-12-01"}` |
| `1I` | Closure | `{"fromUrn":"112445","toUrn":"121739","linkType":{"code":"1I","name":"Closure"},"dateLinked":"2013-09-20"}` |
| `2A` | Expansion | `{"fromUrn":"131441","toUrn":"133660","linkType":{"code":"2A","name":"Expansion"},"dateLinked":"2014-10-21"}` |

The analysis contains no source-backed sample for `0` (Not applicable) or `CC`
(Children's Centre Link). Do not synthesize observations for them. The discovery
rules treat `0` as not applicable; `CC`, when present in source data, is an
association candidate rather than a reorganisation.

## Association payload example

LinkTypes `4` and `5` above are reciprocal observations for one sixth-form
partnership in the local BAU-consistent examples. The proposed graph exposes
one association, not two reorganisation events:

```json
{
  "type": "Sixth-form partnership",
  "linkDate": "2018-07-02",
  "participants": [
    {
      "establishment": {
        "urn": "132951",
        "establishmentName": "Sleaford Joint Sixth Form",
        "url": "/v1/establishments/132951"
      },
      "role": "Sixth-form centre"
    },
    {
      "establishment": {
        "urn": "137667",
        "establishmentName": "Kesteven and Sleaford High School Selective Academy",
        "url": "/v1/establishments/137667"
      },
      "role": "Participating school"
    }
  ]
}
```

If reciprocal association dates conflict, preserve the individual source
observations and do not choose one as the association date without an explicit
rule. If the date is blank or unresolved, omit `linkDate`; do not infer a
membership period from it. The two LinkType `4`/`5` observations in the example
table remain distinct source observations even though they describe one
association.

## Validation before changing the published spec

1. Decide whether `links` is detail-only or also included in establishment
   collection responses. Detail-only is the initial recommendation.
2. Decide whether connected-event traversal is requested with an
   `includeConnected` query parameter. If enabled, define the traversal limit
   and a `truncated` indicator; keep direct events distinguishable from events
   reached through another establishment.
3. Decide how the new graph coexists with `history.predecessors` and the
   existing historical trust, sponsor, federation and authority fields. This
   proposal is additive and does not silently remove or redefine them.
4. Validate publication of BAU LinkType codes alongside labels, since codes
   are resolved from a separate dictionary and do not occur in the CSV.
5. Confirm whether derived lifecycle warnings and computed titles belong in
   the public payload or should remain client-side presentation.
6. Confirm association date conflict handling, source-observation ordering,
   whether inbound as well as outbound observations are returned, and that no
   source link is promoted to an event without the established participant,
   lifecycle and classification checks. The prototype currently reads source
   link observations from a packaged public CSV; decide which refreshed source
   the API should publish.

Once these points and the payload examples are accepted, update the published
specification and its OpenAPI schemas and examples together.
