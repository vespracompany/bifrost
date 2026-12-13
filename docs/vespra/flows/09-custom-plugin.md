# Flow 09 — Custom plugin: write, build, load, verify

How a Vespra-written plugin gets into the gateway. Every step below was run
live; two hard-won findings are at the end.

## The plugin written for this flow

A minimal external plugin exporting the two required symbols plus one HTTP
hook:

```go
package main

import "github.com/maximhq/bifrost/core/schemas"

func Init(config any) error { return nil }          // optional
func GetName() string      { return "vespra-marker" } // required
func Cleanup() error       { return nil }            // required

func HTTPTransportResponseHeadersHook(ctx *schemas.BifrostContext,
	req *schemas.HTTPRequest, resp *schemas.HTTPResponseMetadata) error {
	if resp.Headers == nil {
		resp.Headers = map[string]string{}
	}
	resp.Headers["X-Vespra-Plugin"] = "loaded"
	return nil
}
```

## Loading mechanics (code trace)

- The loader is `SharedObjectPluginLoader.LoadPlugin`
  (`framework/plugins/soloader.go:70`). It `plugin.Open`s the `.so` (line 58),
  then looks up symbols: `GetName` and `Cleanup` are **required** (errors at
  lines 95-115 name the docs URL); `Init`, `PreLLMHook`, `PostLLMHook`,
  `HTTPTransportPreAuthHook`, `HTTPTransportPreHook`,
  `HTTPTransportPostHook`, `HTTPTransportStreamChunkHook`,
  `HTTPTransportResponseHeadersHook` are optional (lines 82-145).
- A `path` starting with `http` is downloaded first
  (`framework/plugins/soloader.go:47-56`), and downloads are host-allowlisted
  via `BIFROST_PLUGIN_URL_ALLOWLIST`
  (`framework/plugins/urlallowlist.go:16,25-26`).
- Install API: `POST /api/plugins {"name","path","enabled"}`
  (route `transports/bifrost-http/handlers/plugins.go:127`). Setting a custom
  path requires **genuine admin auth** — refused when the dashboard runs in
  auth-bypassed mode (`handlers/plugins.go:460-467`).
- The plugin row persists in `config_plugins`; on boot (or on enable) the
  binary loads the `.so` from its path.

## Live run

1. Built the `.so` and installed:

```bash
curl -b cookies.txt -X POST http://localhost:8080/api/plugins \
  -d '{"name":"vespra-marker","path":"/tmp/vespra-marker-ws.so","enabled":true}'
```

2. `GET /api/plugins/vespra-marker` →

```json
{"status":{"status":"active","logs":["plugin vespra-marker reloaded successfully"],
 "types":["llm","mcp","a2a","http"]}}
```

3. Sent a chat completion; response headers carried the plugin's header
   (observed): `X-Vespra-Plugin: loaded` — on a 200 and on a 400 alike.

## Finding 1 — the static binary crashes hard on plugin install (DoS)

The default `make build` produces a **statically linked** binary
(`Makefile:407-412`, `-extldflags "-static"`). Installing a custom plugin on
it killed the whole gateway process with:

```
fatal error: runtime: plugin has empty pluginpath
```

The plugin row had already committed, so every subsequent boot also crashed
until the row was disabled. **Custom plugins require the dynamic build
(`make build DYNAMIC=1`, documented in `docs/plugins/building-dynamic-binary.mdx`),
and the install endpoint should never be reachable on a static build in
production.** This is in the PR's suspected-issues list.

## Finding 2 — build the plugin against the exact same module graph

Go plugins refuse to load when any shared package differs. Observed:

- Plugin built outside the workspace (published modules) →
  `plugin was built with a different version of package internal/goarch`,
  then (with matching flags) `... package github.com/mark3labs/mcp-go/mcp`.
- The repo's own `examples/plugins/hello-world`, built per its Makefile
  against published modules, failed to load into a `LOCAL=1` binary the same
  way.
- What worked: put the plugin module **inside the repo workspace**
  (`go work use ./tmp-plugins/vespra-marker`), `go mod tidy`, and build with
  the same flags as the host:

```bash
CGO_ENABLED=1 go build -buildmode=plugin -ldflags="-w -s" -trimpath -o plugin.so .
```

For releases built with `GOWORK=off` (the default `make build`), the plugin
must instead pin the published module versions the release used. Either way:
same Go toolchain (1.27.4), same flags, same dependency versions.

## Built-in alternative

If the plugin can be compiled in, skip `.so` entirely: new module under
`plugins/`, register the name in `lib.IsBuiltinPlugin`
(`transports/bifrost-http/lib/config.go:165`) and its constructor; enable with
`POST /api/plugins` without a `path`. No dynamic build needed, no load-time
version checks. Worked example in `docs/vespra/06-change-guide.md` task 2.
