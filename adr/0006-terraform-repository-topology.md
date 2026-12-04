# ADR 0006: Terraform repository topology and database ownership

## Status

Open — decision pending. The architecture approvers decide.

## Date

2026-12-03

## Context

### The platform model

The simplest mode Teacher Services platform has is were one repo holds one service. The repo's Terraform creates the service's database, deploys the app and hands the database address straight to the app:

```hcl
secret_variables = {
  DATABASE_URL = module.postgres.url
}
```

Nothing crosses a repo boundary, so there's nothing to coordinate. Our infra team knows this model well. It works when one service owns a database and nothing else touches it.

### Why EPR doesn't fit it everywhere

Some of our databases will fit. In the [container view](../../../../education-provider-registry-docs/documentation/service/container-diagram.md), Access Control and Data Stewardship each own a database that no other service uses.

The data flow doesn't fit. These pieces are shared between services, or exist to move data between them:

```mermaid
%%{init: {"flowchart": {"htmlLabels": false, "padding": 30, "wrappingWidth": 260, "nodeSpacing": 30, "useMaxWidth": false}, "themeVariables": {"fontFamily": "Arial, Helvetica, sans-serif", "fontSize": "14px"}}}%%
flowchart LR
    BAU[("BAU copy (SQL Server)")] --> ADF["Data Factory<br/>daily load"]
    subgraph TX["Transactional server"]
        E[("establishment")]
        G[("governance")]
    end
    ADF --> E
    ADF --> G
    subgraph RD["Read server"]
        R[("read_projection")]
    end
    E -->|logical replication| R
    G -->|logical replication| R
    R --> WEB["Website"]
    R --> API["Public API"]
```

1. **One server, two databases.** The establishment and governance databases share the transactional server because they're in the same security zone. A server can only have one Terraform owner.
2. **One read store, two readers.** The website and the public API both read the Read Projection. They know nothing about the Establishment and Governance APIs or their databases, and never need anything from them.
3. **Replication ties the two servers together.** The read server subscribes to both transactional databases, so it needs the transactional server's address and two replication logins. The transactional server needs logical replication turned on, with slot and sender limits sized for those subscriptions. Each server has settings that exist for the other.
4. **The ETL touches three databases.** Data Factory reads the BAU copy and writes both transactional databases, so it needs connection details for all three. It's also temporary. We retire it once EPR becomes the source of truth ([ADR 0001](../../../../education-provider-registry-docs/adr/0001-use-azure-data-factory-for-private-beta-data-synchronisation.md), [ETL infrastructure specification](../../data/etl/infrastructure-specification.md)), so we want to be able to remove it cleanly.
5. **One Front Door, two hostnames.** The website and the API share a Front Door profile.

That's the problem. If we give each database to an API, someone still has to own the shared pieces, and the ETL has to reach into several repos. If one repo creates all the databases, it can configure the ETL too. But then every API depends on infrastructure from another repo, which may or may not have been deployed.

### Where we are today

The data repo (`education-provider-registry-data`) is the nearest thing we have to a shared layer. Its Terraform creates the Front Door and its domains, and it holds the Read Projection Terraform. The transactional server and the Data Factory carry its short name, `eprdat`.

The SQL server holding the BAU copy carries the public API's short name, `eprapi`. We need to confirm which repo creates it.

