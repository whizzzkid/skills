---
name: wk-workstyle-langs
description: >-
  Per-language code-quality idioms and command safety — TypeScript/JS, Python,
  Go, Rust, Ruby/Rails, Astro, Shell scripts & compound commands (zsh/bash
  portability, traps, set -e), and transport-safe curl (-sS, exit-code capture,
  redirect & token hygiene). Pairs with wk-workstyle; project linter config
  always wins.
argument-hint: '[scan|check <path>]'
model: haiku
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-luna
---

# Workstyle — Languages, Shell & curl

Per-language idioms, shell portability rules, and transport-safe `curl` conventions. Pairs with `wk-workstyle` (which
runs the Step 0 project-config probe). **Project linter/formatter config always wins** — fill gaps only, never fight
repo settings.

## TypeScript / JavaScript (`.ts .tsx .js .jsx .mjs .cjs`)

- **`const` over `let`; never `var`.**
- **No `any` in TypeScript:** use `unknown` and narrow before use. Add explicit return types on public functions.
- **Arrow functions for callbacks** (unless `this` binding is required); named functions for top-level declarations.
- **Nullish coalescing (`??`) over `||`** for defaults (`||` treats `0`, `""`, `false` as missing).
- **Optional chaining (`?.`) over guard chains**, and narrow results with `value === null || value === undefined` (a
  null-only check leaves `undefined`).
- **Destructure at the call site** when reading ≥3 fields from an object.
- **`Promise.all` for independent async operations** — never sequential `await` when calls are independent.
- **`//` on every continuation line of a multi-line comment:** after editing a `//` block, verify every line keeps its
  `//` prefix (a dropped `//` can parse as a label/expression that `node --check` accepts but throws at runtime).

## Python (`.py`)

- **Type hints on all public functions** (PEP 484); use `from __future__ import annotations` for forward references.
- **f-strings** over `.format()` or `%` interpolation.
- **`dataclass` or `TypedDict`** for structured data bundles, not raw dicts.
- **`pathlib.Path`** over `os.path` string manipulation.
- **Context managers (`with`)** for every resource that must be closed.
- **`logging`** over `print` for anything that isn't CLI/script stdout.
- **No mutable default arguments:** `def f(items=None): items = items or []`, never `def f(items=[])`.

## Go (`.go`)

- **Handle errors immediately** as values; wrap with `fmt.Errorf("context: %w", err)` — never discard.
- **Table-driven tests** for multi-variant functions; unexported identifiers for package-internal state (minimal
  exported API); **no `panic` in library code**; `defer` cleanup immediately after acquire.
