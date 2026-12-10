# Education Provider Registry: public beta deployment

This document covers request handling, data flows, deployment, secrets and network security.

- [Secrets deployment view](secrets-deployment-diagram.md): Key Vault dependencies and secret delivery.
- [Logging deployment view](logging-deployment-diagram.md): log collection, destinations and configuration.
- [Application metrics and alerting view](application-metrics-and-alerting-deployment-diagram.md): metric collection, dashboards and deployment-alert integration.





## Deployment overview

See [Environment information](#environment-information) for the current environment mapping. 

```mermaid
%%{init: {"wrap": true, "c4": {"width": 260}}}%%
C4Deployment

    UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="3")

    System_Ext(consumer, "API consumer", "Third-party system")
    System_Ext(browser, "Public user", "Browser. Anonymous, read-only.")
    
    System_Ext(fauapi, "FaUAPI", "DfE API catalogue")
    

    Boundary(sub, "s189-teacher-services-cloud-{env}", "EPR {service-env} subscription") {
        Deployment_Node(afd, "s189{env-code}01-eprdat-dom-fd", "Azure Front Door", "Global edge. Premium proposed (O7).") {
            Container(webEp, "Website endpoint", "[service-domain]", "WAF prevention mode<br/>Managed and custom rules")
            Container(apiEp, "API endpoint", "api.[service-domain]", "Own WAF policy<br/>")
        }
        Deployment_Node(vnet, "s189{env-code}01-tsc-{env}-vnet", "Azure virtual network") {
            Deployment_Node(aks, "s189{env-code}01-tsc-{env}-aks", "Teacher Services Cloud AKS cluster", "Shared with other TSC services") {

                Deployment_Node(platform, "{platform-namespace}", "Shared TSC platform services", "") {
                Container(ingress, "Shared ingress controller", "TSC platform. nginx, moving to Traefik.", "Public load balancer<br/>Port 80 off<br/>Trusts forwarded headers from anyone")
                }

                Deployment_Node(ns, "gias-{namespace-env}", "Kubernetes namespace", "") {
                    Container(web, "Website", "ASP.NET Core, 2+ pods", "Refuses requests without our Front Door ID<br/>GET and HEAD only<br/>Read-only DB role")
                    Container(api, "Public API", "ASP.NET Core, 2+ pods", "Refuses requests without our Front Door ID<br/>GET and HEAD only<br/>Own read-only DB role")
                }
            }
            Deployment_Node(readSrv, "s189{env-code}01-eprweb-{env-short}-pg", "PostgreSQL Flexible Server", "") {
                ContainerDb(projection, "Read Projection DB", "read_projection", "Published data only")
            }
            Deployment_Node(txSrv, "s189{env-code}01-eprdat-{env-short}-pg", "PostgreSQL Flexible Server", "") {
                ContainerDb(estDb, "Establishment DB", "establishment", "Transactional data")
                ContainerDb(govDb, "Governance DB", "governance", "Transactional data")
            }
        }
       
        Deployment_Node(sourceEtl, "Data source and ETL", "Logical grouping") {
            Deployment_Node(bauSrv, "s189{env-code}01-eprapi-{bau-env-short}-edubase-sql", "Microsoft SQL Server") {
                ContainerDb(bau, "BAU GIAS DB", "MSSQL", "Read replica source from BAU")
            }
            Container(adf, "s189{env-code}01-eprdat-{service-env}-adf", "Azure Data Factory; managed VNet", "BAU feed (O8)")
        }
    }


    Rel(browser, webEp, "HTTPS")
    Rel(consumer, apiEp, "HTTPS")
    Rel(webEp, ingress, "HTTPS<br/>Origin name checked")
    Rel(apiEp, ingress, "HTTPS<br/>Origin name checked")
    Rel(ingress, web, "HTTP in cluster")
    Rel(ingress, api, "HTTP in cluster")
    Rel(web, projection, "SQL over TLS<br/>verify-full")
    Rel(api, projection, "SQL over TLS<br/>verify-full")
    Rel(estDb, projection, "Logical replication<br/>TLS")
    Rel(govDb, projection, "Published columns only<br/>TLS")
    Rel(adf, bau, "Reads")
    Rel(adf, estDb, "Writes")
    Rel(adf, govDb, "Writes")

    %% Separate labels on paired request paths.
    UpdateRelStyle(browser, webEp, $offsetX="100", $offsetY="-120")
    UpdateRelStyle(consumer, apiEp, $offsetX="-20", $offsetY="-220")
    UpdateRelStyle(webEp, ingress, $offsetX="-200", $offsetY="-10")
    UpdateRelStyle(apiEp, ingress, $offsetX="-110", $offsetY="20")
    UpdateRelStyle(ingress, web, $offsetX="-60", $offsetY="-20")
    UpdateRelStyle(ingress, api, $offsetX="-70", $offsetY="20")

    %% Stagger the four labels entering the Read Projection.
    UpdateRelStyle(web, projection, $offsetX="-90", $offsetY="-20")
    UpdateRelStyle(api, projection, $offsetX="-180", $offsetY="50")
    UpdateRelStyle(estDb, projection, $offsetX="-40", $offsetY="-25")
    UpdateRelStyle(govDb, projection, $offsetX="-70", $offsetY="40")

    %% Separate ADF extraction and destination labels.
    UpdateRelStyle(adf, bau, $offsetX="-5", $offsetY="-85")
    UpdateRelStyle(adf, estDb, $offsetX="58", $offsetY="-35")
    UpdateRelStyle(adf, govDb, $offsetX="140", $offsetY="-80")

    UpdateElementStyle(webEp, $bgColor="#fef3c7", $fontColor="#78350f", $borderColor="#d97706")
    UpdateElementStyle(apiEp, $bgColor="#fef3c7", $fontColor="#78350f", $borderColor="#d97706")
    UpdateElementStyle(web, $bgColor="#e9f6ef", $fontColor="#18324b", $borderColor="#26775e")
    UpdateElementStyle(api, $bgColor="#eaf2fb", $fontColor="#18324b", $borderColor="#2165a5")
    UpdateElementStyle(projection, $bgColor="#DCFCE7", $fontColor="#14532D", $borderColor="#16A34A")
    UpdateElementStyle(estDb, $bgColor="#DBEAFE", $fontColor="#172554", $borderColor="#2563EB")
    UpdateElementStyle(govDb, $bgColor="#EDE9FE", $fontColor="#3B0764", $borderColor="#7C3AED")

```



## Environment information

| Environment | Azure subscription | AKS cluster selection | Kubernetes namespace | Resource prefix | Environment configuration | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Dev | `s189-teacher-services-cloud-test` | `test` | `gias-development` | `s189t01` | [development.sh](https://github.com/DFE-Digital/education-provider-registry-data/blob/main/global_config/development.sh) | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |
| Test | `s189-teacher-services-cloud-test` | `test` | `gias-test` | `s189t01` | [test.sh](https://github.com/DFE-Digital/education-provider-registry-data/blob/main/global_config/test.sh) | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |
| Pre-prod | `s189-teacher-services-cloud-production` | `production` | `gias-production` | `s189p01` | [preproduction.sh](https://github.com/DFE-Digital/education-provider-registry-data/blob/main/global_config/preproduction.sh) | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |
| Prod | `s189-teacher-services-cloud-production` | `production` | `gias-production` | `s189p01` | [production.sh](https://github.com/DFE-Digital/education-provider-registry-data/blob/main/global_config/production.sh) | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |


### Configuration inventory

This inventory describes the deployment overview's target configuration, not verified deployed settings. Names follow the supplied `Azureresources.csv` and shared-platform naming evidence; assigning existing servers to the target database roles still requires confirmation.

| Component or connection | Technology / location shown | Configuration or behaviour stated in the diagram | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| Public user | External browser | Anonymous, read-only website access over HTTPS. | 3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |
| API consumer | External third-party system | Calls the API endpoint over HTTPS; API access controls are defined in the security tables. | 3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |
| FaUAPI | External DfE API catalogue | Catalogue component only in this view; no request-proxy or deployment connection is drawn. | 15.1: Service provider inventory |  |
| `s189-teacher-services-cloud-{env}` | Azure subscription boundary | Owns the EPR environment resources shown. Resolve each shared resource's owning subscription separately. | 1.1: Asset inventory |  |
| `s189{env-code}01-eprdat-dom-fd` | Azure Front Door, outside the VNet | Global public edge; Premium remains proposed (O7). Shared profile ownership across environments must be confirmed. | 1.1: Asset inventory |  |
| Website endpoint | Front Door; `[service-domain]` | WAF prevention mode with managed and custom rules; target configuration. | 4.4: Firewalls and WAF | A02: Security Mis-configurations<br>A05: Injection |
| API endpoint | Front Door; `api.[service-domain]` | Separate API hostname and its own WAF policy. | 4.4: Firewalls and WAF | A01: Broken Access Control<br>A02: Security Mis-configurations |
| `s189{env-code}01-tsc-{env}-vnet` | Shared Azure virtual network | Contains the AKS cluster and PostgreSQL server groupings shown. | 1.1: Asset inventory |  |
| `s189{env-code}01-tsc-{env}-aks` | Shared Teacher Services Cloud AKS cluster | Shared with other TSC services; platform components and EPR workloads have separate logical groupings. | 1.1: Asset inventory |  |
| `{platform-namespace}` | Shared platform namespace or logical grouping | Platform-managed services; exact namespace scope requires confirmation. | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |
| Shared ingress controller | Platform AKS workload | nginx moving to Traefik; public load balancer; port 80 off; forwarded headers currently trusted from any caller. | 4.2: Secure network configuration | A02: Security Mis-configurations |
| `gias-{namespace-env}` | EPR Kubernetes namespace | Contains Website and Public API workloads. Use the environment table; pre-production and production currently share `gias-production`. | 1.1: Asset inventory<br>16.8: Environment separation | A02: Security Mis-configurations |
| Website | ASP.NET Core workload in EPR namespace | Target 2+ pods; refuses requests without the expected Front Door ID; GET/HEAD only; read-only database role. | 3.3: Data access controls<br>3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |
| Public API | ASP.NET Core workload in EPR namespace | Target 2+ pods; expected Front Door ID required; GET/HEAD only; its own read-only database role. | 3.3: Data access controls<br>3.8: Data flows | A01: Broken Access Control |
| `s189{env-code}01-eprweb-{env-short}-pg` | Read PostgreSQL Flexible Server in the VNet | Private subnet; no public access; zone-redundant HA shown as target. Existing eprweb server names do not prove target Read Projection use. | 1.1: Asset inventory<br>4.1: Secure application configuration<br>11.1: Data recovery | A02: Security Mis-configurations<br>A10: Mishandling of Exceptional Conditions |
| `read_projection` | Read Projection database on read server | Published data only; queried by the Website and Public API. This is logical replication, not the inventory's physical reporting replica. | 3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures |
| `s189{env-code}01-eprdat-{env-short}-pg` | Transactional PostgreSQL Flexible Server in the VNet | Private subnet; no public access; no route from public workloads is the target. Inventory confirms development/test names, not complete target provisioning. | 1.1: Asset inventory<br>3.12: Data segmentation<br>12.2: Secure network architecture | A06: Insecure Design |
| `establishment` | Establishment database on transactional server | Holds transactional Establishment data; receives ADF loads and publishes data to the Read Projection. | 3.8: Data flows<br>3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures |
| `governance` | Governance database on transactional server | Holds transactional Governance data; receives ADF loads; only the permitted published subset is replicated. | 3.8: Data flows<br>3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures |
| Data source and ETL | Logical grouping within the subscription view | Groups source SQL and ADF; does not mean ADF runs inside the SQL server or its network. | 3.8: Data flows |  |
| `s189{env-code}01-eprapi-{bau-env-short}-edubase-sql` | BAU Microsoft SQL Server | Hosts the BAU source. Confirmed development name: `s189t01-eprapi-dv-edubase-sql`; select BAU environment independently of application environment. | 1.1: Asset inventory |  |
| BAU GIAS DB | MSSQL database on BAU SQL server | Read-replica source from BAU; ADF reads it. Database name and environment-specific replica state are not established by this overview. | 3.8: Data flows |  |
| `s189{env-code}01-eprdat-{service-env}-adf` | Azure Data Factory with managed VNet | BAU feed reads SQL and writes both transactional databases. Network path and detailed deployment remain open (O8); development linked-service configuration has its own specification. | 1.1: Asset inventory<br>3.8: Data flows | A09: Logging and Alerting Failures |
| Public user to website endpoint | HTTPS | Website request entry through Front Door. | 3.8: Data flows<br>3.10: Encryption in transit | A04: Cryptographic Failures |
| API consumer to API endpoint | HTTPS | API request entry through Front Door. | 3.8: Data flows<br>3.10: Encryption in transit | A04: Cryptographic Failures |
| Website/API endpoints to shared ingress | HTTPS | Backend origin name checked. | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Shared ingress to Website/Public API | HTTP inside cluster | Ingress forwards requests to the appropriate workload; this hop is not shown as TLS. | 3.8: Data flows<br>3.10: Encryption in transit | A04: Cryptographic Failures |
| Website/Public API to `read_projection` | PostgreSQL over TLS | `verify-full` certificate/hostname validation; separate read-only workload roles. | 3.3: Data access controls | A01: Broken Access Control<br>A04: Cryptographic Failures |
| `establishment` to `read_projection` | PostgreSQL logical replication over TLS | Copies the permitted Establishment dataset; publication scope and configuration are covered by the replication specification. | 3.8: Data flows<br>3.10: Encryption in transit<br>3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures<br>A04: Cryptographic Failures |
| `governance` to `read_projection` | PostgreSQL logical replication over TLS | Published columns only; unpublished Governance PII must not enter the projection, including the initial copy. | 3.8: Data flows<br>3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures<br>A04: Cryptographic Failures |
| ADF to BAU GIAS DB | Read connection | Extracts source data; connection protocol, authentication and private routing are detailed in the ADF specification and require environment-specific verification. | 3.8: Data flows | A04: Cryptographic Failures |
| ADF to `establishment` and `governance` | Write connections | Loads transformed BAU data into both transactional databases; detailed target connection configuration is not shown. | 3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |

`{env}` is the platform environment (`test` or `production` for the current application mapping); `{env-code}` is the owning subscription code (`d`, `t` or `p`); `{service-env}` is the application environment; `{env-short}` and `{bau-env-short}` are short environment codes (`dv`, `ts`, `pp`, `pd`). `{namespace-env}` follows the actual namespace mapping. Resolve placeholders per resource rather than assuming all resources share the same environment values.

### Security Information and Event Management (SIEM)

See the [logging deployment view](logging-deployment-diagram.md#logging-configuration) for collection destinations and the limits of the current central-SIEM integration.

Logging requirements for Key Vault and BAU MSSQL remain to be reviewed separately; neither is covered by that view.




## Hostnames and endpoints

| Hostname | Serves | Front Door | Origin | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- | --- |
| `[service-domain]` | Website and downloads | Own endpoint, WAF policy and rate limit | `[web-origin].teacherservices.cloud` on the shared ingress | 1.2: Unauthorised asset management<br>4.4: Firewalls and WAF | A01: Broken Access Control<br>A02: Security Mis-configurations |
| `api.[service-domain]` | Public API | Own endpoint, WAF policy and rate limit | `[api-origin].teacherservices.cloud` on the shared ingress | 1.2: Unauthorised asset management<br>4.4: Firewalls and WAF | A01: Broken Access Control<br>A02: Security Mis-configurations |
| `*.teacherservices.cloud` origin names | Nothing public | None. Requests without our Front Door ID get a 403. | Shared ingress | 1.2: Unauthorised asset management<br>4.4: Firewalls and WAF | A01: Broken Access Control<br>A02: Security Mis-configurations |

Why a separate API hostname:

- **Different limits.** People and machines behave differently. Register early career teachers serves its API under its main domain and had to raise its single limit to 2,000 requests for everyone.
- **Different WAF tuning.** We can tune the API's rules for JSON calls without loosening the website's.
- **Clear logs.** Each hostname gets its own WAF and access logs.
- **It fits the module.** The domains module takes one origin for each call, so we call it once per hostname.

## Request paths

| Path | Hops | Security at each hop | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| Website | Browser -> Front Door -> shared ingress -> website pod -> Read Projection DB | WAF and rate limit at the edge. Origin lock and host check in the pod. Read-only role on the database. | 3.3: Data access controls<br>3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |
| Public API | Consumer -> Front Door -> shared ingress -> API pod -> Read Projection DB | As the website, plus the key check and per-consumer limit if ADR 0005 chooses keys (O1, O2) | 3.3: Data access controls<br>3.8: Data flows | A01: Broken Access Control |
| Downloads | Browser -> Front Door -> shared ingress -> website pod -> download files | Files hold published data only. Cached at the edge with a set lifetime and purgeable (published download caching and expiry, O30). | 3.4: Data retention | A01: Broken Access Control<br>A04: Cryptographic Failures |
| Replication | Read server -> transactional server | Started by the read server. Publications list their columns. TLS. | 3.8: Data flows<br>3.10: Encryption in transit<br>3.12: Data segmentation | A01: Broken Access Control<br>A08: Software or Data Integrity Failures<br>A04: Cryptographic Failures |
| BAU feed | Data Factory -> BAU MSSQL database, then -> transactional databases | Both ends are in S189. Managed identity. Network path still open (O8). | 3.8: Data flows | A01: Broken Access Control<br>A04: Cryptographic Failures |
| Deploy | GitHub Actions -> Azure and AKS | OIDC, one credential for each environment. Production needs a second reviewer. | 4.6: Secure asset administration<br>6.8: Role-based access control | A08: Software or Data Integrity Failures |
| Catalogue | GitHub Actions -> FaUAPI | Publishes the OpenAPI spec when it changes (O18) | 15.1: Service provider inventory |  |
| Engineer access | Engineer -> Entra sign-in with MFA -> Azure and AKS -> `konduit.sh` tunnel -> database | Named accounts, PIM elevation, no standing admin | 4.6: Secure asset administration<br>5.4: Dedicated administrator accounts<br>6.5: Administrative MFA | A07: Authentication Failures |
| Direct origin call | Anyone -> shared ingress -> pod | Refused with a 403 by the pod. Alerts on spikes. | 1.2: Unauthorised asset management | A01: Broken Access Control |

## Security tables

Control IDs are local to this document and numbered independently within each section. They are separate from Baseline safeguard numbers, OWASP categories and identifiers in earlier source material.

### Edge: Front Door and WAF

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| EDGE-01 | Every public request enters through our Front Door | Front Door website and API endpoints | 4.4: Firewalls and WAF<br>12.2: Secure network architecture | A01/1: Deny by default |
| EDGE-02 | WAF in prevention mode on both endpoints, with the Microsoft default rule set and bot manager. Managed rules need Premium and either a domains module change or our own WAF policy. | Website and API endpoints | 4.4: Firewalls and WAF | A02/1: Repeatable environment hardening<br>A05/2: Server-side input validation |
| EDGE-03 | Rate limit by client IP, set separately for each hostname. Website starts at 300 per IP in 5 minutes. | Both endpoints | 4.4: Firewalls and WAF | A01/7: Rate limiting<br>A10/3: Rate limits and resource quotas |
| EDGE-04 | HTTPS only. HTTP redirects to HTTPS. TLS 1.2 minimum, managed certificates. | Both endpoints | 3.10: Encryption in transit | A04/6: Strong cryptography and key management<br>A04/7: Encryption in transit<br>A04/10: Encrypted protocols<br>A04/16: Deprecated cryptography avoidance |
| EDGE-05 | Front Door caches named static paths and versioned download files only. Never API responses. | Website endpoint | 3.4: Data retention | A04/4: Sensitive data minimisation |
| EDGE-06 | A forged `X-Forwarded-For` can't dodge the rate limit, IP block or geo-block. Tested on a deployed Front Door. | Both endpoints | 4.4: Firewalls and WAF | A01/10: Access control tests |
| EDGE-07 | The `block_ip` rule is created ready to fill during an incident, and `allow_aks` stays off, so other tenants' cluster traffic isn't exempt from our rate limit | Both endpoints | 4.4: Firewalls and WAF | A01/7: Rate limiting |

### Ingress and origin lock

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| ING-01 | Middleware, first in the pipeline, refuses any request without our Front Door ID in `X-Azure-FDID`. 403 with no body. Health path exempt. | Website and API pods | 1.2: Unauthorised asset management<br>4.4: Firewalls and WAF | A01/1: Deny by default |
| ING-02 | Requests to the default ingress hostnames get a 403 and no content | Shared ingress, enforced by pods | 1.2: Unauthorised asset management | A01/1: Deny by default |
| ING-03 | `AllowedHosts` set to the real hostnames | Pods | 16.7: Application infrastructure hardening | A02/1: Repeatable environment hardening |
| ING-04 | Page size, query length, body size and timeouts set in the app, because the shared ingress allows 50 MB bodies and 120-second timeouts | Pods | 16.7: Application infrastructure hardening | A01/7: Rate limiting<br>A05/2: Server-side input validation<br>A10/3: Rate limits and resource quotas<br>A10/5: Validation and central error handling |

### Workloads in AKS

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| AKS-01 | GET and HEAD only. Other methods get a 405. | Pods | 4.1: Secure application configuration | A01/1: Deny by default |
| AKS-02 | Non-root, read-only root filesystem, no service account token. The image is non-root today, but the deployment doesn't enforce it. | Pods | 16.7: Application infrastructure hardening | A02/1: Repeatable environment hardening<br>A02/2: Minimal runtime platform |
| AKS-03 | Drop all Linux capabilities and set `allowPrivilegeEscalation: false` and a `RuntimeDefault` seccomp profile, if the application module can set them | Pods | 16.7: Application infrastructure hardening | A02/1: Repeatable environment hardening<br>A02/2: Minimal runtime platform |
| AKS-04 | HTTP Strict Transport Security (HSTS) for one year, CSP, `nosniff`, referrer and permissions policies. No CORS unless agreed. | Pods | 16.7: Application infrastructure hardening | A01/2: Shared access controls and CORS<br>A02/6: Security headers<br>A04/7: Encryption in transit |
| AKS-05 | Safe errors with a correlation ID. Health endpoints say only up or down. | Pods | 4.1: Secure application configuration | A02/8: Central error configuration<br>A10/1: Local error handling<br>A10/2: Global exception handling<br>A10/5: Validation and central error handling |
| AKS-06 | Public pods can't reach the transactional server | Namespace network policy, or subnet rules | 3.12: Data segmentation<br>12.2: Secure network architecture | A02/5: Component and tenant segmentation<br>A06/7: System and network tier separation |
| AKS-07 | Default-deny network policy in our namespace, allowing only ingress from the controller, egress to the read server, DNS, and anything the key check needs | Namespace | 12.2: Secure network architecture | A02/5: Component and tenant segmentation<br>A06/7: System and network tier separation<br>A06/8: Tenant isolation |

### Application controls

These controls are implemented in application code.

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| APP-01 | Use parameterised database queries | Website and API data-access code | 16.1: Secure development process | A05/1: Parameterised queries |
| APP-02 | Accept only allowlisted sort fields | Website and API request validation | 16.1: Secure development process | A05/2: Server-side input validation<br>A10/5: Input validation |
| APP-03 | Encode output for its rendering context | Website and API response generation | 16.1: Secure development process | A10/5: Output escaping |
| APP-04 | Neutralise CSV cells that could be interpreted as formulas | Download generation | 16.1: Secure development process | A05: Injection |

### Data

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| DATA-01 | Databases have no public endpoint | Both servers | 4.1: Secure application configuration | A02/5: Component and tenant segmentation<br>A06/7: System and network tier separation |
| DATA-02 | Publications name their columns. A build test fails if the projection holds a personal data column the DPIA doesn't publish. | Transactional server, pipeline | 3.12: Data segmentation | A01/3: Record ownership; A04/1: Data classification<br>A04/4: Sensitive data minimisation; A04/9: Classification-based controls<br>A08/1: Software and data integrity |
| DATA-03 | Clients connect with `verify-full`. Servers require TLS 1.2 or higher. Today the setting is `require`. | Both servers | 3.10: Encryption in transit | A04/3: Trusted cryptography; A04/6: Strong cryptography and key management<br>A04/7: Encryption in transit; A04/10: Encrypted protocols<br>A04/16: Deprecated cryptography avoidance |
| DATA-04 | Encryption at rest with Azure-managed keys on servers, backups and storage | Both servers, storage | 3.11: Encryption at rest<br>11.3: Recovery data protection | A04/5: Encryption at rest |
| DATA-05 | Zone-redundant HA on both servers in production. Today production gets none. | Both servers | 11.1: Data recovery<br>12.2: Secure network architecture | A10: Mishandling of Exceptional Conditions |
| DATA-06 | Geo-redundant backup on the transactional server. Point-in-time restore for 7 days, plus a nightly dump to storage. | Transactional server | 11.2: Scheduled backups<br>11.4: Recovery data isolation | A10: Mishandling of Exceptional Conditions |
| DATA-07 | Replication slots survive failover. Alert when a slot holds back too much WAL. | Both servers | 11.1: Data recovery | A10: Mishandling of Exceptional Conditions |

### Identity and secrets

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| IDENTITY-01 | Separate read-only database role and secret for the website and the API, on the read server only | Read server | 3.3: Data access controls<br>6.8: Role-based access control | A01/1: Deny by default<br>A01/3: Record ownership<br>A01/9: Established access control patterns |
| IDENTITY-02 | No app uses the server admin. Break-glass use raises an alert. | Both servers | 4.7: Default account management | A07/3: Default credential prevention |
| IDENTITY-03 | Engineers use named Entra accounts with MFA, and PIM for time-limited elevation | Azure, AKS | 5.4: Dedicated administrator accounts<br>6.5: Administrative MFA | A01/9: Established access control patterns<br>A07/1: Multi-factor authentication<br>A07/11: Trusted identity services |
| IDENTITY-04 | Pipeline uses OIDC, one credential for each environment, no client secrets in GitHub | GitHub Actions | 6.8: Role-based access control | A02/1: Repeatable environment hardening<br>A03/9: Pipeline and supply-chain hardening<br>A08/4: Pipeline segregation and access |
| IDENTITY-05 | All secrets live in Key Vault. Only the pipeline can read secrets in the namespace. | Key Vault, namespace | 3.3: Data access controls | A04/2: HSM key storage<br>A04/6: Strong cryptography and key management<br>A04/11: Password and token hashing<br>A07/3: Default credential prevention |
| IDENTITY-06 | Key Vault public network access off, or limited to the pipeline and cluster, with soft delete and purge protection on | Key Vault | 4.1: Secure application configuration<br>3.11: Encryption at rest | A02/4: Cloud storage permissions |
| IDENTITY-07 | Database passwords for now. Entra workload identity is the target. | Pods | 5.2: Password security | A04/11: Password and token hashing<br>A07/3: Default credential prevention |

### Pipeline and supply chain

| ID | Control | Where | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| PIPELINE-01 | Branch protection with one independent approval. Production deploy needs a reviewer who isn't the author. | GitHub | 16.1: Secure development process | A03/9: Pipeline and supply-chain hardening<br>A08/3: Independent change review<br>A08/4: Pipeline segregation and access |
| PIPELINE-02 | Actions pinned to a commit SHA. Base images pinned by digest and rebuilt at least monthly. | GitHub, images | 16.1: Secure development process<br>16.2: Application vulnerability management<br>7.3: Automated OS patching | A03/6: Dependency version pinning<br>A03/8: Developer tooling updates<br>A03/9: Pipeline and supply-chain hardening |
| PIPELINE-03 | CodeQL, Dependabot, Snyk, secret scanning with push protection | GitHub | 7.1: Vulnerability management<br>16.2: Application vulnerability management | A03/4: Dependency vulnerability monitoring<br>A03/7: Unsupported component monitoring<br>A03/9: Pipeline and supply-chain hardening |
| PIPELINE-04 | SBOM stored with each release. Images scanned. | Pipeline | 2.1: Software inventory | A03/1: Software bill of materials<br>A03/4: Dependency vulnerability monitoring |
| PIPELINE-05 | Smoke test checks the refusals: direct origin call, write methods, and a missing key if keys are chosen | Pipeline | 1.2: Unauthorised asset management | A01/10: Access control tests |

### Logging and monitoring

Baseline **3.14**, **8.2** and **8.9** support is detailed in the logging view; diagnostic collection alone does not establish sensitive-data audit coverage or central-SIEM delivery. Baseline **13.1** support is limited to documented notification routes until security-event rules and an out-of-hours owner are agreed. See the [logging configuration](logging-deployment-diagram.md#logging-configuration) for the collection scope and limits.

See the [logging configuration](logging-deployment-diagram.md#logging-configuration) for collection, diagnostic settings, destinations, transport and ownership. See [application metrics and alerting](application-metrics-and-alerting-deployment-diagram.md#what-each-component-does) for metric collection, dashboards and deployment-alert integration.


## Encryption in transit, hop by hop

This is the connection matrix that baseline safeguard 3.10 and OWASP A04 ask for.

| Hop | Protocol | Certificate checked by | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- |
| Browser or consumer -> Front Door | HTTPS, TLS 1.2 minimum, 1.3 offered | Client, against the managed certificate | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Front Door -> shared ingress | HTTPS | Front Door, against the origin hostname | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Shared ingress -> pod | Plain HTTP on the cluster network | Nobody | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Pod -> read server | PostgreSQL over TLS | Pod, with `verify-full` |  | A04: Cryptographic Failures |
| Read server -> transactional server, replication | PostgreSQL over TLS | Read server. Subscription connection uses `verify-full`. | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Data Factory -> BAU and transactional | TLS | Data Factory | 3.10: Encryption in transit | A04: Cryptographic Failures |
| Pod -> FaUAPI, if ADR 0005 chooses a key check | HTTPS | Pod | 3.10: Encryption in transit | A01: Broken Access Control<br>A04: Cryptographic Failures |
| Engineer -> database | AKS API over TLS, then `konduit.sh` tunnel to TLS on the database | Engineer's tools | 4.6: Secure asset administration<br>3.10: Encryption in transit | A07: Authentication Failures<br>A04: Cryptographic Failures |
| Pipeline -> Azure and AKS | HTTPS with OIDC tokens | GitHub runner | 4.6: Secure asset administration<br>6.8: Role-based access control | A08: Software or Data Integrity Failures<br>A04: Cryptographic Failures |

## Who can reach what

The reachability matrix behind baseline safeguards 3.12 and 12.2. Each row needs a test that proves it.

| From | To | Allowed? | Enforced by | Baseline security support | OWASP support |
| --- | --- | --- | --- | --- | --- |
| Internet | Front Door endpoints | Yes | WAF and rate limits | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Internet | Shared ingress, default hostnames | Reaches the ingress, then refused | App origin lock, 403 | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Internet | Databases, Key Vault | No | Public access off | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Website and API pods | Read server | Yes, port 5432 only | DB roles, TLS, network policy | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Website and API pods | Transactional server | No | Network policy or subnet rules | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Other tenants' pods | Our databases | Network allows it today | DB roles and TLS only | 3.12: Data segmentation<br>12.2: Secure network architecture | A06: Insecure Design |
| Read server | Transactional server | Replication only | Subnet rules, because we can't edit `pg_hba.conf` | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |
| Pre-prod | Production | No | Separate namespaces, servers and credentials | 16.8: Environment separation | A02: Security Mis-configurations |
| Our pods | Internet | Only what we need | Egress network policy | 3.12: Data segmentation<br>12.2: Secure network architecture | A01: Broken Access Control<br>A06: Insecure Design |




























