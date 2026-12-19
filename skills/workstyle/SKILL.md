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
  version: '2026.12.19-064804'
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
    rubocop.yml|.golangci.yml|golangci.yml|rustfmt.toml|.rustfmt.toml|.clang-format|.stylelintrc*|\
    .flake8|tox.ini|mypy.ini) echo "found: $name" ;;
  esac
done
```

- **Repo config governs → repo wins.** Flag overrides once per session; never emit findings contradicting repo config
  or requiring `eslint-disable` / `rubocop:disable` (escalate to user).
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
- **Imports at top:** grouped stdlib → third-party → local, separated by blank lines; never mid-file.
- **Guard clauses first:** return/throw early on invalid preconditions. **Max nesting depth 3**; extract past that.
- **Single-responsibility functions ≤30–40 lines** (excluding docstrings/blanks); split into helpers past that.
- **Ternaries: one level, one line, never inside a call argument.** Multi-line, nested, or argument-embedded → hoist to
  `if`/`else` or default + `if` override.
- **No boolean trap params** (`createUser({ notify: true })`, not `createUser(true)`). **No input-param reassignment**
  (bind a new local; if idiom requires it, add a one-line comment). **No commented-out code** (delete it).
- **Rule of Three:** grep before pasting; ≥3 near-duplicates → lift a helper (lift → migrate → extend). Never mirror a
  constant owned by another language/service — read or fix it at the owner.

## Async & Concurrency

- **No temporal coupling:** require explicit `await`, join, channel, or lock between dependent async ops.
- **No unbounded `.then()` chains:** >2 levels → named `async` function with `await`.
- **Propagate async errors:** never silent `.catch(() => {})`. Swallowing a rejection is allowed only on a
  fire-and-forget background branch whose caller already returned, never on a return-path promise.

## Docs, Docstrings & Comments

- **Public callables get language-native docstrings** (JSDoc, Python `"""`, Rustdoc `///`, Go doc, YARD): one-sentence
  contract, params (types + meaning), return shape, errors/side effects. Skip trivial private helpers.
- **WHY, not WHAT:** inline comments explain hidden constraints, non-obvious invariants, workarounds, or perf
  trade-offs — compressed to one full-width line. Strip WHAT-only, task-context, or function-name-restating comments.
- **Mandatory stale-comment removal:** update or delete adjacent comments that no longer match edited code. Verify
  factual claims in comments against source before writing them.

## Error Handling

- **Never swallow errors silently:** every `catch`/`rescue`/`except` logs, re-raises, or translates to a domain error.
- **Operational vs programmer errors:** handle operational errors (timeout, missing file) gracefully; fail fast on
  programmer errors (contract violation).
- **HARD RULE — raise-to-retry / downstream handling is defined by the code's own hooks, not framework defaults:**
  grep the class and ancestors for class-dispatching hooks (retry delay, exhaustion, error map), add an explicit branch
  for the new error class, spec each hook's window and terminal outcome directly, and document exact hook behavior.
- **Fail-open ("never blocks caller") promise lives at the call site:** wrap construction + call + result handling in
  one rescue of the standard error base (Ruby `StandardError`, Python `Exception`, JS `catch`) and log it. Never rescue
  signals/exit (`Exception` in Ruby, `BaseException` in Python). Spec a stubbed *raise* alongside returned failure and
  assert the caller completes.
- **List every producer before remapping a status code or error class:** include redirects (sign-in redirect turning an
  expired session into `404`), auth middleware, routing misses, and proxies. Narrow indistinguishable matches (e.g.
  `redirect: 'manual'`) and spec the server behavior the client relies on.

## Behavioral-First Testing

Test observable behavior through the public contract, never private internals. Tie-breaker: if rewritten from scratch
keeping the contract, does the test pass? Yes → behavioral; no → structural.

1. **Classify change:** new feature (full happy/sad/edge matrix); bug fix (**regression test first**, run red with fix
   defeated); refactor (existing behavioral tests pass unchanged); pure deletion (drop only deleted-contract tests).
2. **Map paths before writing:**
   - **Happy:** one test per distinct success outcome shape (empty vs populated, found vs not-found).
   - **Sad (mandatory):** every documented failure mode and error type/code/message.
   - **Edge:** boundaries (empty/single/many, min/max/off-by-one), null-equivalents, concurrency/ordering, semantic
     type confusion, format validators built from **real example values** in the codebase/spec.
3. **Test type:** behavioral unit (default) → property-based → snapshot → integration → structural (last resort only,
   with one-line comment naming the unavailable observation).
4. **Writing & hygiene:**
   - Arrange → Act → Assert; one observable claim per test; mock only at process boundaries (never private state or
     mock-call-count as primary assertion).
   - **No shape-only assertions as proof a feature works:** drive the real entry point + a negative case.
   - **Framework-produced objects:** capture a real instance from the running stack (diffing env flags vs deployed
     envs) before building fixtures; keep ≥1 real-framework path test.
   - **Error-text matchers:** keep ≥1 real-error canary from the real dependency beside stubbed cases.
   - **Injected faults/races/spies:** assert the injection fired; for check-then-act races, use a bounded rendezvous so
     threads overlap at the critical window. **Mutate the call site, not only the unit** to verify wiring.
   - **Bound every blocking wait:** `perl -e 'alarm N; exec @ARGV'`, redirect to files (never capture pipes held open
     by descendants), fresh IPC paths, kill/wait background pids in teardown.
   - **Faked `HOME`:** unset `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, `XDG_CACHE_HOME`, `XDG_RUNTIME_DIR`.
   - **Cascade failures:** when full suite fails but isolated test passes, fix the earliest failing test first.
5. **Mutation verification (required for new behavioral tests):** minimally mutate the implementation (`<`→`<=`, flip
   branch, hardcode return, drop guard, swap args); run exact test by name; confirm failure; restore from pre-mutation
   copy + `cmp` (never `git checkout`/`restore`/`stash`). Surviving comparison mutant → check zero-valued fixtures.
6. **Coverage as receipt:** inspect only after tests pass and mutations verify; uncovered branch → add missed path or
   delete dead code; never write structural line-touching tests.

## Apply or Report

- **Auto-fixable** (rename, constant, wrap, import sort, stale comment removal) → apply silently, note in commit.
- **Requires judgment** (restructure, extract helper, add test) → surface with location and concrete fix sketch.
- **Conflicts with project config** → suppress; never fight the linter.
