# Flow 01 — First start, then add a provider + API key (via UI / management API)

Ran live on the pinned commit with a fresh `-app-dir`. The UI path issues exactly these API calls (the dashboard is a pure API client), so the trace uses curl.

## Steps (run)

| # | Action | Command / evidence |
|---|---|---|
| 1 | Start with empty data dir | `./tmp/bifrost-http -port 8080 -app-dir /tmp/bifrost-data` → healthy in ~9 s; creates `config.db` + `logs.db` |
| 2 | Probe auth state | `GET /api/session/is-auth-enabled` → `{"auth_type":"none","setup_required":true,"inference_auth_enforced":true}` |
| 3 | Management API locked | `GET /api/providers` → **403** until setup |
| 4 | One-time setup | `POST /api/session/setup` with header `X-Bifrost-Setup-Token` → HttpOnly session cookie (24 h) |
| 5 | Create provider | `POST /api/providers {"provider":"openai", ...}` → 200; row appears in `config_providers` |
| 6 | Add key | `POST /api/providers/openai/keys {"name":"test-key-1","value":"sk-...","models":["gpt-4o-mini"]}` → 200; row in `config_keys` |
| 7 | Read back | `GET /api/providers` → key value is **redacted** in the response |

Gotcha hit while running (recorded in `00-run-it.md` G2): the key must be added with step 6 — keys embedded in the step-5 body do not persist.

## Trace (code)

```mermaid
sequenceDiagram
    participant U as UI / curl
    participant H as handlers/providers.go
    participant L as lib.Config (+livestore)
    participant DB as config.db (sqlite)
    participant S as server (manager)
    participant B as core.Bifrost

    U->>H: POST /api/providers
    Note over H: addProvider (providers.go:448)
    H->>DB: insert config_providers row
    H->>L: config.AddProvider (providers.go:586)
    L->>S: ReloadProvider(isNew) (server.go:1060)
    S->>B: UpdateProvider (core/bifrost.go:4288)
    Note over B: rebuild provider + workers,<br/>atomic swap of provider list
    H-->>U: 200 (provider, secrets redacted: providers.go:419)

    U->>H: POST /api/providers/{provider}/keys
    Note over H: createProviderKey (route providers.go:316)
    H->>DB: insert config_keys row
    H->>S: key-scoped reload (providers.go:899-901 notes)
    S->>B: provider key pool updated
    H-->>U: 200 (key redacted)
```

Key lines:

- Route registration: `transports/bifrost-http/handlers/providers.go:316` (keys), `:448` (addProvider), `:648` (updateProvider)
- Write then memory-follows: handler writes DB, then one manager call reloads (`server/server.go:1060` `ReloadProvider`); core rebuild: `core/bifrost.go:4288` `UpdateProvider`
- Redaction before response: `handlers/providers.go:419` (`config.Redacted()`)
- Setup lock: `handlers/middlewares.go:2503-2512` (`SetupLockMiddleware`), wired at `server/server.go:3862`

## DB rows written

| Table | Row | Notes |
|---|---|---|
| `config_providers` | 1 (`name='openai'`) | full provider config JSON |
| `config_keys` | 1 (`name='test-key-1'`) | **`value` stored in plain text, `encryption_status='plain_text'`** when no `encryption_key` is configured — verified live; see `../07-security.md` |
| `config_hashes` | 1 | config change tracking |

## What is logged

Nothing per-request yet (no inference happened). The change itself is recorded as an audit change via `lib.RecordAuditChange` (audit layer); in the OSS build there is no audit-log table consumer — that's enterprise (`04-enterprise-gap.md`).
