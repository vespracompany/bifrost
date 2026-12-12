# 05 — Seams: where the system comes apart

A "seam" here is a place you can cut the system and replace one side: run a
different UI, swap a database, add a provider, or track upstream.

## Seam 1 — UI ↔ backend

**The UI is a pure client of the management API.** The React app
(`ui/`, Vite + TanStack Router + RTK Query) is compiled to static files and
embedded into the Go binary at build time, but nothing server-side renders
into it. Every screen calls the same REST API a script can call:

- Management API: `/api/...` (382 routes total, see
  `docs/vespra/01-inventory.md`). Examples used live in this evaluation:
  `POST /api/providers`, `POST /api/providers/{p}/keys`,
  `PUT /api/governance/virtual-keys/{id}`, `POST /api/mcp/client`,
  `PUT /api/config`.
- Inference API: OpenAI-compatible `/v1/chat/completions`, `/v1/responses`,
  plus provider-native surfaces (`/anthropic/...`, `/genai/...`, `/bedrock/...`)
  and `/v1/mcp/tool/execute`.
- Auth: session cookie from `POST /api/session/login` (bootstrap:
  `POST /api/session/setup` with the `BIFROST_SETUP_TOKEN`), virtual keys on
  inference (`x-bf-vk`). No dashboard API keys in OSS (enterprise feature).

**Can a separate UI run on the management API?** Yes — everything this
evaluation did (providers, keys, VKs, budgets, MCP clients, plugins, config)
was driven with `curl` only. What a replacement UI would miss:

- No OpenAPI spec served by the binary for the management API (the repo
  carries `docs/openapi/openapi.json`; check its freshness against the 382
  routes before relying on it — **UNVERIFIED** how complete it is).
- Some list endpoints serve from memory (`from_memory=true`) with rules about
  matching the DB (AGENTS.md "Listings served from memory"); a thin client
  should just use the default DB-backed mode.
- WebSocket channels exist for live updates (log tailing etc.); a minimal UI
  can poll instead.

## Seam 2 — Databases

| Store | Choices | Where configured | Notes from the live run |
|---|---|---|---|
| Config store | SQLite file (default), Postgres | `config_store` in config.json | Both ran. SQLite = `config.db`; Postgres created 76 tables. |
| Logs store | SQLite file (default), Postgres, ClickHouse | `logs_store` in config.json | SQLite = `logs.db` (18 tables). Postgres ran (18 tables). ClickHouse present in `tests/docker-compose.yml`, not exercised here — **UNVERIFIED**. |
| Vector store (semantic cache) | Weaviate, Qdrant, Redis, Pinecone | `vector_store` in config.json **only** (boot-time; `transports/bifrost-http/lib/config.go:1585-1597`; the PUT /api/config field is accepted but silently dropped — gotcha in `00-run-it.md`) | Weaviate ran live (direct + semantic cache hit). Others not exercised — **UNVERIFIED**. |

**What to standardise on (opinion, for Vespra):** Postgres for config + logs in
any multi-customer deployment (SQLite is single-node and the enterprise
clustering direction implies Postgres anyway), one vector store (Weaviate has
the most exercised path in the repo's own test fixtures). ClickHouse only if
log volume demands it.

## Seam 3 — Providers

Providers plug in behind the 30+ method `Provider` interface
(`core/schemas/provider.go`). Two categories (details in
`docs/vespra/02-architecture.md`): self-contained converters (Anthropic,
Bedrock, Gemini, …) and OpenAI-delegates (Groq, xAI, …). Adding one is a
contained, well-checklisted change — see the worked example in
`docs/vespra/06-change-guide.md`. 41 providers ship today
(`docs/vespra/01-inventory.md`).

Custom provider **URLs** are runtime config, no code needed: a provider entry
with a `base_url` override (used live in this evaluation to point `openai` at a
local mock) and full `custom_providers` support (the `brokenbox` fallback-demo
provider was one).

## Seam 4 — Plugins

Two loading modes (`docs/vespra/flows/09-custom-plugin.md`):

- **Built-in / in-process**: 14 plugins in `plugins/*` (governance, logging,
  telemetry, semanticcache, mocker, otel, maxim, jsonparser, compat, routing,
  prompts, modelcatalogresolver, warp, …), compiled into the binary, toggled
  via `POST /api/plugins`.
- **External `.so`**: `plugin.Open` via
  `framework/plugins/soloader.go` (`LoadPlugin`, line 70). Required symbols:
  `GetName`, `Cleanup`; optional `Init` + any hook (`PreLLMHook`,
  `PostLLMHook`, `HTTPTransportPreHook`, …). Needs a **dynamically linked**
  binary (`make build DYNAMIC=1`).

This is the cleanest seam for Vespra logic that must run per-request
(auth checks, tagging, custom routing) without forking core code.

## Seam 5 — Upstream sync

The fork (`vespracompany/bifrost`) tracks `maximhq/bifrost`. Facts:

- The pinned commit `f636ae65c0c5de345b874adbdd8cafe73c4ab816` sits on
  upstream `dev` (the fork's `dev` matches it). A deeper `git fetch` of upstream
  is needed to measure drift — this evaluation ran on a shallow-pinned tree.
- Upstream releases often (the repo carries release pipelines and a
  `docs/enterprise/release-cadence.mdx`); expect a steady merge cadence need.
- Hot folders (most merge-conflict-prone, from the inventory): `core/schemas/`
  (shared types everyone touches), `core/providers/openai/` (9+ providers
  delegate to it), `transports/config.schema.json` (source of truth, every
  feature adds keys), `Makefile`, `AGENTS.md`.
- Vespra's safest layering, in order of merge pain:
  1. **External plugins** (`.so`) — zero upstream conflicts.
  2. **New top-level packages** (`plugins/<name>/`, `vespra/…`) — conflicts only
     in `go.work`, `Makefile`, registration switches.
  3. **Small hooks upstream-style** — a context key, a registry entry, a
     delegate interface; single-point diffs.
  4. **Edits inside hot files** — last resort; each one is a recurring merge
     cost every upstream sync.

## Seam 6 — The enterprise overlay

The enterprise product is not a fork of this code: it replaces
`ui/app/_fallbacks/enterprise/` and plugs into reserved hook points
(`SyncDelegate`, audit records, `BifrostContextKeyUserRoleID`, config-schema
flags). See `docs/vespra/04-enterprise-gap.md`. The practical meaning for the
fork: **building those features ourselves is additive, not surgical** — the OSS
code is already shaped to accept overlays, so Vespra overlays can follow the
same pattern and keep the upstream diff small.
