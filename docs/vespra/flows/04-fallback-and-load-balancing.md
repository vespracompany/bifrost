# Flow 04 — Fallbacks and key load balancing

Both ran live against the local mock.

## Important architecture note (pinned commit)

**Provider configs have no `fallbacks` field at this commit.** Fallback chains are a property of **routing rules** (`routing_rules.Fallbacks`, `framework/configstore/tables/routingrules.go:26-27`) and model-router targets (`framework/configstore/tables/modelroutertarget.go:42-43`). Sending `fallbacks` inside a provider PUT is silently ignored (verified live — no fallback column exists on `config_providers`, schema dump in `docs/vespra/schema.sql`). Older Bifrost docs that show provider-level fallbacks describe older versions.

## Run A — fallback to a healthy provider

Setup: custom provider `brokenbox` (openai-shaped, `base_url` pointing at a dead port) plus a routing rule:

```bash
curl -X POST /api/routing/rules -d '{
  "name":"fallback-demo","enabled":true,
  "targets":[{"provider":"brokenbox","model":"gpt-4o-mini","weight":1}],
  "fallbacks":[{"provider":"openai","model":"gpt-4o-mini"}]}'
curl -X POST /v1/chat/completions -H "x-bf-vk: $VK" -d '{"model":"brokenbox/gpt-4o-mini", ...}'
```

Result (live): **200 from the fallback**. `extra_fields.routing_info`:

```json
{"provider":"openai","model":"gpt-4o-mini","key":"test-key-1",
 "is_fallback":true,"primary_provider":"brokenbox","requested_provider":"brokenbox"}
```

The error shape without a matching rule is a plain 502 `provider_connection_failed` (also verified).

## Run B — weighted key load balancing

Two keys on `openai`: `test-key-1` weight 1, `test-key-2-heavy` weight 9. Ten identical requests, key chosen per request (from `routing_info.key`):

```
8  test-key-2-heavy
2  test-key-1
```

Matches the 9:1 weights (weighted random selection).

## Trace (code)

- Routing rule shape and validation: `transports/bifrost-http/handlers/routing.go:174-190` (`CreateRoutingRuleRequest`), targets `:165-172` (weights must sum to 1), fallback struct `framework/configstore/tables/routingrules.go:100-110` (provider/model/key_id, optional key pin by name).
- Fallback execution in core: the full plugin pipeline re-runs per attempt (`core/schemas/plugin.go:287-292`); fallback bookkeeping in `core/bifrost.go` (`BifrostContextKeyFallbackIndex` reserved key, `core/schemas/bifrost.go`).
- Key selection: `selectKeyForProviderRequestType` (`core/bifrost.go:5347`), default strategy `keyselectors.WeightedRandom` (`core/bifrost.go:358`), rotating pool with per-cycle exclusion of failed keys (`core/bifrost.go:7181-7242`, `:8634`).
- Custom providers: `custom_provider_config.base_provider_type` clones a base provider's converters (`transports/config.schema.json` `custom_provider_config`), so `brokenbox` speaks OpenAI wire format.

## DB rows written

| Table | Rows |
|---|---|
| `config_providers` | `brokenbox` row |
| `config_keys` | `dead-key`, `test-key-2-heavy` |
| `routing_rules` + `routing_targets` | `fallback-demo` rule, 1 target; fallback chain stored as JSON on the rule |
| `governance_virtual_key_provider_configs` | second row granting `brokenbox` to the VK |
| `logs` | one row per request; fallback rows carry `fallback_index` and the attempt trail (`attempt_trail` column) |

## What is logged

Every attempt is a log row: the refused 502 (status `error`, `provider_connection_failed`) and the successful fallback (status `success`). `routing_info` in the response is the client-visible part; the fuller trail lives in the log row's `attempt_trail` / `routing_engine_logs` columns.
