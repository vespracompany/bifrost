# Flow 03 — Anthropic-style and Vertex-style providers

No Anthropic/Vertex/GCP keys on this machine, so this flow is a **code trace with live mock where possible**; anything that needs the real APIs is marked `UNVERIFIED`.

## Two ways to reach a provider

1. **Neutral surface** — client posts OpenAI-shaped JSON to `/v1/chat/completions` with `model: "anthropic/claude-..."`; Bifrost converts to the provider's wire format.
2. **Native SDK surface** — client posts Anthropic-shaped JSON to `/anthropic/v1/messages` (drop-in SDK replacement); the integration layer converts to Bifrost types, then the provider converts back to Anthropic format.

## Anthropic (non-OpenAI-compatible converter)

- Request converter: `ToAnthropicChatRequest` (`core/providers/anthropic/chat.go:362`) — Bifrost messages/tools/params → Anthropic `AnthropicMessageRequest` (system blocks, tool_use/tool_result, cache control).
- Response converter: `ToBifrostChatResponse` (`core/providers/anthropic/chat.go:1276`) — content blocks → OpenAI-style choices, `stop_reason` mapping, usage.
- Streaming: SSE `content_block_delta` events → chat chunks (stream delta machinery in `streamdeltaframe.go`, `streamdeltausage.go`).
- SDK surface: `CreateAnthropicRouteConfigs` (`transports/bifrost-http/integrations/anthropic.go:264`) registers `/anthropic/v1/messages` (+ streaming), plus list-models (`:349`), count-tokens (`:746`), batches (`:780`).
- Extra capabilities with own files: prompt caching, files, batch, tool search (`clienttoolsearch.go`), workload identity (`workloadidentity.go`).

Live evidence on this machine: the mock served OpenAI-shaped traffic only; Anthropic wire conversion itself is covered by unit tests in `core/providers/anthropic/` and the live path is `UNVERIFIED` here.

## Vertex (Google models on GCP, with two auth modes)

- Vertex reuses the OpenAI-delegate path for OpenAI-shaped surfaces (`core/providers/vertex/openai.go`) and Gemini converters for native ones; the provider key carries `vertex_project_id`, `vertex_region`, `vertex_auth_credentials` (columns visible in `config_keys` schema).
- Auth precedence is documented in code (`core/providers/vertex/vertex.go:229-235`): `aws_workload_identity` (AWS→GCP Workload Identity Federation) first, then service-account `auth_credentials`, then GCP metadata (GCE/GKE).
- The AWS federation implementation is self-contained: `core/providers/vertex/awsfederation.go:83` builds a token source that signs an STS `GetCallerIdentity` with the workload's AWS credentials (`:220`) and exchanges it for a GCP access token — no GCP SDK dependency for that path, `vertex_aws_workload_identity_json` column holds the config.

`UNVERIFIED` live (no AWS/GCP identity on this machine); unit-tested in `core/providers/vertex/`.

## What this means for a fork

- Adding Anthropic-compatible traffic requires **no** new code — both surfaces exist.
- The conversion layer is the risky seam for forks: a change in `core/providers/anthropic/chat.go` affects both the neutral and the native route, and (per AGENTS.md) OpenAI converter changes cascade to 9+ delegate providers. The per-route test rule in AGENTS.md ("Provider-native features are tested on every route that reaches the provider") exists for exactly this.
