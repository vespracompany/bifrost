# 04 — Enterprise gap map (clean-room)

This file maps what the enterprise offering adds, using **only** clean-room
sources:

- `docs/enterprise/*.mdx` — Maxim's public docs for the enterprise features.
- `ui/app/_fallbacks/enterprise/` — the OSS build's placeholder surfaces: typed
  stubs, response types, registry hooks, and "contact us" views that the
  enterprise build replaces at build time.

No enterprise source, images, binaries, licence keys, or `getmaxim.ai`
endpoints were read. Where the open sources are silent, the entry says
**UNKNOWN**.

## How the split works mechanically

- The enterprise UI is a separate tree that replaces files under
  `ui/app/_fallbacks/enterprise/` at build time (the OSS repo carries stubs).
- The OSS code already contains hook points the enterprise build plugs into:
  - Runtime registries in the UI (`ui/lib/registries/userPicker.tsx`,
    `modelLimitScopes.tsx`) whose default is the empty fallback.
  - `framework/featureflags` `SyncDelegate`
    (`framework/featureflags/featureflags.go:86-120`) — "an optional
    SyncDelegate hook for cluster gossip" (file doc, line 3).
  - `lib.RecordAuditChange` (`transports/bifrost-http/lib/auditchange.go:21`) —
    OSS handlers already record every config change; the doc comments say the
    "enterprise audit layer" writes them out. In OSS the records go nowhere.
  - Context keys reserved for identity: `BifrostContextKeyUserRoleID`
    (`core/schemas/bifrost.go:455`).
  - Config schema flags: `is_enterprise` under a plugin entry
    (`transports/config.schema.json:4961-4963`), plus declarative
    `alert_rules`/`alert_channels` sections (lines 2096, 2393) described as
    "synced into the enterprise config store at startup" — inert in OSS.
- The OSS database schema already carries enterprise-named tables
  (`enterprise_mcp_tool_groups`, `enterprise_mcp_tool_group_virtual_keys`) —
  empty in OSS.

## What already exists in OSS (do not rebuild)

Virtual keys, teams, customers, budgets, rate limits, per-key model allow-lists,
MCP grants, routing rules, model routers, the prompt repository (tables
`prompts`/`prompt_versions`), full request logging, Prometheus metrics, config
audit records (in memory only), Virtual MCP config reconciliation
(`transports/bifrost-http/lib/config_virtual_mcp.go`), and the base
governance plugin.

## Per-feature gap table

Size = rough build effort for Vespra to reproduce the feature on the fork:
**S** (days in one package), **M** (cross-cutting, new tables + API + UI),
**L** (new subsystem). Sizes are estimates, not commitments.

