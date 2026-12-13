# 00 — Run it: build and start Bifrost from source on a clean machine

Every command below was run on a fresh Linux x86-64 VM (Ubuntu, 16 GB RAM) against the pinned commit
`f636ae65c0c5de345b874adbdd8cafe73c4ab816`. Times are from that machine and are indicative only.

## 1. Toolchain

| Tool | Version required | Why | Citation |
|---|---|---|---|
| Go | **1.27.4 exactly** | `go 1.27.4` directive; older Go refuses the workspace | `go.work:1`, `core/go.mod:3` |
| Node.js | **26** | pinned in `.nvmrc` (content: `26`) | `.nvmrc:1` |
| npm | 10+ (bundled with Node 26) | `npm ci` for `ui/package-lock.json` | `ui/package.json:2` |
| Docker | any recent (used docker.io 28.x + compose v2) | image build, backing services for tests | `tests/docker-compose.yml` |

Notes from this machine:

- The system Go was 1.22 — too old. Installed the official Go 1.27.4 tarball to a local dir and put it on `PATH`.
- There is no `nvm` on the machine; Node 26 was installed from the official tarball. `Makefile` targets that say `USE_NODE` fall back to whatever `node` is on `PATH` if nvm/fnm are absent.
- `gotestsum` (test reporter) is auto-installed by the test targets (`Makefile:136`); no manual step needed.

## 2. Build from source (the path that works)

```bash
git checkout f636ae65c0c5de345b874adbdd8cafe73c4ab816
make setup-workspace        # creates go.work with all local modules (Makefile:1932)
export NODE_OPTIONS=--max-old-space-size=8192   # see gotcha G1
make build LOCAL=1          # builds UI, then the Go binary (Makefile:361)
```

Result: `tmp/bifrost-http`, a ~186 MB **statically linked** ELF (`file` reports "statically linked", `ldd` reports "not a dynamic executable"). It embeds the whole UI via `//go:embed all:ui` in `transports/bifrost-http/main.go:74`.

Why `LOCAL=1` matters: without it the build sets `GOWORK=off` (`Makefile:399/407/417`) and compiles `transports/` against the **published** modules pinned in `transports/go.mod` (`github.com/maximhq/bifrost/framework v1.17.0`, `core v1.20.0`). At this commit the in-repo code is ahead of those published releases, so the non-local build fails (see §5).

Time on this machine: UI install+build ~3–4 min, Go build ~1–2 min.

## 3. Run

```bash
./tmp/bifrost-http -host 0.0.0.0 -port 8080 -app-dir /tmp/bifrost-data -log-style pretty
```

- Flags: `-app-dir` is the data directory ("contains config.json and logs", `transports/bifrost-http/main.go:110`); `-port`/`-host` in the same file.
- Boot to healthy: **~9 s** with zero config. `GET /health` → `{"components":{"db_pings":"ok"},"status":"ok"}`.
- The binary creates two SQLite databases in `-app-dir`: `config.db` (configuration store) and `logs.db` (request logs), both WAL mode.
- On boot it phones home (defaults, all live-observed): syncs the MCP library from `https://getbifrost.ai/mcp-library` (135 entries), pricing/model parameters from `getbifrost.ai/datasheet*` (17,012 model-parameter records). See `01-inventory.md` §phone-home for the full table and kill switches.

### First-boot security posture (verified live)

Fresh install answers `GET /api/session/is-auth-enabled` with:

```json
{"auth_type":"none","setup_required":true,"inference_auth_enforced":true,"is_auth_enabled":false,"setup_token_configured":false}
```

and refuses management calls (`GET /api/providers` → 403) until the one-time setup is done:

```bash
# set BIFROST_SETUP_TOKEN env on the server, then once:
curl -X POST http://localhost:8080/api/session/setup \
  -H 'X-Bifrost-Setup-Token: <token>' -H 'Content-Type: application/json' -d '{}'
# -> sets an HttpOnly session cookie (24 h); pass it with -b cookies.txt afterwards
```

Inference is auth-enforced by default: `POST /v1/chat/completions` without a virtual-key header → 401 `virtual_key_required`. The dashboard is **not** open by default in the sense of "usable without setup": the UI shell serves, but every `/api` route is locked until setup.

