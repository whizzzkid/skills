---
name: wk-workstyle-testing
description: >-
  Tests for a code change — requires coverage of every new function/branch,
  behavioral (not implementation) assertions, sad-path tests for every error
  branch. Complements wk-testing-skeleton (which frames the plan) by enforcing
  the quality gate. Auto-invoked on any test edit; project linter wins.
argument-hint: '[scan|check <path>]'
allowed-tools:
  - Read
  - Glob
  - Grep
model: haiku
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2027.01.01-000459"
  internal: false
  model:
    openai: gpt-5.6-luna
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Workstyle — Testing Intent

Enforces the test quality bar for every test the agent writes or edits —
new-path coverage, behavioral assertions, and mandatory sad-path tests. Part of
the `wk-workstyle` family. **Project settings are authoritative — this skill
fills gaps only, never overrides.** When a linter/formatter config governs a
rule below, that config wins; see `wk-workstyle` Step 0 for the
project-style-authority probe.

## When to Use

Auto-invoked whenever the agent writes or modifies any test. Trigger contexts:

- Adding tests for a new feature or newly introduced function/branch.
- Writing a regression test for a bugfix.
- Adding or updating tests to verify a refactor preserved behavior.
- Adding sad-path / error-handling coverage.

Relationship to `wk-testing-skeleton`: that skill frames the test *plan*
(behavioral over structural, happy + sad paths, mutation check); this skill is
the quality *gate* that confirms the written tests meet the bar. They are
complementary — invoke testing-skeleton when planning, this when reviewing
written tests.

Manual: `/wk-workstyle-testing scan` (full working tree) · `/wk-workstyle-testing check <path>` (one file).

## Rules

- **Cover new lines.** For every function or branch added in the
  diff, ask: does a test exercise this path? If the answer is no
  and the code is non-trivial, add a test. Exceptions: one-off
  scripts, migration runners, CLI entry-point scaffolding, trivial
  delegators that are covered transitively.
- **Reuse the package's test helper before writing one.** Before
  adding a fixture, temp-dir, or other input-building helper, grep
  the sibling test files for a helper that builds the same kind of
  input; reuse or extend it, never fork a parallel one. Treat a
  helper doc comment that says "not X" (e.g. not the OS temp dir) as
  a constraint the new code must honor. (Existing helpers encode
  environment constraints, such as a path that resolves differently
  on CI than locally, that a locally-green fix never exercises.) The
  general form is `wk-workstyle-structure`'s reuse-existing-helper
  rule.
- **Keep unique fixture keys outside the factory sequence.** Choose a valid
  literal the generator cannot emit. Before pushing, run each new example
  alone and in the suite with several fixed random seeds (earlier tests
  can advance a shared sequence and hide a collision).
- **A faked `HOME` isolates nothing the tool resolves from an
  override first.** A helper that points `HOME` at a temp dir must,
  at load time, also unset every env var that outranks `HOME` in the
  tool's path lookup — for XDG-aware tools `XDG_CONFIG_HOME`
  `XDG_DATA_HOME` `XDG_STATE_HOME` `XDG_CACHE_HOME`
  `XDG_RUNTIME_DIR`. Load that helper from every suite that runs the
  tool, not some; add one test asserting the tool's config lands
  under the fake `HOME`; after the first local run, audit the real
  config/state dirs for leaked test artifacts. (An absolute override
  beats `$HOME`, so local runs write into the developer's real dirs
  while CI, whose runners set none, stays green.)
- **Assert observable behavior**, not internal state or private calls.
- **Preservation tests:** Seed distinct non-default values before the update.
  Assert the new result and every retained value. Omit the carry-forward
  in a negative control; require failure on the missing prior value.
- **Shape assertions never prove a feature works.** Asserting a
  config/data value equals an expected literal proves the input
  *looks* right, not that the parse → lookup → compare path runs — it
  still passes with a wrong lookup key, type mismatch, or comparison
  bug. To validate a feature works, drive it end-to-end through its
  real entry point (HTTP request, public method) against real values,
  with no stub of the path under test (e.g. `and_call_original`),
  asserting the observable outcome plus a negative case. Reserve
  structural/shape assertions for genuine schema-contract tests, never
  as a proxy for "it works."
- **Build fixtures for framework-produced objects from the real
  framework.** Code that filters or transforms objects a framework
  emits (traces/spans, events, request envs, ORM results) → print
  one real instance from the running stack before writing fixtures,
  build fixtures from that captured shape, and keep at least one
  example that produces the objects through the real framework path
  and asserts on its output. Before trusting the capture, diff the
  env vars and settings that toggle integrations between the capture
  environment and each deployed one; any difference → recapture
  under the deployed value. (Auto-activated integrations add
  wrappers, extra root nodes, or other identifiers the author never
  expected; hand-built fixtures encode the expected shape, so every
  example and mutant check passes while production matches nothing.)
- **Sad-path tests are mandatory** for any error-handling branch.
  A function that throws/returns-error with no corresponding test
  is untested error handling.
- **Error-text matchers need one real-error test.** Code that
  classifies a dependency's error by its message (database driver,
  client library, CLI) → keep at least one test that provokes the
  real error from the real dependency (a real-database canary)
  beside the stubbed cases. (A stubbed error proves only that the
  matcher matches its own literal; when the dependency rewords the
  message, every stubbed test stays green while production stops
  matching.)
