# Flow 10 — UI settings change → management API → DB write

The shortest flow: how a toggle in the dashboard becomes a database row.
Run live; the example is `log_retention_days` (30 → 180).

## The UI side

- The settings screen is `ui/app/workspace/config/` (route conventions:
  `layout.tsx` + `page.tsx` + `views/`). The logging settings view is
  `views/loggingView.tsx`; it edits `log_retention_days` in local state
  (line 283) and validates `>= 1` before saving (line 95).
- On save it fires the RTK Query mutation from
  `ui/lib/store/apis/configApi.ts` (`configApi.injectEndpoints`, line 22),
  which issues `PUT /api/config` and then patches the cached
  `getCoreConfig` query so the screen updates without a refetch
  (lines 162-167).
- Auth: the session cookie (from the setup-token exchange, flow 01). No API
  keys for the dashboard in OSS.

## The wire call

The payload is **wrapped** — the UI sends `{"client_config": {...}}`, not a
flat object (a flat body is silently a no-op; gotcha G4 in `00-run-it.md`):

```bash
curl -b cookies.txt -X PUT http://localhost:8080/api/config \
  -H 'Content-Type: application/json' \
  -d '{"client_config":{"log_retention_days":180}}'
# 200
```

## The backend steps

1. `PUT /api/config` → the config handler
   (`transports/bifrost-http/handlers/config.go`). Handler does the DB work
   (handler/manager split, architecture doc).
2. Validation runs first: `log_retention_days < 1` is rejected with 400
   (observed earlier with `0`).
3. The row is written to `config_client` — the client-settings singleton row:

```
sqlite3 config.db "SELECT log_retention_days FROM config_client;"
# before: 30   after: 180   (observed)
```

4. After the commit the handler records the audit change
   (`lib.RecordAuditChange`) and calls the manager's reload
   (`ReloadClientConfigFromConfigStore`), which re-reads the row through
   `lib.RefreshLiveStore` and only then applies dependent runtime state — the
   write-then-refresh rule from `AGENTS.md` (rule 2 for creates/updates). A
   failed re-read answers `saved_not_applied` and keeps the row.
5. Read-back is memory-served and returns the new value immediately
   (observed: `GET /api/config` → `log_retention_days: 180`).

## DB rows written

| Table | Change |
|-------|--------|
| `config_client` | one column update on the single client-settings row |
| (enterprise only) audit trail | OSS records the change in memory via `RecordAuditChange`; no audit table in the OSS schema |

## Why this flow matters for Vespra

Every settings screen follows this exact shape — RTK Query mutation →
wrapped `PUT /api/<resource>` → handler writes → manager refreshes the live
store → UI cache patched. A new Vespra setting is: schema key
(`transports/config.schema.json`), `ConfigData` field, boot loader, UI view +
mutation, and the contract tests named in `AGENTS.md` (worked example:
`docs/vespra/06-change-guide.md` tasks 4 and 7).
