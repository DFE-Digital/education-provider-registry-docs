# Education Provider Registry Docs

This repository contains source-controlled documentation, behaviour definitions, business-domain material and data-model artefacts for the Education Provider Registry.

Published docs site:

[https://dfe-digital.github.io/education-provider-registry-docs/](https://dfe-digital.github.io/education-provider-registry-docs/)

Source locations:

- `features/` - agreed behaviour in Gherkin.
- `business-domain/` - business-focused domain documentation.
- `models/` - vocabulary, taxonomy, ontology and SHACL model artefacts.
- `docs-site/` - Nanoc site used to publish readable generated views.

The source files remain the source of truth. The published site is a readable view generated from those files.

## Local development databases

The current pgAdmin connections are:

| pgAdmin name | Endpoint | Databases |
| --- | --- | --- |
| EPR Transactional | `127.0.0.1:5434` | `education_provider`, `governance` |
| EPR Read Replica | `localhost:5432` | `read_projection` |

The prototypes read from `read_projection`. The full local migration rebuilds both transactional domains and replicates them to EPR Read Replica:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\models\schema\automation\rebuild-from-local-bau.ps1" -ProviderPort 5434 -GovernancePort 5434
```

See the [local schema and migration guide](models/schema/local-schema-and-migration-guide.md) for credentials, prerequisites and verification, and the [automation README](models/schema/automation/README.md) for the available loaders.