On 7 October we agreed to move each database into the app that uses it ([pre-design, R13](../../data/etl/design/bau-to-gias-periodic-sync-pre-design.md#git-repository-structure-and-database-ownership)). The [topology document](../../../../education-provider-registry-docs/documentation/service/etl/epr-data-platform-topology-and-replication.md#git-repo-structure) repeats that plan:

- The Establishment API repo owns the transactional server and the establishment database.
- The Governance API repo owns the governance database, on the Establishment API's server.
- The web repo owns the read server and the Read Projection.

Neither API repo exists yet. The plan leaves two things open: the "cross-repository infrastructure contract" between the two API repos, and the owner of the shared resource group. It also leaves Data Factory where it is.

## Decision required

We need to decide:

- where the Terraform for shared infrastructure lives
- how connection details pass from one repo to another
- where the ETL is configured, and how we retire it

This ADR is about Terraform. It doesn't change who owns the databases. In every option, the Establishment API owns the establishment database and the Governance API owns the governance database, as the [container view](../../../../education-provider-registry-docs/documentation/service/container-diagram.md#data-ownership-and-publication) shows. The owning teams keep their schemas and publications, and the read side keeps its subscriptions and read models, as the [replication specification](../../../../education-provider-registry-docs/documentation/service/etl/epr-logical-replication-configuration.md) sets out. The options differ in where the Terraform that creates the servers and databases lives. They work with any number of servers. How many servers we run is a separate decision, agreed on 7 October (R12).

## Decision

Pending. We have not selected an option.

## Options

### Option 1: One repo for everything

Put all EPR code and all Terraform in one repo.

```text
education-provider-registry/
|-- src/              website, public API, shared library, later the domain APIs
`-- terraform/
    |-- data-platform/    servers, databases, replication settings
    |-- etl/              Data Factory
    |-- domains/          Front Door
    `-- apps/             one folder for each app
```

**Is it hard?** Not technically. Path filters, CODEOWNERS and merging git history are routine. The harder part is the size of the move, and the move doesn't remove the Terraform dependencies by itself. It brings them into one repo, where we'd still split the Terraform into separate roots and state, to keep plans small and limit the blast radius of each change.

**The ETL** sits in the same repo as the databases it loads.

What's good:

- One pull request can change the schema, the app and the infrastructure together.
- There's one version of the shared query library. Today the public API uses 0.0.55 and the website uses 0.0.61 ([software inventory](../../../../education-provider-registry-docs/documentation/service/software/software-inventory.md)).

What it costs:

- The platform's Makefile and shared workflows assume one service per repo. `SERVICE_SHORT` names the resource group, the Key Vaults and the state storage. We'd be working against the tooling.
- Merging four repos means moving history, Sonar projects, Dependabot settings, branch protection and secrets in the middle of beta.
- Anyone with write access can propose changes to production database Terraform. CODEOWNERS can control that, but it's one more thing to get right.
- CI gets slower and more complicated as the repo grows.

### Option 2: Each service owns its database

This is the 7 October plan. It applies the platform model as far as it goes. Each API's repo creates its own database: the Establishment API creates the establishment database, and the Governance API creates the governance database. The two databases share the transactional server, so one repo has to create the server, and the plan gives it to the Establishment API. The web repo creates the read server and the Read Projection. The data repo configures the data flow: the ETL into the transactional databases, and the replication into the Read Projection.

```text
education-provider-registry-establishment-api/   (new)
`-- terraform/   API, transactional server, establishment database
education-provider-registry-governance-api/      (new)
`-- terraform/   API, governance database on the transactional server
education-provider-registry-web/
`-- terraform/   website, read server, read_projection database
education-provider-registry-public-API/
`-- terraform/   API only; uses the web repo's database
education-provider-registry-data/
`-- terraform/   Data Factory, replication into the Read Projection
```

**The ETL** and the replication sit in the data repo. It gets its logins from the two API repos, and the read server's details from the web repo.

An arrow means "needs something from":

```mermaid
%%{init: {"flowchart": {"htmlLabels": false, "padding": 30, "wrappingWidth": 260, "nodeSpacing": 30, "useMaxWidth": false}, "themeVariables": {"fontFamily": "Arial, Helvetica, sans-serif", "fontSize": "14px"}}}%%
flowchart LR
    GOV["Governance API repo"]
    EST["Establishment API repo"]
    WEB["Web repo"]
    API["Public API repo"]
    DATA["Data repo<br/>(ETL and replication)"]

    GOV -->|"server ID<br/>and address"| EST
    API -->|"database login"| WEB
    DATA -->|"server address<br/>and logins"| EST
    DATA -->|"logins"| GOV
    DATA -->|"server address<br/>and login"| WEB
    EST -.->|"slot limits sized<br/>for the subscriptions"| DATA
```

What's good:

- The infra team knows the model.
- Each team can change its own database without waiting for anyone.
- It fits Access Control and Data Stewardship perfectly.

What it costs:

- Each shared piece belongs to one of its users. The Governance API owns its database, but the server under it belongs to the Establishment API. The public API reads a database that belongs to the web repo.
- Five repos depend on each other in five places. A new environment has to be built in order: the Establishment API before the Governance API, the web repo before the public API, and the data repo last.
- Replication is configured in the data repo, but it joins servers that belong to the Establishment API and web repos. Adding a subscription can mean changing server settings in the Establishment API repo.
- App pipelines carry production database servers. Deploying one app can change a server that other teams rely on.
- The transactional server's future owner doesn't exist yet. We'd keep the server in the data repo for now and move its state later, with live data on it.
- Retiring the ETL means removing logins and secrets from three repos.

### Option 3: One infrastructure repo for all of EPR

Put all the Terraform, including each app's deployment, in one infrastructure repo. App repos only build and publish images.

```text
education-provider-registry-infrastructure/
`-- terraform/
    |-- data-platform/    servers, databases, replication settings
    |-- etl/              Data Factory
    |-- domains/          Front Door
    `-- apps/
        |-- web/          AKS deployment, image tag set here
        `-- public-api/
education-provider-registry-web/          code and image build only
education-provider-registry-public-API/   code and image build only
```

**The ETL** sits in the infrastructure repo.

What's good:

- There's one place to look. Every dependency is inside one codebase, so there's no contract between repos.
- One team owns all the infrastructure.
- One pipeline can build a new environment from nothing.

What it costs:

- Any app change that touches configuration, like a new setting or a replica count, needs a pull request in the infrastructure repo.
- A release takes two steps: build the image, then bump its tag in the infrastructure repo.
- Review apps get harder. A pull request in an app repo would have to create its environment from another repo.
- We'd still need separate roots and state inside the repo, to keep plans small and limit the blast radius of each change.
- It takes app deployment away from the app teams, which isn't how the platform works.

### Option 4: A shared data platform repo, with apps that deploy themselves

Two rules decide where anything lives:

1. If only one service uses it, it lives with that service, in the standard platform pattern.
2. If more than one service uses it, or the data flow needs it, it lives in the data platform repo.

The data platform repo is the data repo we already have. It owns the shared infrastructure:

- both servers and the shared databases
- the replication settings, and the network rules between the two servers
- the BAU copy and the ETL
- the Front Door

App repos keep deploying themselves as they do now. The only difference is that they read their database logins from the data platform's Key Vault instead of creating a database. The APIs still own their databases. The Establishment API and the Governance API manage their schemas and contents through migrations. The data platform's Terraform only creates the servers and the empty databases.

```text
education-provider-registry-data/           shared layer, reviewed by the infra team
`-- terraform/
    |-- data-platform/    both servers, shared databases, replication settings,
    |                     network rules, a login for each consumer
    |-- etl/              Data Factory, BAU connection, pipelines
    `-- domains/          Front Door (already in its own state)
education-provider-registry-web/
`-- terraform/application/    AKS deployment; reads its login from Key Vault
education-provider-registry-public-API/
`-- terraform/application/    AKS deployment; reads its login from Key Vault
```

```mermaid
%%{init: {"flowchart": {"htmlLabels": false, "padding": 30, "wrappingWidth": 260, "nodeSpacing": 30, "useMaxWidth": false}, "themeVariables": {"fontFamily": "Arial, Helvetica, sans-serif", "fontSize": "14px"}}}%%
flowchart LR
    subgraph DP ["Data platform repo"]
        SRV["Servers, shared databases,<br/>replication settings"]
        ETL["ETL"]
        ETL --> SRV
    end
    WEB["Web repo"] --> SRV
    API["Public API repo"] --> SRV
    EST["Establishment API repo<br/>(later)"] --> SRV
    GOV["Governance API repo<br/>(later)"] --> SRV
    AC["Access Control repo (later)<br/>own database, standard pattern"]
    DS["Data Stewardship repo (later)<br/>own database, standard pattern"]
```

**The ETL** sits in the data platform repo, in a root and state of its own, next to the databases it loads. To retire it, we destroy that root, and nothing else changes.

What's good:

- Two rules tell you where anything lives.
- Dependencies point one way. Apps depend on the data platform. Apps never depend on each other, and the data platform never depends on an app.
- A new environment is built in two steps: first the data platform, then the apps in any order.
- The replication settings for both servers sit together, so one pull request can change both sides.
- The infra team reviews all shared infrastructure in one repo. That matches the [topology document](../../../../education-provider-registry-docs/documentation/service/etl/epr-data-platform-topology-and-replication.md), which says DevOps owns the servers, the databases and the networking.
- It's close to what the data repo does today.

What it costs:

- The APIs own their databases, but their Terraform doesn't create them. That's a change from the platform model.
- An app can't deploy to an environment until the data platform has.
- Adding a database or a new reader needs a pull request in the data platform repo as well as in the app repo.
- The data platform repo becomes critical. A mistake there affects every service.

**Variant: the ETL in a repo of its own.** Retiring the ETL would then be as simple as archiving a repo. The cost is that every new repo brings its own resource group, Key Vaults, state storage and pipeline credentials in every environment.

## Comparison

| | 1. One repo | 2. Each service owns its database | 3. One infrastructure repo | 4. Shared data platform |
| --- | --- | --- | --- | --- |
| Where a database's Terraform lives | One repo | With the API that owns the database. Each shared server sits with one of its users | One repo | Shared pieces in the data platform. Everything else with its service |
| Links between repos' Terraform | None | Five. Two between peer apps, and three from the data repo to the database owners | None, but every app release needs a pull request in the infrastructure repo | Four, all to the data platform. Two during beta |
| Building a new environment | Roots in order, in one repo | Five repos in order, with the data repo last | One pipeline | Data platform, then apps in any order |
| Fit with the platform template | Poor. The tooling assumes one service per repo | Close. The shared pieces need links between repos | Poor. Apps don't deploy themselves | Close for apps, apart from where their login comes from. The shared layer is new |
| Where the ETL is configured | Same repo as the databases | Data repo. Its logins come from two API repos | Same repo as the databases | Same repo as the databases, in its own root |
| Retiring the ETL | Destroy one root | Changes in three repos | Destroy one root | Destroy one root |
| The 7 October plan | Replaced | Kept | Replaced | Replaced |
| Change from today | Very large | Large | Large | Small |

## Links between repos

Options 2 and 4 both have repos that depend on Terraform in another repo. These points apply to both.

### When one repo has to deploy first

- **The platform already works this way.** The template's app root starts with `cluster_data`, which looks up a cluster that the app didn't create. The virtual network, the database subnet and the monitoring stack work the same way.
- **A lookup fails early.** If the other repo hasn't deployed, a `data` source stops the plan with an error that names the missing resource or secret, before anything changes.
- **Review apps don't need the other repo.** The template already runs review apps against an in-cluster Postgres (`deploy_azure_backing_services = false`).

### Passing connection details

| Method | What it gives | What to watch |
| --- | --- | --- |
| Look up a resource by its platform name with a `data` source | Host names and resource IDs. Names follow the platform convention, so they're predictable | Not for secrets |
| Key Vault secrets with agreed names | A login for each consumer, readable only by that consumer. All our secrets already live in Key Vault ([IDENTITY-05](../../../../education-provider-registry-docs/documentation/service/deployment-diagram.md#identity-and-secrets)) | The owning repo has to grant each consumer read access |
| Read another repo's state with `terraform_remote_state` | Any output of the other root | State holds every value its root creates, including the server admin password. It also ties consumers to output names in another repo |
| GitHub secrets or variables | Quick to set up | Goes against our rule that secrets live in Key Vault (IDENTITY-05) |

With Key Vault, an app's Terraform changes very little from the platform template. In this example the public API reads its Read Projection login. `owner_short` is the short name of the repo that owns the database, and the names are examples:

```hcl
data "azurerm_key_vault" "owner" {
  name                = "${var.azure_resource_prefix}-${var.owner_short}-${var.config_short}-inf-kv"
  resource_group_name = "${var.azure_resource_prefix}-${var.owner_short}-${var.config_short}-rg"
}

data "azurerm_key_vault_secret" "database_url" {
  name         = "READ-PROJECTION-API-DATABASE-URL"
  key_vault_id = data.azurerm_key_vault.owner.id
}

module "application_configuration" {
  # ...
  secret_variables = {
    DATABASE_URL = data.azurerm_key_vault_secret.database_url.value
  }
}
```

Replication and ETL logins can travel the same way, so nobody passes a password by hand. The repo that owns a secret keeps the list of who can read it. That list is configuration, so the owner doesn't depend on the consumer's Terraform.

## Open questions

1. Which repo creates the SQL server that holds the BAU copy? Its name carries the public API's short name.
2. If repos pass logins through Key Vault, which identity grants a consumer read access to another repo's secrets? We need the platform team for this.
3. Where do the SQL steps run? Roles, grants, publications and subscriptions need a route to private databases, and GitHub-hosted runners don't have one.
4. Will Access Control and Data Stewardship have their own servers? If they share the transactional server, they become shared pieces too.

## Whichever option we choose

1. Record the decision in R13 and in the Git repo structure section of the topology document.
2. Protect database Terraform wherever it lives: CODEOWNERS for the infra team, a second reviewer for production ([PIPELINE-01](../../../../education-provider-registry-docs/documentation/service/deployment-diagram.md#pipeline-and-supply-chain)), and `prevent_destroy` on servers and databases.
3. Move resources between states with `import` and `removed` blocks. Never destroy and recreate a database to move it.
4. Decide whether server names should follow their owners. The [deployment view](../../../../education-provider-registry-docs/documentation/service/deployment-diagram.md) gives the read server the web repo's short name (`eprweb`) and the transactional server the data repo's (`eprdat`). Azure can't rename a server, so changing a name means building a new one.