- **Per-commit format gate (blocking, not per-session):** run `gofmt -l .` (or repo's `gofumpt`) before **every**
  commit touching `.go` files (editor/hook formatting does not run in agent sessions; adding, widening, or **removing**
  a struct tag shifts alignment). Non-empty output blocks commit (`gofmt -w` then re-check).
- **Struct field/tag edits → run `goimports` on the whole file:** `gofmt` alone can miss sibling alignment across
  struct tags; run `goimports -local github.com/$GITHUB_ORG/<repo> -w <file>` when the repo uses `goimports`.

## Rust (`.rs`)

- **No `.unwrap()` or `.expect()` in production paths** — propagate with `?` or `match`.
- **Prefer `&str` over `String`** for borrowed parameters that do not need ownership.
- **`#[derive(Debug)]`** on all public types; **`///` doc comments** on public items (include `# Examples` when
  non-trivial).
- **`clippy::all` clean** before committing.

## Ruby & Rails (`.rb`, Ruby `bin/` scripts)

- **Naming & header:** predicate methods end in `?`, mutating methods in `!`; `# frozen_string_literal: true` at top
  of every file.
- **Control flow & enumerables:** guard `return`/`next`/`break` over `unless … else`; `map`/`select`/`reduce` over
  imperative loops; parenthesize endless/beginless ranges in `case/when` (`when (50..)`, `when (..29)`).
- **Exceptions:** `raise` specific subclasses (no bare `RuntimeError`); never `rescue Exception` (`StandardError` max).
- **Comments & regexes:** **ASCII-only in comments** (`-`, `->`, `...` — no em/en dashes or smart quotes); literal
  single space in regex → `\x20` (not bare space or `[ ]`); `MatchData` named captures use `match[:name]` after a `nil`
  check (not `.fetch`).
- **Sorbet strict-mode traps:** test base-controller `before_action` via a concrete named subclass (not anonymous
  `controller do`); prefer a plain sig'd class over `ActiveSupport::Concern` when no concern precedent exists; spec
  helpers use `let(:name) { ->(...) { ... } }` or a support module (never `def` inside an example group); never
  bare-forward a named block (`def m(&blk) = run(&blk)`) — reference `blk` as a value so `Naming/BlockForwarding`
  cannot break `sorbet-runtime`.
- **RuboCop pre-stage gate:** run `bundle exec rubocop --no-color <changed-files>` before staging (**delegating the
  edit never delegates the lint** — whoever stages runs it). Skip only when the repo has no RuboCop config or
  `bundle exec rubocop` is unavailable. After unsafe `-A` autocorrect, re-run RuboCop and affected specs.
- **Rails bootstrap before manual repair:** when `bundle exec`, `bin/*`, `rake`, or `rails` fails with `GemNotFound` or
  missing-env errors, locate and run canonical bootstrap (`bin/setup`, `bin/bootstrap`, `script/setup`, `Makefile`)
  before any manual `bundle install`/`gem install`. Allow a **generous timeout** (gem builds, asset compiles, container
  starts — never assume a hang); never pivot away from a bootstrap failure.
- **Tapioca RBIs after routes edits:** run full `bin/tapioca dsl` (never a constant-scoped subset, and never pass an
  unresolved constant which deletes its RBI); inspect `git status` for deleted RBIs (any deletion is a regression) and
  **stage only the RBI paths the run changed**.
- **Secret-configurable settings (HARD RULE):** trace the config library's resolution chain in source (cache, env,
  secrets store, manifest) before wiring; declare sensitive keys in every deployed env block, keep a dev/test default,
  document the env override plus cache/restart semantics, and **note the secret must exist in every deployed env before
  the first reader ships**.

## Astro (`.astro`, `astro.config.*`)

- **Layouts & styles:** layouts receive `Astro.props` (frontmatter) and `<slot />` for content (never re-parse child
  frontmatter manually). **Scoped styles are the default** — use `is:global` only when styles must escape the component
  boundary.
- **View transitions:** include `<ClientRouter />` (`astro:transitions`) in `<head>`. Put `transition:persist` on DOM
  state that must survive navigation (sidebars/scroll containers also need `position: sticky; overflow-y: auto` +
  `max-height`), and reconcile stale server attributes (`aria-current`, active classes) in `astro:after-swap`. Wrap
  view-transition animations in `@media (prefers-reduced-motion: no-preference)`. Verify client swap vs full reload
  with `window.__testMarker`.
- **Head scripts:** use `is:inline` for paint-blocking or per-navigation scripts (theme restore, analytics); otherwise
  Astro deduplicates them to run only once.
- **Islands:** use the most restrictive directive that works — none (static) > `client:visible` > `client:idle` >
  `client:load`; use `client:only="<framework>"` when SSR is impossible.
- **Content collections:** define Zod schemas in `src/content/config.ts`; query via `getCollection()`/`getEntry()`
  (never raw `import.meta.glob`); keep slugs unique.

## Shell Scripts & Compound Commands (bash / sh / zsh)

- **Script header & hygiene:** `set -euo pipefail`; quote every variable (`"$var"`); `local` in functions; **named
  constants** for magic values at top of script; `[[ … ]]` over `[ … ]` in bash (in bats tests, end non-final `[[ ]]` /
  `(( ))` with `|| false` for bash 3.2 errexit, and run mutants/new tests under **bash ≥4.1** via
  `PATH="$(brew --prefix)/bin:$PATH" bats …` — a green bash 3.2 run is weaker evidence than bash 5 CI).
