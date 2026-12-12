# 02 — Architecture: how Bifrost works

Citations are `path:line` at `f636ae65c0c5de345b874adbdd8cafe73c4ab816`.

## 1. The moving parts

```mermaid
flowchart LR
    Client -->|HTTP /v1/* or SDK routes| T["transports/bifrost-http<br/>(fasthttp router, middlewares, handlers)"]
    T -->|Bifrost* request| C["core (library)<br/>Bifrost struct"]
    C -->|PreLLMHook chain| P["plugins<br/>governance, cache, logging, ..."]
    P --> C
    C -->|per-provider queue| Q["ProviderQueue<br/>chan *ChannelMessage"]
    Q --> W["worker pool<br/>(concurrency workers/provider)"]
    W -->|key selection| K["weighted key picker"]
    K --> PR["provider impl<br/>(fasthttp client)"]
    PR -->|LLM API| Ext((provider))
    PR -->|response / SSE chunks| C
    C -->|PostLLMHook chain (reverse)| P
    C --> T --> Client
```

- **transports/bifrost-http** is the only shipping transport: a fasthttp server that adapts HTTP (and OpenAI/Anthropic/Bedrock/GenAI SDK shapes) into core `schemas.Bifrost*Request` types. Registration per handler, e.g. `handlers/inference.go:878`.
- **core** is the engine and is a pure Go library — the same code path serves the HTTP gateway and an embedded Go SDK. Entry point for chat: `core/bifrost.go:1084` (`ChatCompletionRequest`).
- **plugins** are Go modules implementing the hook interfaces (`core/schemas/plugin.go`), compiled into the binary (static, no `.so` loading on this path — `framework/plugins/soloader.go` exists for dynamic loading but the gateway wires plugins in-process).
- **framework** provides storage (config store, log store, vector store), the streaming accumulator, model catalog, encryption.

## 2. Life of one request (chat completion, unary)

1. **HTTP ingress**: `CompletionHandler.chatCompletion` (`transports/bifrost-http/handlers/inference.go:1222`) parses the body via `prepareChatCompletionRequest` (`handlers/inference.go:1185`). Middleware chain already ran (CORS, auth/setup lock, per-route extras) — `lib.ChainMiddlewares` (`lib/middleware.go:11`).
2. **Context**: a `schemas.BifrostContext` (custom mutable context, `core/schemas/context.go`) carries request ID, virtual key header (`x-bf-vk`), and small handles only.
3. **Core dispatch**: `Bifrost.ChatCompletionRequest` (`core/bifrost.go:1084`) builds the plugin pipeline and routes to the provider named in the model string (`provider/model`) or resolved by the routing layer.
4. **PreLLMHook chain**: each registered `LLMPlugin.PreLLMHook` runs **in registration order** (`core/schemas/plugin.go:276-302` documents the semantics). Governance's hook (`plugins/governance/main.go:990`) resolves the virtual key, checks model/provider grants, budgets and rate limits, and can short-circuit with a refusal. Semantic cache's hook can short-circuit with a cached response. A short-circuit skips the provider call; post-hooks of the plugins that ran still execute (pipeline symmetry).
5. **Queue handoff**: the request is wrapped in a pooled `ChannelMessage` and sent to the provider's `ProviderQueue` (`core/bifrost.go:209-215`). Queues are per-provider: one provider stalling never blocks another.
6. **Worker**: `requestWorker` (`core/bifrost.go:8403`) receives from the queue (worker count = provider `concurrency`, default 1000; queue buffer default 5000; stream buffer 256 — `core/schemas/provider.go:20-22`).
7. **Key selection**: `selectKeyForProviderRequestType` (`core/bifrost.go:5347`) picks an API key. Default strategy is weighted random (`core/bifrost.go:358` sets `keyselectors.WeightedRandom`); rotating-pool logic with per-cycle exclusion of failed keys is at `core/bifrost.go:7181-7242` and `:8634`. A custom `KeySelector` can replace it (`core/bifrost.go` struct field `keySelector`).
8. **Provider call**: the provider implementation converts `BifrostChatRequest` → provider wire format (pure converter functions, e.g. `ToAnthropicChatRequest`), sends it with its pooled fasthttp client, converts the response back (`ToBifrostChatResponse`).
9. **PostLLMHook chain**: runs in **reverse** registration order with both response and error (either may be nil). Logging plugin writes the log row here; plugins can recover an error into a response or vice versa.
10. **HTTP egress**: the handler serializes the response (sonic JSON) and returns.

