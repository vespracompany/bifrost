# Flow 08 — MCP gateway: add server, discovery, tool call, OAuth

MCP = Model Context Protocol. Bifrost is also an MCP gateway: it connects to MCP
servers ("clients" in Bifrost's naming), discovers their tools, and lets LLM
requests and direct API calls run those tools through one governed endpoint.

All steps below were run live on the local build, except the OAuth leg, which is
traced from code only (no OAuth-capable test server was run).

## Setup used

- Test MCP server: `mcpchaos`, the repo's own chaos server, built from
  `tests/cmd/mcpconsole/cmd/mcpchaos` and run on `127.0.0.1:8494`. One fleet
  server `alpha` was seeded with `echo_tool` and `add_tool` through its control
  API (`POST /control/alpha/tools/add`).
- Registration call:

```bash
curl -b cookies.txt -X POST http://localhost:8080/api/mcp/client \
  -H 'Content-Type: application/json' \
  -d '{"name":"vespra_alpha","connection_type":"http",
       "connection_string":"http://127.0.0.1:8494/s/alpha/mcp",
       "auth_type":"none"}'
# {"message":"MCP client connected successfully","status":"success"}
```

## Ordered trace

1. `POST /api/mcp/client` hits `addMCPClient` (route registered in
   `transports/bifrost-http/handlers/mcp.go:187`).
2. The handler validates the request. Client names may not contain hyphens —
   `vespra-alpha` is rejected with `Invalid client name: name cannot contain
   hyphens` (observed live), while `vespra_alpha` works. Each client also gets an
   auto `endpoint_slug` (here `vespra-alpha`).
3. The handler writes the `config_mcp_clients` row, then the MCP manager makes
   memory follow (handler/manager split, see `docs/vespra/02-architecture.md`).
   Verified row:

```
sqlite3 config.db "SELECT name, connection_type, connection_string, disabled FROM config_mcp_clients;"
# vespra_alpha|http|http://127.0.0.1:8494/s/alpha/mcp|0
```

4. Bifrost dials the server, runs the MCP `initialize` handshake, and discovers
   tools. The discovery (tools, instructions, resources, prompts) is **not**
   stored on the client row; it travels as `schemas.MCPDiscovery` and lives in
   the discovery store (repo rule in `AGENTS.md` "Discovered MCP data travels as
   schemas.MCPDiscovery"). `GET /api/mcp/clients` then shows
   `state: "healthy"` and `tools: ["add_tool","echo_tool"]` (observed live).
5. Governance gate: a direct tool call without a grant is refused. Observed:

```bash
curl -X POST http://localhost:8080/v1/mcp/tool/execute -H "x-bf-vk: $VK" \
  -d '{"id":"call_1","type":"function",
       "function":{"name":"echo_tool","arguments":"{\"text\":\"hello vespra\"}"}}'
# 403 {"type":"mcp_tool_blocked","error":{"message":"MCP tool 'echo_tool' is
#   not allowed for virtual key 'vespra-test-vk'"}}
```

6. Grant the key access: update the virtual key with
   `mcp_configs: [{"mcp_client_name":"vespra_alpha","tools_to_execute":["*"]}]`
   (`PUT /api/governance/virtual-keys/{id}`; request shape at
   `transports/bifrost-http/handlers/governance.go:511-514`). Note:
   `mcp_client_name: "*"` is rejected (`unknown mcp_client_name: *`), the grant
   names one client.
7. Tool names on the wire are `<client>-<tool>`: the permit check matches the
   pattern against the client prefix (`framework/grant/permit.go:342-370`,
   `allowsTool`). Calling `echo_tool` unprefixed stays blocked; calling
   `vespra_alpha-echo_tool` passes governance.
8. Client-level allow-list: after governance passes, the client's own
   `tools_to_execute` filter can still refuse. Observed:

```
{"error":"tool 'vespra_alpha-echo_tool' is not permitted (not in client's
 ToolsToExecute allow-list)"}
```

   Fix: `PUT /api/mcp/client/{client_id}` with `{"tools_to_execute":["*"]}`
   (route at `transports/bifrost-http/handlers/mcp.go:190`).
9. Successful execution (observed live):

```json
{"role":"tool","content":"echo_tool:{\"text\":\"hello vespra\"}","tool_call_id":"call_1"}
```

10. The request handler is `executeTool`
    (`transports/bifrost-http/handlers/mcpinference.go:40-51`), which dispatches
    on `?format=chat|responses` and unmarshals a
    `schemas.ChatAssistantMessageToolCall` — the same tool-call shape an LLM
    would return, so a client can execute what a model asked for verbatim.
11. Inside core, `mcpToolCallAllowed`
    (`plugins/governance/mcpauthorization.go:32-46`) decides in order:
    provider-injected tool (always allowed) → transport-verified approval →
    connect tool (client wildcard) → per-tool permit.

## Tool filtering is 4 levels deep

Each level must agree for a call to run (repo rule, verified at levels 2-4 live):

| # | Level | Where set | Observed refusal |
|---|-------|-----------|------------------|
| 1 | Global filter | MCP settings in client config | — |
| 2 | Client filter | `tools_to_execute` on the MCP client | "not in client's ToolsToExecute allow-list" |
| 3 | Virtual-key grant | `mcp_configs[].tools_to_execute` on the VK | 403 `mcp_tool_blocked` |
| 4 | Per-request | tool-filter request headers | — |

## MCP tools inside chat completions

When a chat request carries `tool_choice`/MCP tools, core injects discovered MCP
tools into the provider request and runs the agent loop on `tool_calls`
(`core/mcp/agent.go`). The live LLM part is **UNVERIFIED** here (no provider
keys); the mock-based suites for it are `core/internal/mcptests/agent_*_test.go`.

## OAuth upstream auth (code trace only — UNVERIFIED live)

- An MCP client's `auth_type` can be `oauth`, `per_user_oauth`, or
  `client_credentials` (`transports/config.schema.json:11285,11506`).
- `client_credentials`: Bifrost fetches one shared token from the server's
  token endpoint (discovered via RFC 8414 when `token_url` is empty).
- `oauth`: a shared admin-consented flow; the client sits in
  `pending_verification` until an admin completes the flow from the MCP UI.
  Missing URLs are discovered (RFC 8414), a missing `client_id` triggers dynamic
  client registration (RFC 7591).
- `per_user_oauth`: each dashboard user consents separately; tokens are kept per
  caller in `mcp_oauth_tokens` and `mcp_oauth_flows` tables (both exist in the
  OSS schema, see `docs/vespra/schema.sql`).
- Token errors are typed in `core/schemas/mcp.go:31-36`
  (`ErrOAuth2TokenExpired`, `ErrOAuth2RefreshFailed`, ...).

## DB rows written

| Table | What |
|-------|------|
| `config_mcp_clients` | one row per server (name, type, connection string, auth) |
| `governance_virtual_key_mcp_configs` | one row per VK↔client grant |
| `mcp_oauth_tokens` / `mcp_oauth_flows` | OAuth state, only for OAuth auth types |
| `mcp_per_user_discoveries` | per-user discovery results (per-user OAuth mode) |
| `logs` | the tool execution is logged like other requests |

## What is logged

The tool call appears in `logs` with `request_type` `chat_tool_call` (observed
in the 403/400 responses' `extra_fields`). Tool arguments and results are
content, so they follow the same content-logging rules as prompts (flow 07).
