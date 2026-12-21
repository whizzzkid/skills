---
name: wk-workstyle
description: >-
  Unified universal code-quality, formatting, error-handling, and
  behavioral-first testing skill. Runs the project-config-wins probe, enforces
  semantic naming, smallest-complete-change structure (120-col, guard clauses,
  depth ≤3, ≤30–40 line functions), async hygiene, WHY-only docs & stale-comment
  removal, fail-open/retry error contracts, and happy/sad/edge testing with
  mutation verification. Pairs with wk-workstyle-langs.
argument-hint: '[scan|check <path>]'
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# Workstyle

Universal code-quality, formatting, error-handling, and testing gate for every source file written or edited. **Project
config always wins** — fill gaps only, never override. Pair with `wk-workstyle-langs` (language/shell/`curl` idioms)
and `wk-design-review` (CSS/design tokens).

## Step 0: Detect Project Style Authority

Run once per session per repo and cache the merged rule set:

```bash
find . ! -name . -prune -type f -print | LC_ALL=C sort | while IFS= read -r cfg; do
  name=${cfg#./}
  case "$name" in
    .editorconfig|.eslintrc*|prettier.config.*|.prettierrc*|pyproject.toml|setup.cfg|.rubocop.yml|\
    rubocop.yml|.rubocop_todo.yml|.golangci.yml|golangci.yml|rustfmt.toml|.rustfmt.toml|.clang-format|\
    .stylelintrc*|.flake8|tox.ini|mypy.ini) echo "found: $name" ;;
  esac
done
```

- **Repo config governs → repo wins.** Flag overrides once per session; never emit findings contradicting repo config
  or requiring `eslint-disable` / `rubocop:disable` (escalate to user).
- **Greenfield / no repo config:** apply user defaults as-is and note in the first commit that formatting reflects user
  defaults.
- Formatter disagrees with existing repo code → run the formatter on a scratch copy as oracle and surface the conflict.

## Smallest Complete Change (HARD RULE)

State `Building: <exact ask>. Skipping: <extras>.` before coding; take the first option that fully works:

1. Not asked for → skip it.
2. Existing helper, component, or test utility in the repo → reuse it as callers do.
3. Standard library / platform feature → prefer over adding a package (~20 lines of stdlib beats a new dep).
4. Already-installed dependency (verified in manifest/lockfile) → reuse it; else minimum working code.

- One request = one path: skip unrequested search paths, env overrides, shims, fallbacks, and plugin points. Function
  beats class; class beats framework; no abstraction for one caller.
- **Never cut:** trust-boundary validation, data-loss error handling, security, accessibility, or explicit asks.

## Naming

- **Descriptive names in ALL scopes** (production, tests, temporaries). Reject vague names: `data`, `temp`, `result`,
  `info`, `value`, `obj`, `thing`, `helper`, `do_stuff`, `manager`, bare `handler`. Single-letter only for trivial loop
  indices (`i`, `j`, `k`) or math. No ad-hoc abbreviations/initialisms unless project convention.
- **Constants in `ALL_CAPS`** (unless language/repo convention differs, e.g. Go exported `PascalCase`). No bare magic
  numbers/strings (`0`, `1`, `-1`, `""`, booleans in obvious arithmetic exempt).
- **Boolean variables & predicates read as assertions:** `isLoading`, `hasPermission`, `canRetry`.
- **Semantic-accuracy gate (required):** identifiers must truthfully describe what their value *means*, not merely pass
  casing. Domain terms (`blocker`, `critical`, `nitpick`, `error`) must match the real boundary; security/eligibility
  intermediate sets must name who counts (e.g. humans+bots vs humans).

## Layout, Formatting & Structure

- **≤120 columns** (or repo config), wrapped at semantic boundaries; trim trailing whitespace; single trailing newline.
- **Indent:** 2 spaces default (4 for Python, tabs for Go/Makefile, or repo config); never mix tabs and spaces.
- **Imports & vertical spacing:** imports at top grouped stdlib → third-party → local, separated by blank lines; never
  mid-file. Two blank lines between import block and first declaration, and between top-level functions, classes, and
  import groups (unless repo formatter sets otherwise).
- **Guard clauses first:** return/throw early on invalid preconditions. **Max nesting depth 3**; extract past that.
- **Single-responsibility functions ≤30–40 lines** (excluding docstrings/blanks); split into helpers past that.
- **Ternaries: one level, one line, never inside a call argument.** Multi-line, nested, or argument-embedded → hoist to
  `if`/`else` or default + `if` override.