## 4. File-config vs database-config mode

Two mutually exclusive configuration modes, both observed:

| Mode | How enabled | Where state lives | Citation |
|---|---|---|---|
| Database config (default when `-app-dir` has no `config.json`) | nothing to do | SQLite `config.db` in app-dir; Postgres when `config_store` is set | `transports/config.schema.json` (`config_store`) |
| File config | put a `config.json` in `-app-dir` (schema: `transports/config.schema.json`) | the file + `logs.db` | `transports/bifrost-http/main.go:87` |

In database mode the management API (`/api/providers`, `/api/governance/...`) is read/write; in file mode config comes from the file and is reloaded from disk.

## 5. Docker

### Stock Dockerfile: **fails at this commit** (verified)

```bash
sudo docker build -f transports/Dockerfile -t bifrost:local .
```

Progresses through UI build, then fails at the Go build stage (`transports/Dockerfile:43-48`):

```
bifrost-http/handlers/agentgateway.go:22:2: no required module provides package
github.com/maximhq/bifrost/framework/livestore/registry
```

Cause: the Dockerfile copies only `transports/`, sets `GOWORK=off` (`transports/Dockerfile:41`), and therefore compiles against the **published** `framework v1.17.0` module (`transports/go.mod`). The package `framework/livestore/registry` exists in this repo but is not in that published release — in-repo code is ahead of the published pins. `make build LOCAL=1` works because `go.work` replaces the pins with the local modules. A release pipeline presumably publishes modules before tagging images; from this commit alone, the stock image build is broken. Fix options for a fork: build with the workspace in the image (copy `go.work` + all modules, drop `GOWORK=off`), or publish/pin matching module versions.

### Working alternative: image from the locally built binary (verified)

The `LOCAL=1` binary is fully static, so a 4-line Dockerfile works:

```dockerfile
FROM alpine:3.23
RUN apk add --no-cache ca-certificates && adduser -D appuser
COPY bifrost-http /app/main
USER appuser
ENTRYPOINT ["/app/main"]
```

```bash
docker build -t bifrost:vespra-local .          # ~10 s
docker run -d -p 18080:8080 bifrost:vespra-local -host 0.0.0.0 -port 8080 -app-dir /tmp/bf-data
curl http://localhost:18080/health              # {"status":"ok"} after ~10 s
```

UI is served from the container as well (it is embedded in the binary, `main.go:74`).

## 6. Ports and data

| Thing | Port / path | Notes |
|---|---|---|
| Gateway (UI + API + inference) | 8080 | `-port` flag |
| Config DB | `<app-dir>/config.db` | SQLite; ~70 tables (see `docs/vespra/schema.sql`) |
| Logs DB | `<app-dir>/logs.db` | SQLite; `logs` table stores full prompts/answers by default |
| Framework-test backing services | 9000 (Weaviate), 5432 (Postgres), 6379/6380/7000/7100 (Redis variants), 6334 (Qdrant), 5081 (Pinecone local), ClickHouse | `tests/docker-compose.yml` — **not** `framework/docker-compose.yml` (TLS redis + Weaviate advertise-addr differences are load-bearing; `AGENTS.md` gotcha 19) |

## 7. Test baseline (this machine, pinned commit)

Commands per `Makefile`; backing services via `sudo docker compose -f tests/docker-compose.yml up -d` first.