| Feature | Public doc says | Fallback surface exposes | In OSS backend | Gap | Size |
|---|---|---|---|---|---|
| **RBAC** | Roles + permissions over ~60 named resources (`docs/enterprise/rbac.mdx`) | `lib/contexts/rbacContext.tsx`: `RbacResource` enum (60 resources: Users, Teams, VirtualKeys, MCPGateway, GuardrailsConfig, …) + `RbacOperation` (Read, View, …); `rbacView.tsx` is a ContactUs placeholder | Nothing: no users, no roles, no permission checks. `BifrostContextKeyUserRoleID` context key reserved (`core/schemas/bifrost.go:455`) | Users model, roles, permission checks on every management route | **L** |
| **SSO / OIDC login** | Sign in via Auth0, Entra, Okta, Keycloak, Google Workspace, Zitadel, generic OIDC (`docs/enterprise/setting-up-*`) | `components/login/` fallback | OSS has local username/password sessions + setup token only (`handlers/session.go`) | OIDC provider flow, user provisioning, group mapping | **M** |
| **SCIM 2.0** | Inbound SCIM provisioning + background directory sync (`user-provisioning.mdx`) | `components/scim/wizard/` fallbacks | Nothing | SCIM server endpoints + sync jobs | **M-L** |
| **Audit logs** | Signed audit events, filtering, export (`audit-logs.mdx`); connectors for Splunk, Sumo Logic, AWS Security Lake (`audit-log-connectors/`) | `components/audit-logs/` fallback | **Half present**: every OSS management write already calls `lib.RecordAuditChange` with event name + before/after; no storage, signing, query API, or export | Persist records (table exists? **UNKNOWN** — no `audit_*` table in OSS schema), sign, query API, connectors | **M** |
| **Teams / business units / customers** | Org model: customers > business units > teams > users; budgets charged at each level (`teams-business-units-customers.mdx`) | `components/org-chart/`, `user-groups/` fallbacks; `businessUnitPicker` registry | **Mostly present**: customers and teams are first-class OSS tables (`config_customers`, `config_teams`) with budgets; business units and users are enterprise-only | Add business-unit level + user identity | **M** |
| **Access profiles** | Budget/rate-limit profiles attached to users and entities | `lib/types/accessProfile.ts`: full response types (`UserAccessProfile` with budgets, rate limits, VK ids, expiry); `accessProfileApi.ts` stubs return undefined | Nothing | Profile tables, resolution into the grant pipeline (`framework/grant`) | **M-L** |
| **Guardrails** | Prompt guardrails, regex, secrets detection, Presidio, Azure PII, Bedrock Guardrails, Model Armor, 8+ third-party scanners (`guardrails.mdx`) | `components/guardrails/` fallback; RBAC resources `GuardrailsConfig/Providers/Rules` | Nothing in OSS; plugin pipeline (PreLLMHook) is the natural seat | A guardrails plugin + provider integrations. Regex/secrets-only version is small; the 14-vendor matrix is the bulk | **M** (regex core) to **L** (vendor matrix) |
| **Adaptive routing** | Route to the healthiest provider/key; hold keys a provider refuses; incidents dashboard (`adaptive-routing/overview.mdx`) | `components/adaptive-routing/incidentsView.tsx` fallback | OSS has static routing rules, weighted keys, fallbacks. No health scoring or key hold-down | Health tracker per key/provider + routing decision plugin | **L** |
| **Circuit breaker** | Failover to a backup provider on configurable HTTP header signals (`circuit-breaker.mdx`) | `components/circuit-breaker/` fallback | OSS fallbacks are static chains, not signal-driven | Breaker state machine + config | **M** |
| **Clustering / HA** | Multi-node with gossip state sync, service discovery, traffic distribution (`clustering.mdx`) | `components/cluster/` fallback; `featureflags.SyncDelegate` hook; AGENTS.md rules repeatedly describe "a change applied on behalf of another process" and peer reloads | **Designed for, not present**: the live-store refresh rules already define peer semantics, but no gossip, discovery, or node registry in OSS | Gossip/memberlist, node registry, cluster fan-out of the sync delegate | **L** |
| **Alerting** | CEL alert rules scoped to VK/team/customer/budget, channels Slack/Teams/PagerDuty/webhook with SSRF protection and cooldowns (`alerting/`) | `components/alerting/` fallback; config schema already parses declarative `alert_rules`/`alert_channels` (inert) | Rule/channel schema parsing only | Evaluator on the metrics/logs stream + delivery workers | **M-L** |
| **Log exports** | Offload payloads to S3/GCS/Azure Blob, keep searchable metadata (`log-exports.mdx`) | — | OSS logs store (SQLite/Postgres/ClickHouse) holds everything locally | Object-storage writer + metadata split + backfill | **M** |
| **Prompt deployments** | CEL rules + weighted distribution pick which committed prompt version serves a request (`prompt-deployments.mdx`) | `components/prompt-deployments/` fallback | **Half present**: prompt + version tables exist in OSS (`config_prompts`, `config_prompt_versions`); no deployment/strategy layer | Strategy tables + CEL matcher in the prompt path | **M** |
| **Virtual MCPs (enterprise scoping)** | Access-profile grants, DAC visibility, project assignment, cluster propagation for Virtual MCPs (`virtual-mcps.mdx`) | `components/virtual-mcps/virtualMcpAccessProfiles.tsx` | **Core present in OSS**: `schemas.VirtualMCPConfig` + config reconciliation (`lib/config_virtual_mcp.go`) and the `config_virtual_mcps` tables; enterprise adds the scoping around them | The scoping (depends on access profiles + projects) | **S-M** on top of those |
| **View-as-user** | Read-only dashboard as another user (`view-as-user.mdx`) | `components/view-as/` fallbacks (banner + dialog) | Nothing (no users) | Impersonation session mode + audit | **S** once users exist |
| **Secret management** | AWS/GCP/Vault/Azure Key Vault backends so keys are never plaintext in the DB (`secret-management.mdx`) | — | OSS has at-rest AES-256-GCM encryption (`framework/encrypt`) when `encryption_key` is set — see `docs/vespra/07-security.md` for the default-plaintext finding | External secret-store backends behind the existing `SecretVar` resolution | **M** |
| **Workload identity** | Cloud-identity auth (no static keys) for providers (`workload-identity/overview.mdx`) | — | **Partially present**: Vertex supports Application Default Credentials; Bedrock uses AWS credential chain (flows doc 03) | Generalise to more providers + managed identity docs | **S-M** |
| **Branding** | Custom logo/theme (`components/branding/` fallback) | `components/branding/` fallback | Nothing; theme is OSS CSS (see change guide) | White-label switches | **S** |
| **FinOps** | Cost explorer, forecasts, anomalies, connections (`components/finops/` fallbacks) | 5 fallback views | OSS logs carry cost per request; model catalog carries pricing | Aggregation queries + dashboards | **M** |
| **API keys for the dashboard** | Programmatic management API access (`components/api-keys/` fallback) | fallback | Management API is session-cookie only in OSS | API-key table + auth middleware branch | **S-M** |
| **Data access control** | Row-level visibility of keys/logs/dashboards by org position (`data-access-control.mdx`) | `components/data-connectors/` fallback | Nothing | Filters woven through every list endpoint | **L** |
| **Projects** | Per-request cost/access scope (`projects.mdx`) | `components/projects/` fallback | Nothing | Project entity + request tagging | **M** |
| **In-VPC / managed deployment** | Managed control plane, cross-region (`invpc-deployments/`, `moving-from-oss/`) | — | Nothing (deployment concern, not code) | Infra work, not fork code | n/a |