- **No vague logic:** reader must not need to run code to understand it — reject hidden side effects, undocumented
  magic numbers, conditions mixing AND/OR without parentheses, and shadowing built-ins.
- **No boolean trap params** (`createUser({ notify: true })`, not `createUser(true)`). **No input-param reassignment**
  (bind a new local; if idiom requires it, add a one-line comment). **No commented-out code** (delete it).
- **Duplication & Rule of Three:** grep before pasting; ≥3 near-duplicates → lift a helper (lift → migrate → extend).
  **Pure-coincidence exception:** same shape with unrelated semantics is not duplication — never force an abstraction.
  **Prefactor trigger:** if the change touches ≥3 near-identical sites OR the codebase already carries ≥5 copies of a
  pattern being extended, lift-and-migrate before extending. Never mirror a constant owned by another language/service —
  read or fix it at the owner.

## Async & Concurrency

- **No temporal coupling:** require explicit `await`, join, channel, or lock between dependent async ops.
- **No unbounded `.then()` chains:** >2 levels → named `async` function with `await`.
- **Propagate async errors:** never silent `.catch(() => {})`. Swallowing a rejection is allowed only on a
  fire-and-forget background branch whose caller already returned, never on a return-path promise.

## Docs, Docstrings & Comments

- **Public callables get language-native docstrings** (JSDoc, Python `"""`, Rustdoc `///`, Go doc, YARD): **one-sentence
  summary** (split function if more is needed), params (types + meaning), return shape, errors/side effects. Skip
  trivial private helpers. Python flowing docstring text follows **PEP 257 (72-col)** unless `pyproject.toml` overrides.
- **WHY, not WHAT & full-width single line:** inline comments explain hidden constraints, non-obvious invariants,
  workarounds, or perf trade-offs — compressed to one line using the full column limit (**no early wrapping** at 60 cols
  when 120 are available). Strip WHAT-only, task-context, or function-name-restating comments.
- **Mandatory stale-comment removal:** update or delete adjacent comments and `@param`/`@return` tags that no longer
  match edited code. Verify factual claims in comments against source before writing them.
- **Docstring/comment auto-fix vs judgment:** auto-fix silently → delete WHAT-only/stale tags, compress single-thought
  multi-line comments, add missing `@param`/`@return` to an existing doc block. Surface for judgment → public API with
  no doc comment at all, ambiguous WHY candidate, comment exceeding column limit even when compressed.

## Error Handling

- **Never swallow errors silently:** every `catch`/`rescue`/`except` logs, re-raises, or translates to a domain error.
- **Operational vs programmer errors:** handle operational errors (timeout, missing file) gracefully; fail fast on
  programmer errors (contract violation).
- **HARD RULE — raise-to-retry / downstream handling is defined by the code's own hooks, not framework defaults:**
  grep the class and ancestors for class-dispatching hooks (retry delay, exhaustion, error map), add an explicit branch
  for the new error class, spec each hook's window and terminal outcome directly, and state exact hook window + terminal
  outcome in comments (never "retries until it can").
- **Fail-open ("never blocks caller") promise lives at the call site:** wrap construction + call + result handling in
  one rescue of the standard error base (Ruby `StandardError`, Python `Exception`, JS `catch`) and log it. Never rescue
  signals/exit (`Exception` in Ruby, `BaseException` in Python). **Inside that wrapper, the fail-open promise outranks
  fail-fast for programmer errors.** Spec a stubbed *raise* alongside returned failure and assert the caller completes.
- **List every producer before remapping a status code or error class:** include redirects (sign-in redirect turning an
  expired session into `404`), auth middleware, routing misses, and proxies. Narrow indistinguishable matches (e.g.
  `redirect: 'manual'`) and spec the server behavior the client relies on.

## Behavioral-First Testing

Test observable behavior through the public contract, never private internals. Tie-breaker: if rewritten from scratch
keeping the contract, does the test pass? Yes → behavioral; no → structural.

- **Non-skippable coverage reminder:** note any non-trivial code addition without a corresponding test; never silently
  skip. **New-line coverage exceptions:** one-off scripts, migration runners, CLI entry-point scaffolding, and trivial
  delegators covered transitively.

1. **Classify change:**
   - **New feature:** full happy/sad/edge matrix.
   - **Bug fix:** **regression test first**, run red with fix defeated unambiguously (e.g. per-caller lock name — never
     a truthiness trick the language may not honor).
   - **Refactor:** existing behavioral tests pass unchanged.
   - **Perf / observability:** same correctness, different runtime/output — still prove behavioral correctness and add a
     perf or metric assertion.
   - **Pure deletion:** drop only deleted-contract tests.
