# 06 — Change guide: worked examples

Each task lists every file touched and the test to add. Line numbers are at the
pinned commit `f636ae65`.

> The repo's own `AGENTS.md` demands more for real changes (provider-harness
> cases, benchmarks for request-path code, i18n checks for UI). The list below
> is the minimum; follow `AGENTS.md` for anything merged upstream-style.

## Task 1 — Add a provider

The repo has a full checklist in `AGENTS.md` ("Adding a New Provider"). The
worked minimum, assuming an OpenAI-compatible API called `acme`:

1. `core/providers/acme/acme.go` — constructor + methods delegating to
   `openai.HandleOpenAI*` (copy `core/providers/groq/groq.go`, the smallest
   delegate).
2. `core/schemas/bifrost.go` — add the `ModelProvider` constant and add it to
   `StandardProviders`.
3. `core/bifrost.go` — import + case in the provider init switch.
4. `transports/config.schema.json` — add the provider in the two places the
   other 41 appear (the schema is the source of truth).
5. UI: `ui/lib/constants/config.ts` (model placeholder + key requirement),
   `ui/lib/constants/icons.tsx` (icon), `ui/lib/constants/logs.ts` (display
   name, 2 places).
6. `docs/openapi/openapi.json`, `docs/providers/supported-providers/acme.mdx`.
7. CI: env vars in `.github/workflows/pr-tests.yml` and
   `release-pipeline.yml`.

Test: `core/providers/acme/acme_test.go` wiring into
`core/internal/llmtests` (run: `make test-core PROVIDER=acme`), plus a
provider-harness case. For a delegate, most scenarios come free via the shared
suite.

## Task 2 — Add a plugin (built-in, in-process)

Worked example: a plugin that adds a response header (the toy used live in
`docs/vespra/flows/09-custom-plugin.md` was external; built-in is the same
Go code, registered differently).

1. `plugins/vespratag/main.go` — implement the hooks you need. Interface
   choice (see `docs/vespra/02-architecture.md`): `LLMPlugin` for
   request/response logic, `HTTPTransportPlugin` for HTTP-level logic.
2. `plugins/vespratag/go.mod` — own module; add `plugins/vespratag` to
   `go.work`'s `use` list.
3. Register the name as built-in: `lib.IsBuiltinPlugin`
   (`transports/bifrost-http/lib/config.go:165`) must know it, and the plugin
   instantiation switch (same file region) must build it.
4. Enable at runtime: `POST /api/plugins {"name":"vespratag","enabled":true}`.

Test: `plugins/vespratag/main_test.go` with fake context/request, run
`make test-plugins`. If it changes wire behaviour, a provider-harness case
(AGENTS.md rule).

## Task 3 — Add a governance rule

Example: block requests whose model is on a per-key deny list (a real "deny"
complement to `allowed_models`).

1. The permit evaluation lives in `framework/grant/` (`access.go`,
   `permit.go`) — add the deny check next to `allowsTool`/`permitAllowsModel`
   (`framework/grant/permit.go:342`).
2. Storage: `governance_virtual_key_*` tables in
   `framework/configstore/tables/`; the VK update shapes are in
   `transports/bifrost-http/handlers/governance.go:435-522`.
3. Decision type: add to the `Decision` enum in
   `plugins/governance/resolver.go:29` area, mirroring `DecisionMCPToolBlocked`.
4. Enforcement point: the governance plugin's resolver
   (`plugins/governance/resolver.go`) — deny before provider dispatch.

Test: extend `plugins/governance/resolver_test.go` (red first: the deny is
ignored today), plus a live check like the budget/rate-limit demo in
`docs/vespra/flows/05-governance-budget-rate-limit.md`.

## Task 4 — Add a management API endpoint + UI screen

Example: `GET /api/fleet/summary` returning provider/key counts.

Backend:
1. New handler or extend an existing one in
   `transports/bifrost-http/handlers/`. Constructor must return
   `(handler, error)` and refuse missing deps with
   `handlers.MissingDependency` (AGENTS.md constructor rules — enforced by
   `tests/managersplit`).
2. Register the route in the handler's `RegisterRoutes` (see
   `handlers/mcp.go:184-192` for the pattern).
3. Read data from the live store, not the DB, when the data is already held
   (`config.LiveStore`).
4. If it writes: handler does the DB work, then one manager call makes memory
   follow; record `lib.RecordAuditChange` after commit.

UI:
1. `ui/app/workspace/fleet/layout.tsx` (`createFileRoute`) + `page.tsx` +
   `views/` (route conventions in AGENTS.md frontend section).
2. RTK Query endpoint in `ui/lib/store/apis/`.
3. Nav entry in the shell config; every string through i18n
   (`npm run i18n:check` must pass); `data-testid` on interactive elements.

Test: Go handler test in the handler's `_test.go`; UI vitest; E2E spec in
`tests/e2e/features/fleet/` (`make run-e2e FLOW=fleet`).

## Task 5 — Change brand / theme

The OSS UI theme is Tailwind CSS v4 tokens:

1. `ui/app/globals.css` (or the Tailwind v4 theme entry) — colour tokens.
2. Logo/wordmark assets under `ui/public` / `ui/src/assets` (check
   `ui/components/` for the sidebar header component; it renders the Bifrost
   logo).
3. Browser title/meta: `ui/index.html`.
4. Login screen: `ui/app/login/`.

No backend change. Test: `cd ui && npm run build` + visual check; E2E smoke
(`make run-e2e FLOW=login`).

Note: enterprise ships a branding feature (logo/theme via config); Vespra's
static rebrand is independent of it.

## Task 6 — Switch off all phone-home

From the phone-home inventory (`docs/vespra/01-inventory.md` § Phone-home),
set in `config.json` (or via `PUT /api/config`):

```json
{
  "framework": {
    "model_catalog_sync_interval": 0,
    "pricing_sync_interval": 0
  },
  "client": {
    "mcp_library_sync_interval": 0,
    "skills_sync_interval": 0
  }
}
```

And:

- Do **not** configure the `maxim` plugin (no Maxim key → no observability
  export).
- Do **not** configure external plugin `path` URLs (`.so` downloads).
- The RSS/blog fetch in the UI is client-side; remove the component or block
  the domain at the proxy (exact component named in `01-inventory.md`).
- Telemetry plugin (`plugins/telemetry`) is local Prometheus only — `/metrics`
  serves, it does not phone home; leave or disable per policy.

Test: after restart, `grep` the boot log for `sync` lines and confirm none
schedule; verify no outbound connections (`ss -tnp` on the process) during
idle — both done live in this evaluation; commands in `00-run-it.md`.

## Task 7 — Add a config.json section (bonus; the repo rule is strict)

`AGENTS.md` "Adding a config.json section" is a 7-step contract: schema first
(`transports/config.schema.json`), `ConfigData` field, `bootConfig` field with
loader, collection/singleton wiring, no-config-store mode records,
`TestConfigJSONContentPerMode`. Read that section before touching config; the
tests (`lib/configcontent_test.go`, `tests/rawmaps`) fail mechanically when a
step is skipped.
