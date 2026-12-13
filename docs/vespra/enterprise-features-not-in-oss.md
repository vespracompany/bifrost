# Enterprise features not in open source

Full list of the 22 features the enterprise offering adds on top of the OSS
build, extracted from `04-enterprise-gap.md` (clean-room sources only:
`docs/enterprise/*.mdx` and `ui/app/_fallbacks/enterprise/`; no enterprise
code was read).

Sizes are rough clean-room rebuild estimates: **S** = days in one package,
**M** = cross-cutting (new tables + API + UI), **L** = new subsystem.

## Entirely missing from OSS

| # | Feature | What it is | Size |
|---|---|---|---|
| 1 | RBAC | Roles + permissions over ~60 named resources (full enum visible in the UI fallback `lib/contexts/rbacContext.tsx`) | L |
| 2 | SSO / OIDC login | Auth0, Entra, Okta, Keycloak, Google Workspace, Zitadel, generic OIDC | M |
| 3 | SCIM 2.0 | Inbound user provisioning + background directory sync | M-L |
| 4 | Access profiles | Budget/rate-limit profiles attached to users and entities | M-L |
| 5 | Guardrails | Prompt guardrails: regex, secrets detection, Presidio, Azure PII, Bedrock Guardrails, Model Armor, 8+ third-party scanners | M (regex core) to L (vendor matrix) |
| 6 | Adaptive routing | Route to healthiest provider/key, hold refused keys, incidents dashboard | L |
| 7 | Circuit breaker | Failover on configurable HTTP header signals | M |
| 8 | Clustering / HA | Multi-node gossip state sync, service discovery, traffic distribution | L |
| 9 | Alerting | CEL alert rules scoped to VK/team/customer/budget; Slack/Teams/PagerDuty/webhook channels (OSS parses the config schema but it is inert) | M-L |
| 10 | Log exports | Offload payloads to S3/GCS/Azure Blob, keep searchable metadata | M |
| 11 | View-as-user | Read-only dashboard impersonation | S (once users exist) |
| 12 | Secret management | AWS/GCP/Vault/Azure Key Vault backends so keys are never plaintext in the DB | M |
| 13 | Branding | Custom logo/theme white-label | S |
| 14 | FinOps | Cost explorer, forecasts, anomaly detection | M |
| 15 | Dashboard API keys | Programmatic management API access (OSS management API is session-cookie only) | S-M |
| 16 | Data access control | Row-level visibility of keys/logs/dashboards by org position | L |
| 17 | Projects | Per-request cost/access scope | M |

## Partially present in OSS (foundation exists, enterprise adds a layer)

| # | Feature | Already in OSS | Enterprise adds | Size |
|---|---|---|---|---|
| 18 | Audit logs | Every management write calls `lib.RecordAuditChange` with before/after (`transports/bifrost-http/lib/auditchange.go:21`); records go nowhere | Persistence, signing, query API, Splunk/Sumo Logic/AWS Security Lake connectors | M |
| 19 | Teams / business units / customers | Customers and teams are first-class tables with budgets (`config_customers`, `config_teams`) | Business-unit level + user identity | M |
| 20 | Prompt deployments | Prompt + version tables exist (`config_prompts`, `config_prompt_versions`) | CEL rules + weighted strategy picking which version serves a request | M |
| 21 | Virtual MCP scoping | Core Virtual MCP config + reconciliation (`lib/config_virtual_mcp.go`, `config_virtual_mcps` tables) | Access-profile grants, DAC visibility, project assignment, cluster propagation | S-M |
| 22 | Workload identity | Vertex ADC + Bedrock AWS credential chain already work (flows doc 03) | Generalise to more providers + managed identity | S-M |

## Not code

- **In-VPC / managed deployment** (`docs/enterprise/invpc-deployments/`) —
  managed control plane, cross-region; an infra offering, not fork code.

## What cannot be learned from open sources (UNKNOWN)

- Whether enterprise reuses OSS tables (no `audit_*` table exists in the OSS
  schema).
- The licence-check mechanism and what `is_enterprise`
  (`transports/config.schema.json:4961-4963`) flips at runtime.
- The clustering transport (docs say "gossip-based"; nothing visible).
- How adaptive routing scores health.
- Whether enterprise handlers are added as extra routes or replace OSS
  handlers.

## Why the fork is well set up for these

The OSS code carries prepared seams the enterprise build plugs into: reserved
context keys (`BifrostContextKeyUserRoleID`, `core/schemas/bifrost.go:455`),
the in-memory audit records, the feature-flag `SyncDelegate` gossip hook
(`framework/featureflags/featureflags.go:86-120`), empty enterprise-named
tables (`enterprise_mcp_tool_groups`, `enterprise_mcp_tool_group_virtual_keys`),
and UI runtime registries whose default is an empty fallback. Most of the work
is building on those seams, not redesigning.

Suggested build order (multi-customer needs first): dashboard API keys + OIDC,
users + RBAC core, audit persistence, business units + access profiles,
guardrails regex core, alerting, secret-store backends, circuit breaker then
adaptive routing, clustering last, then the long tail. Full rationale in
`04-enterprise-gap.md`.