## Suggested build order (multi-customer needs first)

1. **Dashboard API keys + OIDC login (M/S-M)** — a multi-customer gateway first
   needs people to log in and machines to call the management API.
2. **Users + RBAC core (L)** — every other enterprise feature keys off user
   identity and the `RbacResource` list is already published in the fallback
   enum, so the permission model can be mirrored exactly.
3. **Audit log persistence (M)** — OSS already records every change in memory;
   persisting + querying is the cheapest compliance win and depends on nothing.
4. **Business units + access profiles (M/M-L)** — completes the org model on top
   of OSS teams/customers.
5. **Guardrails regex core (M)** — first content-safety layer, no vendor
   dependency.
6. **Alerting (M-L)** — schema parsing already exists; high operational value.
7. **Secret-store backends (M)** — remove plaintext key storage (also fixes the
   OSS default, see security notes).
8. **Circuit breaker, then adaptive routing (M, L)** — static fallbacks already
   cover basic resilience; signal-based health is the differentiator.
9. **Clustering (L)** — last; the live-store rules already define peer
   semantics, so the work is transport (gossip), not semantics.
10. **Long tail** — view-as-user, branding, FinOps views, log exports, prompt
    deployments, Virtual MCP scoping, projects, DAC.

## What cannot be learned from open sources (UNKNOWN)

- Whether enterprise reuses OSS tables (e.g. do audit events persist into
  `config_*` tables, or a separate store). No `audit_*` table exists in the OSS
  schema.
- The licence-check mechanism and what `is_enterprise` in the config schema
  actually flips at runtime.
- The clustering transport (the docs say "gossip-based"; no code or protocol is
  visible).
- How adaptive routing scores health (the docs describe behaviour, not
  algorithms).
- Whether enterprise handlers are added as extra routes or replace OSS
  handlers.