- **Important:** **A regression test is trusted green only after it
  ran red.** Run it once with the fix defeated and require a failure.
  Defeat the fix with a mutation that changes behavior unambiguously
  (e.g. a per-caller lock name), never a truthiness trick the language
  may not honor. (A spec that stays green without the fix is vacuous.)
- **An injected behavior must prove it fired.** A spec that injects a
  race, fault, or concurrent winner by wrapping or stubbing a method
  (`and_wrap_original`, a monkeypatch, a spy) → record each injection
  (append to a list, or `have_received`) and assert it ran at least
  once, beside the end-state assertion. (Code can reach the same
  behavior through a sibling method — a relation's finder instead of
  the class-level one — so the stub never runs and the end-state
  assertion passes on the unfixed code too.)
- **Mutate the call site, not only the unit.** A new or changed
  helper with its own spec → also revert its caller to the old path
  and re-run the caller's tests; still green → the wiring is
  untested, so add a caller-level test. (A unit spec proves the
  helper works, never that anything calls it.)
- **End every bats `[[ ]]` or `(( ))` that is not the test's last
  command in `|| false`.** Bash older than 4.1 (stock macOS
  `/bin/bash` 3.2, which bats's `#!/usr/bin/env bash` runs when it is
  first on `PATH`) exempts both from errexit, so a false mid-test check
  is inert and the test stays green; `[ ]` and plain commands still
  fail. Run mutants and new tests under bash ≥ 4.1 as well
  (`PATH="$(brew --prefix)/bin:$PATH" bats …`); a green bash 3.2 run
  is weaker evidence than a bash 5 CI run. (An inert check accepts any
  output, so a suite stays green locally while CI fails it.)
- **Race specs force the window open.** For check-then-act races, a
  start barrier is not enough: wrap the check step in a bounded
  rendezvous (each thread waits, with timeout, until all have
  checked), so without serialization every thread passes the check
  before any acts; keep N × timeout under any lock wait. (A start
  barrier aligns thread start, not arrival at the critical window.)
- **Bound every blocking wait in a test.** A FIFO or socket read,
  a child `wait`, or a lock acquire with no deadline turns a hang
  into a stalled suite, never a failure — locally and in CI.
  - Wrap each blocking call in a hard timeout:
    `perl -e 'alarm N; exec @ARGV' <cmd>` (rc 142 on expiry; works
    on stock macOS and Linux — GNU `timeout` is absent from stock
    macOS).
  - The alarm kills only the exec'd process, never its
    descendants. Never run a bounded blocking command under a
    capture that waits for EOF (bats `run`, `$(...)`): redirect to
    a file (`rc=0; cmd >"$out" 2>&1 || rc=$?`), then free any
    still-blocked reader by opening the FIFO for writing under a
    short alarm. (A descendant blocked on the FIFO inherited the
    capture pipe and holds it open, so the capture — and bats at
    exit — waits forever after the alarm fired.)
  - Give each IPC case its own fresh pipe path; record every
    background writer's pid, then `kill` and `wait` it in teardown.
  - Run ad-hoc suite invocations under a time limit too. Before
    rerunning a suite that timed out, kill its leftover processes.
    (Orphans from the hung run contaminate repro counts.)
  - (A FIFO open blocks until a peer opens the other end: a
    one-shot writer serves only the reader whose open overlapped
    it, so a later reader on the same path blocks forever.)
- **Drive an interactive CLI's prompts through an emulated
  terminal, not a bare pty.** A byte relay (Python `pty.spawn`)
  leaves the window 0x0, answers no terminal query, and never
  signals EOF. Use a runner that:
  - `pty.fork`s, then sets `TIOCSWINSZ` in the child before exec
    (a 0x0 window makes pagers treat every output as overlong and
    swallow the answers);
  - replies to the queries the tool sends (`ESC ]11;?` background
    colour, `ESC [6n` cursor position) and types each answer only
    once its prompt string appears, with a long quiet timeout as a
    fallback (typed-ahead input is read as the query reply);
  - writes `\x04` after the last answer (EOF on a pty is the
    line-discipline EOF character; an exhausted stdin sends none,
    so a still-waiting prompt blocks forever).
  - Bound the runner per the blocking-wait rule above; read raw
    output with `cat -v` to see unanswered queries.
- **Prove screenshot exclusion with decoded pixels.** Compare decoded pixels
  against a manually excluded baseline and include a negative control where the
  UI remains visible. Never use encoded image bytes or computed ancestor
  visibility as proof: encoders can emit different bytes for identical pixels,
  and a descendant can override `visibility: hidden`. Prefer `display: none`
  when temporary exclusion must suppress the whole subtree. See
  [screenshot-exclusion evidence](references/screenshot-exclusion-evidence.md).

## Apply or Report

- **Auto-fixable** (mechanical) → apply silently, note in the commit message.
- **Requires judgment** → surface as a suggestion before committing: what the
  finding is, where, and a concrete fix sketch.
- **Conflicts with project config** → suppress; never fight the linter.

## Post-Completion

Invoke `wk-learn workstyle-testing`.
