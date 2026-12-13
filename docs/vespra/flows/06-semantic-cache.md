# Flow 06 — Semantic cache hit/miss, and the vector store used

Ran live with Weaviate (from `tests/docker-compose.yml`) and the mock provider.

## Setup notes (two real gotchas)

1. **The vector store is only built from `config.json` at boot** (`transports/bifrost-http/lib/config.go:1585-1597`: `if configData.VectorStoreConfig != nil && configData.VectorStoreConfig.Enabled` → `vectorstore.NewVectorStore`). There is no management API that creates it on a running DB-mode instance — PUT `/api/config` with a `vector_store` key is accepted but silently dropped (verified live). Add it to `config.json`, restart.
2. **`timeout` is `schemas.Duration`** — a bare integer is nanoseconds (`framework/vectorstore/weaviate.go:40-42`). `"timeout": 10` means 10 ns and boot dies with `context deadline exceeded` (verified live). Use `"30s"`.

Plugin config used:

```json
{"enabled": true, "name": "semantic_cache",
 "config": {"provider":"openai","embedding_model":"mock-embed","dimension":1,
            "ttl":300,"default_cache_key":"vespra-demo"}}
```

`dimension: 1` selects direct-only mode (`plugins/semanticcache/main.go:38` comment: "use 1 for direct-only mode") — exact-key matching, no embedding call. Semantic mode (dimension > 1) embeds the request via the configured provider/model and cosine-matches against stored vectors (`threshold`, default 0.8, `main.go:36`).

## Run

| Request | Headers | Provider called? |
|---|---|---|
| 1st `cache demo ping` | `X-Bifrost-Cache-Hit: false`, `X-Bifrost-Cache-Id: 213f4959-…` | yes (mock log shows 1 POST) |
| 2nd identical | `X-Bifrost-Cache-Hit: true`, `X-Bifrost-Cache-Hit-Type: direct`, same cache id, `X-Bifrost-Cache-Hit-Latency-Ms: 1` | **no** (mock log unchanged) |

Response body identical both times. The full cache header family (`x-bifrost-cache-*`: hit, id, hit-type, similarity, threshold, provider/model used, input tokens) is listed in the `Access-Control-Expose-Headers` of any inference response.

## Trace (code)

- Plugin construction: server wires the shared vector store in — `semanticcache.Init(ctx, cfg, logger, bifrostConfig.VectorStore)` (`transports/bifrost-http/server/plugins.go:191-196`).
- Behavior knobs (`plugins/semanticcache/main.go:29-47`): TTL (default 5 min), threshold, per-request cache key header (`x-bf-cache-key`), `cache_by_model`/`cache_by_provider` (default true), `exclude_system_prompt`, `conversation_history_threshold` (default 3), identity scoping (entries stay with the VK/user that wrote them unless `disable_identity_scoping`).
- Hook mechanics: `PreLLMHook` looks up the entry and short-circuits on a hit (`core/schemas/plugin.go:301` short-circuit semantics); on a miss the provider runs and the `PostLLMHook` stores the response (streams are stored from the accumulator's assembled response).
- Storage: Weaviate class per namespace (`DefaultVectorStoreNamespace = "BifrostSemanticCachePlugin"`, `main.go:187`); alternatives redis/qdrant/pinecone/chromem/pgvector (`transports/config.schema.json` `vector_store.type` enum). chromem is in-process (single node only); pgvector can reuse the config-store Postgres.
- Management: `DELETE /api/cache/clear/{cacheId}`, `DELETE /api/cache/clear-by-key/{cacheKey}` (`transports/bifrost-http/handlers/cache.go:45-46`).

## DB rows / state written

| Where | What |
|---|---|
| Weaviate | one object per cached response (vector + payload: response body, model, provider, identity scope, expiry) |
| `logs` | both requests logged; the hit row carries `cache_debug` JSON (hit type, id, latency) |
| `config_vector_store` | the persisted vector-store config (written at boot from config.json) |

## What is logged

Cache hits are visible in the Logs UI/API with their cache metadata — so cached responses are *still* recorded with full prompt content (privacy note in `../07-security.md`).
