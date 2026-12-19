# wk-workstyle-langs

> Per-language code-quality idioms (TypeScript/JS, Python, Go, Rust, Ruby/Rails, Astro), portable Shell script and
> compound-command rules, and transport-safe `curl` conventions. Pairs with [`wk-workstyle`](../workstyle/README.md).

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-workstyle-langs [scan\|check <path>]` |
| Model-invocable | automatic on source edits in supported languages, shell scripts/commands, or parsed `curl` calls |

## Coverage

- **TypeScript / JavaScript** — `const` over `let`, no `any`, explicit public return types, `??`/`?.` narrowing,
  `Promise.all`, multi-line `//` comment integrity.
- **Python** — PEP 484 type hints, f-strings, `dataclass`/`TypedDict`, `pathlib`, context managers, `logging`, no
  mutable defaults.
- **Go** — immediate error handling with `%w`, table-driven tests, no library `panic`, `defer` cleanup, blocking
  per-commit `gofmt -l .` and `goimports` struct-tag alignment.
- **Rust** — no `.unwrap()`/`.expect()` in prod, `&str` params, `#[derive(Debug)]`, `///` docs, `clippy::all` clean.
- **Ruby & Rails** — `?`/`!` naming, `frozen_string_literal`, ASCII-only comments, Sorbet strict-mode traps, RuboCop
  pre-stage gate, `bin/setup` bootstrap before manual gem repair, full `bin/tapioca dsl` on route edits, and
  source-traced secret config chains.
- **Astro** — `<ClientRouter />`, `transition:persist` + `astro:after-swap` sync, `is:inline` head scripts, minimal
  `client:*` hydration, typed content collections.
- **Shell & compound commands** — `set -euo pipefail`, quoting, `rc=0; cmd || rc=$?`, script-scope trap variables,
  zsh/bash portability (no `path`/`status` vars, no unquoted word-splitting), `XDG_*`-clean faked `HOME`.
- **Transport-safe `curl`** — `-sS` (never bare `-s`), exit-code capture before parse, `--fail-with-body`, no `-X`
  with `-L`, and secrets kept off CLI arguments.
- **Integrations** — defers project-config detection to [`wk-workstyle`](../workstyle/README.md) Step 0 and runs
  alongside it in [`wk-workflow`](../workflow/README.md) Phase 2 before [`wk-commit`](../commit/README.md).