Fallbacks: if the provider call fails and fallbacks are configured (and the error doesn't forbid them), the whole pipeline — pre-hooks included — re-runs against the next fallback provider. Documented at `core/schemas/plugin.go:287-292` ("ONCE PER ATTEMPT").

## 3. Streaming

- SSE chunks flow through channels of channels (`chan chan *schemas.BifrostStreamChunk`); the handler streams them straight to the socket (`handlers/inference.go:2297` `handleStreamingChatCompletion`).
- In parallel, the **streaming accumulator** (`framework/streaming/accumulator.go:23`, per-request entries in a `sync.Map` keyed by request ID, `:26`) folds chunks into a complete response so post-hooks and logging see a full message, not fragments (`ProcessStreamingResponse` at `:460`).
- Every provider carries **two HTTP clients**: unary (30 s whole-response timeout) and streaming (no read timeout; per-chunk idle enforced by an idle-timeout reader). Pattern documented in AGENTS.md and visible in every provider constructor.

## 4. Concurrency model

| Mechanism | Where | What it gives |
|---|---|---|
| Per-provider `ProviderQueue` | `core/bifrost.go:209` | isolation; `done` channel + atomic `closing` flag instead of closing the work channel (the comment at `core/bifrost.go:180-207` explains why closing would be a TOCTOU panic) |
| Worker pool per provider | `core/bifrost.go:8403` | `concurrency` workers drain the queue |
| `sync.Pool` object pools | `core/bifrost.go:151-156` (channel messages, response/error/stream channels, pipelines, requests) + `core/pool/` generic wrapper | near-zero allocation on hot path; a `-tags pooldebug` build adds double-release/leak detection (`core/pool/pool_debug.go`) |
| `atomic.Pointer` for hot config | `core/bifrost.go:141-145` | plugin/provider lists swapped atomically on reload; readers never lock |
| Back-pressure knob | `dropExcessRequests` (`core/bifrost.go:176`) | full queue → drop instead of block |

The ~11 µs overhead claim is the sum of these choices; measured benchmarks live in `core/*_test.go` and `framework/streaming/*_test.go`.

## 5. Plugin system (4 interfaces)

| Interface | Hooks | Runs | Defined |
|---|---|---|---|
| `LLMPlugin` | `PreLLMHook`, `PostLLMHook` | every LLM request, once per attempt | `core/schemas/plugin.go:435` |
| `MCPPlugin` | `PreMCPHook`, `PostMCPHook` | every MCP tool execution | `core/schemas/plugin.go:458` |
| `HTTPTransportPlugin` | transport pre/post hooks, per-chunk stream hook | HTTP gateway only | `core/schemas/plugin.go:322` |
| `ObservabilityPlugin` | `Inject(ctx, trace)` | async, after response written | `core/schemas/plugin.go:601` |

Also present in the struct: `A2APlugin` and `RelayPlugin` lists (`core/bifrost.go:143-144`) for the agent gateway and relays.

Ordering semantics (pre = registration order, post = reverse) and short-circuit behavior are documented in the long comment at `core/schemas/plugin.go:270-310` — that comment is the contract.

Default plugin order at boot (observed): compat → model-catalog-resolver → telemetry → prompts → logging → governance → routing. Registration order is behavior: governance runs late in pre-hooks (after cache could short-circuit) and early in post-hooks.

## 6. Keys and secrets

- **At rest**: provider keys and other secrets in the config store are encrypted with **AES-256-GCM** (`framework/encrypt/encrypt.go:1,12`). The master key comes from `encryption_key` in config.json / env.
- **Passwords**: Argon2id by default (`argon2.IDKey`, `framework/encrypt/encrypt.go:92`); a FIPS mode switches to PBKDF2-HMAC-SHA-256 with 600k iterations (`pbkdf2HashPrefix`, `:45-58`).
- **In transit to providers**: keys are selected per request and injected as auth headers by the provider implementation; redacted forms (`configstore.RedactedKey`) are what the management API ever returns (observed live: key values never come back).
- **Virtual keys**: hashed in DB (lookup by hash), value shown once at creation (observed live).

## 7. Multi-tenancy in the open build

Hierarchy: **customer → team → virtual key** (FK constraints, see `01-inventory.md` §4). A virtual key carries provider configs (which providers/keys/models it may use), budgets and rate limits (own rows, usage counters on the row), MCP/agent/relay grants. Enforcement point is the governance plugin's `PreLLMHook` on every request attempt. Everything tenant-facing is OSS here — the enterprise build adds RBAC/SSO/audit on *who can manage* these objects (see `04-enterprise-gap.md`).

## 8. Logging and observability

- The logging plugin writes one row per request to the logs store (`logs.db` SQLite by default; Postgres or ClickHouse optional — `transports/config.schema.json` `logs_store`). The `logs` table has 100+ columns including full `input_history`, `output_message`, `raw_request`, `raw_response`, `client_ip`, `user_agent`, cost and token counts (schema dump in `docs/vespra/schema.sql`). **Prompts and answers are stored in full by default** — see `07-security.md`.
- Telemetry plugin exposes Prometheus on `/metrics` (local only).
- OTel plugin (`plugins/otel`) and tracing interfaces (`core/schemas/trace.go`) exist for distributed traces.

## 9. The UI

React 19 + Vite 8 + TanStack Router + Tailwind 4 (`ui/package.json:52,69,103,105`), RTK Query for API state, i18next for translations. The UI is a pure client of the management API — every screen maps to `/api/*` routes above. At build time the UI is embedded into the Go binary (`//go:embed all:ui`, `transports/bifrost-http/main.go:74`), so the single binary serves UI + API + inference on one port. Enterprise screens resolve through a runtime registry with OSS fallbacks (`ui/app/_fallbacks/enterprise/`) — that's the seam the enterprise build plugs into.

## 10. MCP gateway

`core/mcp/` implements the MCP client manager (lifecycle, health), tool manager (4-level filtering: global → client → tool → per-request header), an agent loop (multi-turn tool calling) and a Starlark sandbox for code mode. The HTTP side adds an MCP server (Bifrost itself can be an MCP server with OAuth2, `handlers/mcpoauth2*.go`) and `/mcp` endpoints. Details in `flows/08-mcp-gateway.md`.
