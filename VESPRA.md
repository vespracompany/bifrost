# VESPRA.md — Bifrost, mapped for the fork decision

**What this is:** a complete written map of the Bifrost AI gateway at pinned
commit `f636ae65c0c5de345b874adbdd8cafe73c4ab816`, produced by reading and
running the open-source code only. Everything here is docs; no product code
was changed.

## What Bifrost is

A high-performance AI gateway (Go) that puts one OpenAI-compatible API in
front of 41 LLM providers, with virtual keys, budgets, rate limits, fallback
routing, a semantic cache, full request logging, and an MCP (tool) gateway —
plus a React dashboard. ~11µs claimed overhead at 5,000 RPS. Apache-style
open core: the enterprise product (RBAC, SSO, clustering, guardrails, …) is
closed and ships separately.

## Run it (60 seconds)

```bash
# Go 1.27.4 + Node 22+ required
make setup-workspace && make build LOCAL=1   # binary at tmp/bifrost-http
BIFROST_SETUP_TOKEN=choose-a-token ./tmp/bifrost-http -host 0.0.0.0 -port 8080 -app-dir /tmp/bifrost-data
# dashboard: http://localhost:8080 — create the admin with the setup token
```

Full guide, including Postgres mode, Docker, tests, and six gotchas we hit:
**[docs/vespra/00-run-it.md](docs/vespra/00-run-it.md)**

## The map

| File | Contents |
|------|----------|
| [docs/vespra/00-run-it.md](docs/vespra/00-run-it.md) | Build/run/test from a clean machine; Docker; gotchas |
| [docs/vespra/01-inventory.md](docs/vespra/01-inventory.md) | Modules, 41 providers, 382 routes, data model, config keys, phone-home |
| [docs/vespra/schema.sql](docs/vespra/schema.sql) | Full SQLite + Postgres schema dump |
| [docs/vespra/02-architecture.md](docs/vespra/02-architecture.md) | Request lifecycle, plugins, concurrency, secrets, multi-tenancy |
| [docs/vespra/flows/](docs/vespra/flows/) | 10 traced flows, each run live and cited `path:line` |
| [docs/vespra/04-enterprise-gap.md](docs/vespra/04-enterprise-gap.md) | What enterprise adds, what OSS already has, build order (clean-room) |
| [docs/vespra/enterprise-features-not-in-oss.md](docs/vespra/enterprise-features-not-in-oss.md) | Standalone list: the 22 enterprise features not in OSS, with sizes |
| [docs/vespra/05-seams.md](docs/vespra/05-seams.md) | UI↔API split, DB choices, swapping parts, upstream sync strategy |
| [docs/vespra/06-change-guide.md](docs/vespra/06-change-guide.md) | Worked examples: provider, plugin, governance rule, endpoint+screen, rebrand, kill phone-home |
| [docs/vespra/07-security.md](docs/vespra/07-security.md) | Key storage, auth defaults, prompt logging, SSRF, tenant isolation |
| [docs/vespra/GLOSSARY.md](docs/vespra/GLOSSARY.md) | Every term in one line |

## Top 10 files to read first

1. `core/bifrost.go` — the engine: struct, queues, provider lifecycle.
2. `core/inference.go` — routing, fallbacks, streaming dispatch.
3. `core/schemas/provider.go` — the 30+ method provider contract.
4. `core/schemas/bifrost.go` — shared enums, context keys.
5. `framework/grant/access.go` + `permit.go` — how a request is allowed.
6. `plugins/governance/resolver.go` — where governance decides.
7. `transports/bifrost-http/server/server.go` — route + middleware wiring.
8. `transports/bifrost-http/handlers/governance.go` — VK/team/customer API.
9. `framework/livestore/` — the in-memory data rules everything follows.
10. `AGENTS.md` — the repo's own engineering contract; long, but it is the
    rulebook every change is reviewed against.

## Verdict: **FORK** — with eyes open

**For:**

- The code runs as advertised: built, booted, and every flow we traced
  (fallbacks, budgets, semantic cache, MCP tools, plugins) behaved exactly as
  the architecture says.
- The engineering discipline is real and machine-enforced: live-store rules,
  handler/manager split, constructor contracts, and repo-wide guard tests
  (`tests/rawmaps`, `tests/managersplit`, …) catch sloppy changes
  automatically. A fork inherits that safety net.
- The seams are genuine: external `.so` plugins, a documented provider
  checklist, a pure-REST management UI, and reserved overlay hooks mean most
  Vespra work can stay additive with a small upstream diff.
- The enterprise gap is buildable incrementally (see the build order in
  `04-enterprise-gap.md`); the OSS base already has VKs, budgets, teams,
  routing, and audit-record hooks.

**Against / risks:**

- Default security posture needs immediate work (plain-text key storage
  without `encryption_key`, full prompt logging by default) — see
  `07-security.md`.
- The repo's contribution rulebook is heavy (harness cases, benchmarks,
  per-layer contracts). Great for quality, but every change costs more; a
  small team should decide which rules to keep internally.
- Upstream moves fast; hot files (`core/schemas/`, `config.schema.json`,
  OpenAI provider) will be recurring merge work — layering strategy in
  `05-seams.md`.
- Enterprise features we'd want (users/RBAC, SSO, clustering) are closed;
  rebuilding them is real work (estimates in `04-enterprise-gap.md`).

## For agents working in this repo

Read `AGENTS.md` first (it is the rulebook), then this file's map. The
pointer files `.cursor/rules/vespra-fork.mdc` and `CLAUDE.md` say the same.