2. **Map paths before writing:**
   - **Happy:** one test per distinct success outcome shape (empty vs populated, found vs not-found).
   - **Sad (mandatory):** every documented failure mode and error type/code/message.
   - **Edge:** boundaries (empty/single/many, min/max/off-by-one), null-equivalents, concurrency/ordering, semantic
     type confusion, format validators built from **real example values** in the codebase/spec.
3. **Test type:** behavioral unit (default) → property-based → snapshot → integration → structural (last resort only,
   with one-line comment naming the unavailable observation).
4. **Writing & hygiene:**
   - **Reuse the package's test helper before writing one:** grep sibling test files; reuse/extend instead of forking.
     Treat "not X" doc comments (e.g. not OS temp dir) as CI/env constraints the new code must honor.
   - Arrange → Act → Assert; one observable claim per test; mock only at process boundaries (never private state or
     mock-call-count as primary assertion).
   - **No shape-only assertions as proof a feature works:** drive the real entry point + a negative case.
   - **Framework-produced objects & lifecycle fakes:** capture a real instance from the running stack (diffing env flags
     vs deployed envs) before building fixtures; keep ≥1 real-framework path test. When faking a framework's event
     sequence, model its **object lifecycle** too (disconnect old & connect new instance at teardown/rebuild points; add
     a negative control keeping cross-event state on the instance and confirm it fails; durable state lives in module
     scope or document).
   - **Error-text matchers:** keep ≥1 real-error canary from the real dependency beside stubbed cases.
   - **Injected faults/races/spies:** assert the injection fired; for check-then-act races, use a bounded rendezvous so
     threads overlap at the critical window, keeping **`N × timeout` under any lock wait**. **Mutate the call site, not
     only the unit** to verify wiring.
   - **Bound every blocking wait & FIFO unblocking:** wrap in `perl -e 'alarm N; exec @ARGV'`, redirect to files (never
     capture pipes held open by descendants), free any still-blocked FIFO reader by opening the FIFO for writing under a
     short alarm, use fresh IPC paths, and kill/wait background pids in teardown. Run ad-hoc suite invocations under a
     time limit too; kill leftover processes before rerunning a timed-out suite.
   - **Interactive CLIs → emulated terminal (not bare pty):** `pty.fork`, set `TIOCSWINSZ` before exec, reply to terminal
     queries (`ESC ]11;?`, `ESC [6n`), type answers only when each prompt appears (with quiet-timeout fallback), write
     `\x04` after last answer; bound the runner and inspect raw output with `cat -v`.
   - **Screenshot exclusion → decoded pixels:** compare decoded pixels against a manually excluded baseline + include a
     negative control where the UI stays visible (never encoded image bytes or computed ancestor visibility; prefer
     `display: none`).
   - **Faked `HOME` + leak audit:** unset `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, `XDG_CACHE_HOME`,
     `XDG_RUNTIME_DIR` in a shared helper loaded by **every** suite running the tool; add a test asserting config lands
     under fake `HOME`; after the first local run, audit real config/state dirs for leaked artifacts.
   - **Cascade failures:** when full suite fails but isolated test passes, fix the earliest failing test first. Resolve
     handles at schedule time (leaked timers re-resolve globals like the next test's `document` at fire time).
5. **Mutation verification (required for new behavioral tests):** minimally mutate the implementation (`<`→`<=`, flip
   branch, hardcode return, drop guard, swap args); run exact test **by description** (not source line) and confirm its
   name in runner output; confirm failure; restore from pre-mutation copy + `cmp` (never `git checkout`/`restore`/
   `stash`). Surviving comparison mutant → check zero-valued fixtures. Shipping > ~5 new tests → **batch 3–5 different
   mutations** and confirm each fails ≥1 test.
6. **Coverage as receipt:** inspect only after tests pass and mutations verify; uncovered branch → add missed path or
   delete dead code; never write structural line-touching tests.

## Apply or Report

- **Auto-fixable** (rename, constant, wrap, import sort, stale comment removal) → apply silently, note in commit.
- **Requires judgment** (restructure, extract helper, add test) → surface with location and concrete fix sketch.
- **Conflicts with project config** → suppress; never fight the linter.

Summarize: `"Workstyle pass: {n} auto-fixed, {m} suggestions, {p} suppressed (project config). Sub-skills run: {list}.
Changed files: {list}."`
