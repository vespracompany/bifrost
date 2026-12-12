# Flow 02 — Chat completion (unary + streaming)

Ran live against a local mock OpenAI server (`/tmp/mock-openai.py`, port 9999) as the provider `base_url`, with virtual key `vespra-test-vk`. No real provider key involved.

## Steps (run)

```bash
# unary
curl -X POST http://localhost:8080/v1/chat/completions \
  -H "x-bf-vk: $VK" -H 'Content-Type: application/json' \
  -d '{"model":"openai/gpt-4o-mini","messages":[{"role":"user","content":"Hello, Bifrost!"}]}'
# -> 200, mock answer, plus extra_fields.routing_info {provider, model, key_id}

# streaming (SSE)
curl -N -X POST http://localhost:8080/v1/chat/completions -H "x-bf-vk: $VK" \
  -H 'Content-Type: application/json' \
  -d '{"model":"openai/gpt-4o-mini","stream":true,"messages":[...]}'
# -> data: {"id":..., "choices":[...delta...], "chunk_index":N} per chunk, ends with usage chunk
```

Also verified the guard rails on the same route: no `x-bf-vk` → 401 `virtual_key_required`; VK without the model granted → 403 `model_blocked`; model with no key supporting it → 400 `no_key_supports_model`.

## Trace (code)

```mermaid
sequenceDiagram
    participant C as Client
    participant H as inference.go handler
    participant B as core.Bifrost
    participant G as governance plugin
    participant Q as ProviderQueue
    participant W as worker
    participant P as openai provider
    participant A as stream accumulator

    C->>H: POST /v1/chat/completions
    Note over H: chatCompletion (handlers/inference.go:1222)<br/>prepareChatCompletionRequest (:1185)
    H->>B: ChatCompletionRequest (core/bifrost.go:1084)
    B->>G: PreLLMHook (plugins/governance/main.go:990)
    Note over G: resolve x-bf-vk, check grants,<br/>budget + rate limit
    G-->>B: allow / short-circuit refusal
    B->>Q: send ChannelMessage (pooled, core/bifrost.go:209)
    Q->>W: requestWorker (core/bifrost.go:8403)
    W->>W: selectKeyForProviderRequestType (core/bifrost.go:5347)<br/>weighted random (keyselectors.WeightedRandom, :358)
    W->>P: ChatCompletion(ctx, key, req)
    Note over P: ToOpenAIChatRequest -> fasthttp -> mock<br/>ToBifrostChatResponse
    P-->>B: BifrostChatResponse
    B->>G: PostLLMHook (reverse order)
    Note over G: usage recorded against budget
    B-->>H: response
    H-->>C: 200 JSON
```

Streaming variant: handler branches to `handleStreamingChatCompletion` (`handlers/inference.go:2297`); provider returns a chunk channel fed from the SSE stream; each chunk goes to the client **and** to the accumulator (`framework/streaming/accumulator.go:460`) so post-hooks/logging still see a full response.

## DB rows written

| Table | Rows | What |
|---|---|---|
| `logs` (logs.db) | 1 per request | full prompt in `input_history`, answer in `output_message`, `virtual_key_id/name`, `selected_key_id`, `latency`, `upstream_latency`, `overhead_latency`, `token_usage`, `status`, `stream` flag, `client_ip`, `user_agent` |
| `governance_budgets` / `governance_rate_limits` | updated in place | live usage counters (in-memory governance store, persisted) |

Live evidence: two `success` rows (one `chat_completion`, one `chat_completion_stream`) plus the earlier guard-rail failures as `error` rows with the refusal text in `error_details` and `content_summary`.

## What is logged (privacy-relevant)

Everything. With default settings the log row carries the complete prompt and completion, client IP and user agent. `content_hidden` and per-key `disable_content_logging` columns exist (`config_keys` schema), and `raw_request`/`raw_response` hold the exact wire bodies. Details and knobs in `../07-security.md`.
