# Flow 07 — Logging, tracing, and the personal data that ends up stored

## What a request writes (verified live)

One row per request in `logs.db` → `logs` (100+ columns; DDL in `docs/vespra/schema.sql`). A successful row from this machine, verbatim:

| Column | Stored value |
|---|---|
| `input_history` | `[{"role":"user","content":"cache demo ping"}]` — **the full prompt** |
| `output_message` | `{"role":"assistant","content":"Hello from the mock provider!"}` — **the full answer** |
| `client_ip`, `user_agent` | (empty here — direct curl), `curl/8.5.0` |
| `virtual_key_name`, `selected_key_name` | `vespra-test-vk`, key used |
| `token_usage` | `{"prompt_tokens":12,"completion_tokens":6,"total_tokens":18}` |
| `latency`, `upstream_latency`, `overhead_latency` | ms split (Bifrost's own overhead is a separate column) |
| `raw_request` / `raw_response` | exact wire bodies when enabled |
| `status`, `error_details` | `success` / refusal text for errors |

Additional tables capture MCP tool calls (`mcp_tool_logs`), relay calls (`relay_logs`), agent runs (`agent_logs`), async jobs, webhook deliveries.

So by default Bifrost is a **full-fidelity prompt/response store** keyed by virtual key, team, customer, user, session, client IP and user agent. That is the product (observability) — and a data-protection surface to plan for (retention, redaction, access). Knobs observed:

- `client.disable_content_logging` (client settings; column `content_hidden` marks rows) 
- per-key `disable_content_logging` column on `config_keys`
- `log_retention_days` (default 365, validated `>= 1`)
- `retain_content_in_object_storage` + `large_payload_optimization` to offload big payloads to object storage (`object_store_id` column)
- `redaction_mapping` column exists (guardrails/PII redaction hook)
- logs store can be SQLite (default), Postgres, or ClickHouse (`transports/config.schema.json` `logs_store.type`)

Query side: `handlers/logging.go` (43 routes) — list with filters, stats, histograms, export. Log access is behind the same admin session auth as the rest of `/api`.

## Tracing / metrics

- **Prometheus**: telemetry plugin serves `/metrics` (auth-gated with dashboard auth; 178 `bifrost_*` series observed: `bifrost_active_requests`, `bifrost_cache_hits_total{cache_type=...}`, `bifrost_cost_total`, `bifrost_error_requests_total`, `bifrost_input/output_tokens_total`, all labeled by provider/model/vk/team/customer/app…). Label allow-list via `prometheus_labels` client setting.
- **OTel**: `plugins/otel` ships traces to a collector when configured (not run here — no collector; `UNVERIFIED` live, code present).
- **Trace IDs**: every response exposes `x-bifrost-request-id`, `x-bifrost-trace-id` headers (seen in `Access-Control-Expose-Headers`).

## Flow summary

```mermaid
sequenceDiagram
    participant C as Client
    participant B as core pipeline
    participant L as logging plugin
    participant T as telemetry plugin
    participant DB as logs.db

    C->>B: request
    B->>T: (per-request metrics counters)
    B->>C: response/stream
    B->>L: PostLLMHook (full response incl. accumulated stream)
    L->>DB: INSERT logs row (prompt+answer+identity+timing+cost)
    Note over T: /metrics scraped by your Prometheus
```

## Operator takeaways

1. Treat `logs.db` (or its Postgres/ClickHouse equivalent) as **sensitive data at rest**: it contains every prompt and answer by default. Disk encryption, backup policy and access control should assume that.
2. Decide a retention (`log_retention_days`) and a content policy (`disable_content_logging` globally or per key) before customers arrive.
3. Cache hits log too — cached content is equally stored.