- **Heredocs, `printf` & new-script gate:** use heredocs over `echo` chains. For generated text (Python, nested
  scripts, payloads containing heredocs), **write to a file first**; if a heredoc must stay, use a unique quoted
  delimiter (`<<'PYEND'`) and grep the body for it before running. Use `printf '%s'` over `echo` for captured payloads.
  Comment each function in scripts with ≥3 functions. Confirm a new script hits the lint gate (**file count rises** or
  lint path directly) and run new install/bootstrap scripts end-to-end once on a clean host.
- **`readonly` naming:** never give a `readonly` constant a name anything later assigns (`VAR=x cmd`, `local VAR`,
  `for VAR`, `read VAR`).
- **Capture non-zero exit under `set -e`:** always `rc=0; out=$(cmd) || rc=$?` — never `cmd; rc=$?` (`;` does not
  suppress `errexit`).
- **Sourced files & libraries:** survive caller `set -e` — guard designed non-zeros (`wait`, `kill`) with `|| :` and a
  comment; never end a function with `[ cond ] && cmd` (use `if …; then …; fi`); test under `set -e` in `sh`, `bash`,
  and `zsh` (direct and inside `$(…)`), then **drop one guard and confirm the test goes red**.
- **Traps & `local` scope:** register `trap 'rm -rf "$tmp"' EXIT INT TERM` immediately when creating temp files/dirs.
  Declare every trap-referenced variable at **script scope** (`tmp=""`), never `local` (unbound/empty at `EXIT`).
  Never pair `${VAR:?msg}` with an `EXIT` trap (bash 3.2 resets `$?` to `0`) — use `if [[ -z "${VAR:-}" ]]; then …;
  exit 1; fi`.
- **Secret presence check (disclosure trap):** use `[ -n "$VAR" ] && echo set || echo unset` or `shasum` fingerprint.
  Never use `${SECRET:-default}` or `${VAR:+yes}${VAR:-NO}` on stdout/stderr (`${VAR:+yes}${VAR:-NO}` is two
  independent expansions — on the set path it prints the live secret verbatim; treat as disclosure requiring rotation).
  Never put secrets on an argv `ps` can read.
- **Zsh/bash portability (all 7 traps + bash 3.2):**
  1. **Word-splitting:** zsh never splits unquoted `$var` in any position — use arrays (`cmd=(git -C dir); "${cmd[@]}"
     add`) for commands and `while IFS= read -r a b` / `read -r a b <<< "$r"` for rows.
  2. **Indirect expansion:** `${!var}` is bash-only (aborts zsh with `bad substitution`) → use `printenv "$var"` exit
     status.
  3. **`PIPESTATUS`:** bash-only (zsh uses 1-based `pipestatus`); `${PIPESTATUS[0]}` expands empty so `${rc:-0}` inverts
     a failure into a pass → drop the pipeline instead.
  4. **Glob qualifiers:** `(N)`, `(.)` are zsh-only and reparsed as literal patterns when `bareglobqual` is off →
     enumerate with `find … -print | while IFS= read -r`.
  5. **Reserved variables:** never assign `path`, `cdpath`, `fpath`, `manpath`, `module_path` (zsh ties them to `PATH`
     etc.) or `status` (zsh read-only) — in scripts AND fenced doc recipes; use `doc_path`, `rc`.
  6. **ANSI-C quotes inside double quotes:** `"${x/|/$'\n'}"` emits literal `$'\n'` in zsh → assign `nl=$'\n'` outside
     double quotes and expand `"$nl"`.
  7. **Unquoted leading `=`:** zsh `EQUALS` treats `=foo` as command lookup (`echo ===` aborts) → quote `'==='`.
  - **Bash 3.2 targeting (macOS hooks):** avoid `mapfile`/`readarray`, `declare -A`, `${var^^}`/`${var,,}`, negative
    array indices; verify with `/bin/bash`.
  - **Foreign/CI snippets:** replay verbatim via `bash -c` (not login zsh), swapping platform flags (`stat -c` vs
    `stat -f`).
- **Faked `HOME` + leak check:** unset `XDG_*` so tools don't write to real config dirs:
  `env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME -u XDG_RUNTIME_DIR HOME="$tmp" cmd`, then
  **list the real target dir** to confirm nothing leaked.
