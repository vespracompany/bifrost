# 07 — Security notes (OSS build)

Verified against the pinned commit and the live local instance. Suspected
vulnerabilities with exploit detail go in the draft PR body, not here — this
file stays shareable.

## 1. Provider keys are stored in PLAIN TEXT by default (verified live)

- `config_keys.value` holds the API key with `encryption_status='plain_text'`
  unless `encryption_key` is configured. Live row read from `config.db`:
  `sk-dummy-vespra-...` / `plain_text`. Virtual key values
  (`governance_virtual_keys.value`) are also `plain_text`.
- Encryption at rest exists (`framework/encrypt`, AES-256-GCM, key derivation
  Argon2id/PBKDF2 per `docs/vespra/02-architecture.md`) but is **opt-in** —
  set `encryption_key` in `config.json` (or env) before first write.
- Anyone with read access to `config.db` (file backup, volume snapshot, SQL
  injection in another app sharing the Postgres) gets every provider key.
- Mitigations: always set `encryption_key`; restrict DB file permissions;
  use Postgres with its own disk encryption for multi-customer; enterprise
  offers external secret stores (`docs/enterprise/secret-management.mdx`).

## 2. Dashboard bootstrap: the setup token

- Fresh boot: all `/api/*` answers 403 until an admin is created via
  `POST /api/session/setup` authenticated with the `BIFROST_SETUP_TOKEN`
  env var (verified live). Wiring: `transports/bifrost-http/server/server.go:3862`.
- After setup, session-cookie auth gates the management API; inference requires
  a virtual key (`401 virtual_key_required`, verified live).
  `enforce_auth_on_inference` defaults ON.
- `/metrics` is auth-gated too (verified live).
- If `BIFROST_SETUP_TOKEN` is unset at first boot the behaviour should be
  confirmed before production exposure (**UNVERIFIED** — this evaluation set it
  explicitly).
- With no config store (pure config.json mode), the management API runs under
  `AuthBypassedMiddleware` (`server/server.go:3809`) — i.e. **open**. Only
  loopback or a fronting proxy should see it. Custom plugin installs are the
  one operation still refused without genuine auth
  (`transports/bifrost-http/handlers/plugins.go:460-467`).

## 3. Prompts and answers are logged in full by default (verified live)

- Every request writes a `logs` row with the full prompt (`input_history`),
  the full answer (`output_message`), plus `client_ip` and `user_agent`.
- Knobs: `client.disable_content_logging` (global), per-key
  `disable_content_logging`, `log_retention_days` (default 365).
- For EU/multi-customer use this is the biggest data-protection surface:
  decide the content-logging policy per tenant before onboarding, and treat
  `logs.db` as personal-data-bearing.

## 4. SSRF exposure

- **Admin-configured URLs are trusted by design**: provider `base_url`
  overrides, custom providers, and MCP `connection_string` can point anywhere,
  including loopback and private networks (this evaluation ran an MCP server
  on `127.0.0.1` through the gateway). They are set through the authenticated
  management API, so the management API's auth **is** the control. Anyone who
  can reach an open management API can make Bifrost dial internal services and
  read responses — treat section 2's bypassed mode as an SSRF hole.
- **User-controlled URLs are protected**: `core/network/ssrf.go` implements a
  dial policy refusing link-local, CGNAT (100.64.0.0/10), Teredo, cloud
  metadata endpoints (incl. Alibaba `100.100.100.200` and AWS IPv6
  `fd00:ec2::254`), and more. Applied to webhooks
  (`framework/webhooks/client.go`), plugin downloads
  (`framework/plugins/utils.go`), and skills serving
  (`handlers/skills_serving.go`).
- Plugin `.so` downloads are additionally allowlist-gated
  (`BIFROST_PLUGIN_URL_ALLOWLIST`, `framework/plugins/urlallowlist.go:16`).
- A custom plugin `.so` is native code `dlopen`'d into the gateway process —
  full process compromise by design. Install requires genuine admin auth
  (section 2). Note also the crash finding in
  `docs/vespra/flows/09-custom-plugin.md` (plugin install on the static
  binary kills the process — a denial-of-service vector if the management API
  is exposed).

## 5. Tenant isolation (open build)

- Isolation unit = virtual key. A VK carries provider configs, model
  allow-lists, budgets, rate limits, and MCP grants; requests without a VK are
  refused when `enforce_auth_on_inference` is on.
- There is **no user concept in OSS** — the dashboard is single-admin
  (shared session). Every admin sees every key, every log, every prompt.
  Teams/customers exist as budget/grouping entities, not as access control.
- The logging pipeline keys rows by VK, so per-tenant log views are a query
  away, but nothing stops one admin from seeing another tenant's prompts.
- Multi-customer deployments need either the enterprise identity layer or a
  Vespra-built one (see `docs/vespra/04-enterprise-gap.md`).

## 6. Misc verified facts

- Session cookies stay `Path=/` by design (AGENTS.md rule 20).
- CORS/middleware defaults were not adversarially tested — **UNVERIFIED**.
- `client_ip` on log rows is taken from caller-supplied `X-Forwarded-For` /
  `X-Real-IP` when the `record_client_ip`-style setting is enabled — spoofable
  unless a trusted proxy overwrites them (the config schema itself warns:
  `transports/config.schema.json:4597`).
- The `mocker` plugin can stand in for any provider; ensure it is never
  enabled in production configs.

## Pre-customer review list

1. Set `encryption_key`; rotate any key written before it was set.
2. Front the management API with auth (or keep it off the network); never run
   the auth-bypassed mode beyond loopback.
3. Decide per-tenant content logging; set retention deliberately.
4. Build the dynamic binary (`DYNAMIC=1`) if custom plugins are planned —
   and gate who can install them.
5. Pin and review plugin download allowlists; prefer local `.so` paths.
6. Put Bifrost behind a proxy that overwrites forwarding headers.
7. Review the 382-route surface for anything you want off in production
   (`/pprof` dev endpoints exist — check they are gated; **UNVERIFIED** in
   this evaluation).
8. Run the enterprise-gap identity work (users/RBAC) before onboarding
   customers who must not see each other's data.