| Suite | Command | Result | Notes |
|---|---|---|---|
| MCP/agent (mock-based) | `make test-mcp` | **PASS** — 770 tests, 29 skipped | no live APIs needed (`Makefile:1181`); 21 failures under parallel load all passed when rerun on a quiet machine (resource-contention flakes, not code) |
| Framework | `make test-framework` | **1 pre-existing failure** — 1615 tests, 3 skipped | needs the compose stack (`Makefile:896`); `TestRecordsHoldOnlyWhatTheirLoaderFills` fails twice at the pinned commit ("MCP client config: no record fills Description", `framework/livestore/registry/recordfields_test.go:246`); everything else passes |
| Plugins | `make test-plugins` | **18 pre-existing failures** — 3715 tests, all in `plugins/semanticcache` | `Makefile:843`; reproduced in isolation and with freshly reset Weaviate/Redis ("Expected cache hit but response was not cached", `plugins/semanticcache/test_utils.go:658`); not caused by this docs-only change — UNVERIFIED whether CI is green |
| Transports | `make test` | **PASS** | `GOWORK=off` against local go.mod set (`Makefile:581`) |
| Core, one provider | `make test-core PROVIDER=openai` | **SKIPPED** (no `OPENAI_API_KEY`) — 0/1 passed, 1 skipped | live-API suite; recorded as skipped, not passed |
| UI | `cd ui && npx vitest run` | **2 pre-existing failures** — 2646 tests, 178 files passed | no `npm test` script in `ui/package.json`; call vitest directly; failures are locale-sensitive (`pricingFields.test.ts` "resolves a unit for every catalogued pricing field", `numbers.test.ts` "currency follows the active language…below one cent") |

## 8. Reset to a clean slate

```bash
pkill -f bifrost-http          # or stop your tmux/systemd unit
rm -rf /tmp/bifrost-data       # deletes config.db + logs.db -> back to first-boot state
```

No other state is written outside `-app-dir` (verified: fresh boot recreates only the two DB files).

## 9. Undocumented gotchas found while running it

- **G1 — UI type-check OOM**: `tsc --noEmit` inside `npm run build` (and `build-enterprise`) dies at Node's default ~2 GB heap with no clear error ("Killed"). Fix: `export NODE_OPTIONS=--max-old-space-size=8192`. Not mentioned in README/Makefile.
- **G2 — provider keys don't persist via `POST /api/providers` body**: create the provider, then add keys with `POST /api/providers/{provider}/keys`. Keys are redacted in all API responses.
- **G3 — provider `base_url` must not include `/v1`** for OpenAI-style providers: the provider appends `/v1/...` itself (`core/providers/openai/openai.go` builds the URL from base URL). Pointing it at a local mock on `http://localhost:9999` works; `http://localhost:9999/v1` produces `/v1/v1/models`.
- **G4 — virtual-key update uses `key_ids`, not `allow_all_keys`**: `PUT /api/governance/virtual-keys/{id}` ignores an `allow_all_keys` field; sending `key_ids:["*"]` is what enables all keys (`transports/bifrost-http/handlers/governance.go:3150-3172`). Also in v2 semantics, empty `allowed_models`/`keys` mean *deny all*, not *allow all* (403 `model_blocked` observed until models were granted).
- **G5 — partial provider PUT fails**: `PUT /api/providers/{provider}` requires the full body including `network_config` and `concurrency_and_buffer_size` ("Concurrency must be greater than 0" otherwise).
- **G6 — Node version**: nothing checks Node major on `npm ci`; building the UI with Node 22 mostly works but `.nvmrc` pins 26 and the Dockerfile uses `node:26-alpine` (`transports/Dockerfile:2`).
- **G7 — the default static binary crashes on custom-plugin install**: `make build` produces a static binary (CGO off, `Makefile:407-412`); installing any `.so` plugin into it is a fatal `runtime: plugin has empty pluginpath` crash (denial of service — verified live). Build with `make build LOCAL=1 DYNAMIC=1` for plugin use. Full trace in `flows/09-custom-plugin.md`.
- **G8 — virtual-key PUT with `provider_configs` needs entry `id`s and per-config `key_ids`**: omitting each provider-config entry's `id` gets a 409 "name already exists"; dropping `key_ids` from a provider config silently breaks key selection at request time ("no keys found for provider"). Fix: send each entry's existing `id` plus `key_ids:["*"]` (or explicit ids) per provider config.

## Test run log

Full numbers in the table above. Raw logs on the run machine: `/tmp/tests-mcp*.log`, `/tmp/tests-framework*.log`, `/tmp/tests-plugins2.log`, `/tmp/ui-vitest2.log`. Suites not run (no live keys / no credentials): `make test-core` for all providers except the skipped openai entrypoint, ClickHouse logs-store tests, Qdrant/Redis/Pinecone vector-store integration beyond the framework suite.
