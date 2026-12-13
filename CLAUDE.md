# CLAUDE.md — Vespra fork of Bifrost

Read `VESPRA.md` first: it is the one-page map of this codebase (what Bifrost
is, how to run it, top-10 files, the fork verdict) with links to the full
docs in `docs/vespra/`.

Then read `AGENTS.md` — the upstream engineering rulebook. Its contracts are
enforced by repo tests (live store, handler/manager split, harness cases) and
apply to every code change.

Key orientation:

- Run/build/test: `docs/vespra/00-run-it.md`
- What exists (providers, routes, tables, config keys): `docs/vespra/01-inventory.md`
- How a request flows: `docs/vespra/02-architecture.md` and `docs/vespra/flows/`
- How to make common changes: `docs/vespra/06-change-guide.md`
- Security posture and pre-customer checklist: `docs/vespra/07-security.md`

House rules: additive changes over edits in hot files; no secrets in the
repo; `docs/vespra/` citations are pinned to commit `f636ae65`.