- **Non-zero state check = `unknown`, never clean:** branch on exit status before reading empty stdout.
- **Text-tool trap table (`sed` / `awk` / `perl` / `grep` / `printf`):**

| Tool | Trap | Safe pattern |
|------|------|--------------|
| BSD CLI | Options after operands become filenames (`mv src -v` → `./-v`) | Put flags before operands or terminate with `--` |
| `sed` | `sed -i` breaks on BSD (needs suffix); `q}` aborts BSD; BRE `\|` is literal | In-place → `perl -pi -e 's{a}{b};'`; close `q;` before `}`; use `-E` `(A\|B)` |
| `awk` | `END { exit N }` overwrites rule-body `exit`; no PCRE (`\S`/`\d`/`\w`); `ENVIRON[]` disjoint from `-v`; side file as operand leaks into output | Set flag + `END { exit !ok }`; use `[[:space:]]`/`[^[:space:]]`; load side files via `-v` + `getline` |
| `perl` | `-p`/`-pi` `\s*$` eats trailing `\n` (joins lines in YAML/JSON) | Use `[ \t]*$` or `-l`; `git diff` structured files after bulk edits |
| `grep` | Leading `-` in `$pat` parsed as flag; `-lc` caps at 1 on BSD; `-s` hides stderr & `-q` masks rc=2 on match; `grep -c \|\| echo 0` outputs `0\n0`; `\|\|` on scan conflates rc=1 & rc=2 | Always `grep -e "$pat"`; never pair `-l`+`-c`; discriminate rc `0`/`1`/`≥2`; `n=$(grep -c ...); n=${n:-0}`; prefix `command` + positive control; normalize wrapped prose + `grep -o \| wc -l` |
| `printf` | Extra args reuse format string (silently doubles rows) | Match specifier arity exactly; one record per call |
| Pipes | `$?` after `cmd \| head/tail/sort/wc` is always `0` (verdict loss); early-closing previews trigger `pipefail` SIGPIPE (141) | Redirect scan to file and capture `rc=0; cmd >"$out" \|\| rc=$?`; keep previews out of `pipefail` gates |

## Transport-Safe `curl`

- **HARD RULE — `-sS`, never bare `-s`, on any parsed call:** `-s` silences progress *and* DNS/TLS/connect errors;
  `-sS` silences progress while keeping stderr diagnostics.
- **HARD RULE — capture & branch on exit code before parsing JSON/API responses:** separate transport failures
  (non-zero `CURL_EXIT`) from API-level JSON errors (exit `0` + `jq` check). Do **not** pass `--fail-with-body` by
  default on JSON APIs (use `--fail-with-body` only when non-JSON HTTP 4xx/5xx responses should abort at transport).

  ```bash
  RESPONSE=$(curl -sS -X <METHOD> "<URL>" -H "Authorization: Bearer $TOKEN" -d "$PAYLOAD")
  CURL_EXIT=$?
  if [ "$CURL_EXIT" -ne 0 ]; then
    echo "Network error (curl exit $CURL_EXIT) — see stderr above" >&2
  elif [ -z "$(printf '%s' "$RESPONSE" | jq -r '.web_url // empty')" ]; then
    echo "API error: $(printf '%s' "$RESPONSE" | jq -r '.message // empty' || printf '%s' "$RESPONSE")" >&2
  fi
  ```

  Branch order is fixed: non-zero exit → transport failure; zero exit + missing expected field → API-level error. Need
  the raw HTTP status code separately → `curl -sS -o body.txt -w '%{http_code}'`.
- **Never pair `-X` with `-L`:** `-X <METHOD>` forces that method across 301/302/303 redirects. Let `-d`/`--data`
  imply POST (downgrades to GET on redirect); keep `-X` for `PUT`/`PATCH`/`DELETE` without `-L`, or use `--post301`/
  `--post302`/`--post303`.
- **HARD RULE — keep secrets off CLI args:** never hardcode a token in `-H` (visible in `ps` and shell history). Pass
  via a quoted env var (`-H "Authorization: Bearer $TOKEN"`), `--config -`, or a restricted `@file`.
