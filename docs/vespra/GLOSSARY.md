# Glossary — Bifrost terms in one line each

## Core

| Term | Meaning |
|------|---------|
| **Bifrost** | The AI gateway: one OpenAI-compatible API in front of 41 LLM providers, plus an MCP gateway. |
| **Provider** | An LLM API Bifrost can call (OpenAI, Anthropic, Bedrock, …); code behind the 30+ method `Provider` interface. |
| **Key** | One credential on a provider, with weight, model allow-list, and budgets; several keys per provider give load balancing and failover. |
| **Key selection** | Picking which key serves a request (~10ns weighted random, `core/bifrost.go:5347`). |
| **RequestType** | Enum for the operation kind (chat, responses, embedding, images, …) used for allow-lists and logging. |
| **BifrostContext** | Custom `context.Context` with thread-safe mutable values (`core/schemas/context.go`); reserved keys are write-blocked. |
| **Pool** | `sync.Pool` wrappers for hot-path objects (`core/pool/`); debug build adds double-release detection. |
| **ProviderQueue** | Per-provider channel + worker pool isolating providers from each other; never closed once opened. |

## Routing

| Term | Meaning |
|------|---------|
| **Routing rule** | Stored rule (target provider → ordered fallbacks, weights) that decides where a request goes; fallback chains live here, not on providers. |
| **Fallback** | The next target tried when the primary fails; the whole plugin pipeline re-runs per attempt. |
| **Model router** | Named config that maps a model alias to targets (used for model-level routing). |
| **Complexity router** | Router that picks a model from request complexity. |
| **Relay** | Stored passthrough endpoint (`/relay/{name}/{path}`) that forwards to an upstream with Bifrost auth/logging. |

## Governance

| Term | Meaning |
|------|---------|
| **Virtual key (VK)** | The gateway's own credential (`sk-bf-…`) sent as `x-bf-vk`; carries provider configs, model allow-lists, budgets, rate limits, MCP grants. |
| **Governance plugin** | The built-in plugin enforcing VK access, budgets, and rate limits pre-request. |
| **Budget** | Cost cap (`max_limit` USD) with reset duration; exceeding → `budget_exceeded`. |
| **Rate limit** | Request/token caps with windows; exceeding → `request_limited` / `token_limited`. |
| **Team / Customer** | Grouping entities that own budgets; VKs attach to them. |
| **Permit / Access** | The evaluated grant a caller has (`framework/grant`); composed from VK + team + customer levels. |
| **Decision** | The governance verdict enum (`plugins/governance/resolver.go`), e.g. `mcp_tool_blocked`. |

## Plugins

| Term | Meaning |
|------|---------|
| **LLMPlugin** | Plugin interface with `PreLLMHook` / `PostLLMHook` around every LLM call. |
| **MCPPlugin** | Interface with hooks around every MCP tool execution. |
| **HTTPTransportPlugin** | Interface with HTTP-level hooks (pre/post/per-chunk), gateway only. |
| **ObservabilityPlugin** | Interface with an async `Inject` after the response is written. |
| **Short-circuit** | A pre-hook returning `LLMPluginShortCircuit` to answer without a provider call (cache hit, rate limit). |
| **Built-in plugin** | One of the 14 in `plugins/*`, compiled into the binary, toggled via `/api/plugins`. |
| **External plugin (.so)** | Native Go plugin `dlopen`'d at runtime (`framework/plugins/soloader.go`); needs a `DYNAMIC=1` build. |
| **Placement** | Whether a plugin runs before or after built-ins (`pre_builtin` / `post_builtin`). |

## MCP

| Term | Meaning |
|------|---------|
| **MCP** | Model Context Protocol — tools/prompts/resources servers expose to models. |
| **MCP client** | Bifrost's registration for one MCP server (name, connection type, auth); tools are discovered after connect. |
| **Tool discovery** | The `tools/list` handshake result, kept as `schemas.MCPDiscovery`, not on the client row. |
| **Tool filtering** | The 4-level gate for tool calls: global → client → virtual key → per-request. |
| **Virtual MCP** | A named bundle of tools from several MCP clients exposed as one server. |
| **Code mode** | Agent mode where the model writes Starlark code that calls tools in a sandbox. |
| **Agent loop** | Multi-turn cycle in `core/mcp/agent.go`: model asks for a tool, Bifrost executes it, model continues. |

## Data

| Term | Meaning |
|------|---------|
| **Config store** | Where configuration persists: SQLite `config.db` (default) or Postgres. |
| **Logs store** | Where request logs persist: SQLite `logs.db`, Postgres, or ClickHouse. |
| **Live store** | In-memory mirror of config (`framework/livestore`); collections loaded at boot, refreshed after every write. |
| **Handler / manager split** | Rule that HTTP handlers do DB work and managers make memory follow (`server.Managers`). |
| **Semantic cache** | Plugin caching responses by prompt (direct hash or vector similarity) backed by a vector store. |
| **Vector store** | Weaviate/Qdrant/Redis/Pinecone used by the semantic cache; config.json only. |
| **Model catalog** | Downloaded registry of models + pricing; syncs from Maxim's datasheet unless interval is 0. |
| **Accumulator** | `framework/streaming` component that folds SSE chunks into one response for post-hooks and logs. |

## Ops / security

| Term | Meaning |
|------|---------|
| **Setup token** | `BIFROST_SETUP_TOKEN` env var guarding first-boot admin creation (`POST /api/session/setup`). |
| **Content logging** | Storing full prompts/answers in `logs` (default on; `disable_content_logging` per client config or key). |
| **Encryption key** | `encryption_key` config enabling AES-256-GCM at rest for stored secrets; unset ⇒ plain text. |
| **SSRF policy** | Dial rules in `core/network/ssrf.go` refusing private/metadata targets for user-controlled URLs. |
| **Phone-home** | Outbound syncs Bifrost makes on its own (model catalog, pricing, MCP library, skills); all have interval=0 kill switches. |
| **Warp** | Bifrost's natural-language logs query feature (`framework/warp`). |
| **Prompt repository** | Stored prompts with committed versions (`config_prompts`, `config_prompt_versions`). |
| **mocker plugin** | Built-in plugin returning mock responses; used for testing without provider keys. |

## Enterprise (clean-room terms)

| Term | Meaning |
|------|---------|
| **Access profile** | Enterprise: reusable budget/rate-limit/VK bundle attached to users. |
| **Business unit** | Enterprise org level between customer and team. |
| **RBAC** | Enterprise role/permission checks over ~60 named resources. |
| **Adaptive routing** | Enterprise health-based provider/key selection with incidents. |
| **Guardrails** | Enterprise content-safety scanners (regex, secrets, PII, vendor APIs). |
| **SCIM** | Enterprise inbound user provisioning protocol. |
| **View-as-user** | Enterprise read-only impersonation for support. |
