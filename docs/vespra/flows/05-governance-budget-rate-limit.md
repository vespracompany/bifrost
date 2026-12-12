# Flow 05 — Virtual key with budget and rate limit, exceeded live

## Steps (run)

Attached a \$0.0000001 budget and a 2-requests/hour rate limit to the test VK, then sent requests:

```bash
curl -X PUT /api/governance/virtual-keys/$VKID -d '{
  "budgets":[{"max_limit":0.0000001,"reset_duration":"1h"}],
  "rate_limit":{"request_max_limit":2,"request_reset_duration":"1h"}}'
```

Live results:

| Request # | Budget tiny | After budget removed, rate limit 2/h |
|---|---|---|
| 1 | 200 OK | 200 OK |
| 2 | 402-style refusal: `budget_exceeded` — "Budget exceeded: vk_model_config \* budget exceeded: 0.0000 >= 0.0000 dollars" | `request_limited` — "Rate limit exceeded: ... [request limit ...]" |
| 3+ | same refusal | same refusal |

The cost of one request is computable because pricing syncs from the datasheet (`governance_model_pricing` has gpt-4o-mini prices; tokens counted from the provider's `usage`).

## Trace (code)

- Request shapes: VK update carries `budgets` (`[]CreateBudgetRequest`, `transports/bifrost-http/handlers/governance.go:519`) and `rate_limit` (`UpdateRateLimitRequest`, `:520`, fields at `:667-676`: token and/or request ceilings with reset durations). Provider-config-scoped budgets/rate limits are the nested fields at `:506-508` (multi-budget per provider config, per-model budgets at `:508`).
- Enforcement: governance plugin `PreLLMHook` (`plugins/governance/main.go:990`) runs on **every attempt** (including fallbacks — `core/schemas/plugin.go:287`), resolves the VK from the `x-bf-vk` header, checks provider/model grants, then budget and rate limit in the governance store; a refusal is an `LLMPluginShortCircuit` (pipeline semantics `core/schemas/plugin.go:301-302`).
- Usage accounting: `PostLLMHook` adds the request's cost/tokens to the live counters; reads overlay live usage onto DB rows (`OverlayLiveUsage` per AGENTS.md limit-owner rules).
- Reset semantics: `reset_duration` windows (`30s`…`1M`/`1Q`), optional calendar alignment (`calendar_aligned` flag, `governance.go:522`).

## DB rows written

| Table | What |
|---|---|
| `governance_budgets` | one row (`max_limit`, `reset_duration`, usage columns) |
| `governance_rate_limits` | one row (request ceiling + duration) |
| `governance_virtual_keys` | updated to reference the budget/rate-limit |
| `logs` | the refusals are logged as `error` rows with the refusal type in `error_details` |

## Notes for operators

- Refusals are **not** 429s by default: the observed error types are `budget_exceeded` / `request_limited` with HTTP 4xx via the bifrost error envelope.
- Limits compose up the hierarchy: VK, its provider configs, per-model configs, team, customer — each owner can hold its own budgets/rate limits (FK evidence in `docs/vespra/01-inventory.md` §4).
- Deleting the limit (PUT with empty `budgets` / empty `rate_limit`) restores access immediately (verified).
