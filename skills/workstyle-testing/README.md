# wk-workstyle-testing

> Enforces the test quality bar — new-function/branch coverage, behavioral
> assertions, and mandatory sad-path tests for every error branch.

**Version:** `2027.01.01-000459`

## Invocation

| Mode | Trigger |
|------|---------|
| Model-invocable | Automatic whenever the agent writes or modifies tests |
| User-invocable | `/wk-workstyle-testing scan` — full tree; `/wk-workstyle-testing check <path>` — one file |

## Rules at a Glance

- Cover new lines: every non-trivial function/branch added in the diff needs a test (narrow exceptions only).
- Reuse the package's existing fixture/temp-dir helper before writing one; a helper doc comment that says "not X" is a
  constraint the new code must honor.
- Use unique literals outside the factory’s output range. Run new cases alone and in seeded suite orders.
- A helper that fakes `HOME` also unsets the overrides that outrank it (`XDG_*` for XDG-aware tools), loads in every
  suite that runs the tool, and is backed by one test asserting config lands under the fake `HOME`.
- Tests assert observable behavior, not internal state or private method calls.
- Preservation tests seed prior values and must fail when the update stops carrying those values forward.
- Shape/structure assertions never prove a feature works — drive the real path end-to-end against real values instead.
- Fixtures for framework-produced objects (traces, events, request envs) are built from one captured real instance,
  and at least one example produces them through the real framework path; the capture is redone when a deployed
  environment's integration settings differ from the capture environment's.
- Sad-path tests are mandatory for every error-handling branch.
- Code that matches a dependency's error text keeps one test that provokes the real error (a real-database canary);
  stubbed error strings cannot catch upstream message drift.
- Screenshot-exclusion tests compare decoded pixels with a manually excluded
  baseline plus a visible negative control; encoded bytes and computed ancestor
  visibility are not proof.
- A regression test is trusted only after it runs red with the fix defeated; check-then-act race specs wrap the
  check step in a bounded rendezvous so the race window actually opens.
- A spec that injects behavior by wrapping or stubbing a method records each injection and asserts it fired; the
  code may reach the same behavior through a sibling method, leaving the stub unreached and the spec vacuous.
- A new helper's spec is backed by a call-site mutation: revert the caller to its old path; a still-green caller
  suite means the wiring is untested.
- A bats `[[ ]]` or `(( ))` that is not the test's last command ends in `|| false`: bash older than 4.1 (stock macOS
  `/bin/bash` 3.2) exempts both from errexit, so the check is inert. Mutants and new tests also run under bash ≥ 4.1.
- Every blocking wait in a test (FIFO/socket read, child `wait`, lock acquire) runs under a hard timeout — a portable
  `perl -e 'alarm N; exec @ARGV'` wrapper, since stock macOS lacks GNU `timeout` — with a fresh pipe per case and
  background writers killed and reaped in teardown, so a hang fails instead of stalling the suite. A bounded blocking
  command never runs under an EOF-waiting capture (bats `run`, `$(...)`): the alarm kills only the exec'd process, so
  output goes to a file and still-blocked readers are freed in the test.
- Interactive-prompt tests run through a terminal-emulating runner, not a bare pty relay (`pty.spawn`): it sets a
  window size, answers the tool's terminal queries, types each answer only when its prompt appears, and sends `\x04`
  after the last one, so pagers, query waits, and an unsignalled EOF cannot hang or misroute the answers.

## Noteworthy

- **Project config is always authoritative.** Defers to any active linter /
  formatter config; fills gaps only.
- **Part of the [`wk-workstyle`](../workstyle/README.md) family** — the [`wk-workstyle`](../workstyle/README.md) orchestrator runs
  the shared project-style-authority probe (Step 0) and routes to this skill
  based on the touched files / change type. This skill is also independently
  model-invocable on adjacent work.
- Complements [`wk-testing-skeleton`](../testing-skeleton/README.md): skeleton plans the tests, this skill gates
  the written suite (behavior over implementation, new-path coverage).
- Prefer `display: none` when screenshot capture must temporarily exclude an
  entire UI subtree; descendants can override an ancestor's
  `visibility: hidden`.
