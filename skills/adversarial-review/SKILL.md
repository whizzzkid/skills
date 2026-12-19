---
name: wk-adversarial-review
description: >-
  Single pre-merge adversarial review gate: mechanical sweeps, fresh
  zero-context adversarial subagent, per-blocker skeptic refutation,
  playground reproduction, mutation testing, and SHA-cached clearance records.
argument-hint: '[optional: explicit base branch]'
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-sol
---

# Adversarial Review

Single pre-merge adversarial gate: deterministic sweeps, fresh zero-context adversarial subagent, per-blocker skeptic
refutation, playground reproduction, and mutation testing.

## Non-Negotiable Contract

1. **Clear lineage.** Publishing (`gh pr create`, push, `gh pr ready`) is ungated; merging requires clear review
   lineage. Tree-identical rewrites and finding-response commits carry clearance forward; unmatched new work gets one
   delta review.
2. **Once per change — completion gate owns dispatch.** Cache verdicts in
   `.review-playground/.{cleared,blocked}-{HEAD_SHA}.json`; other skills read the cache rather than dispatching.
3. **Waiver is final.** A user waiver or fatigue signal halts dispatch for the session; never re-litigate.
4. **No docs-only exemption.** Docs, specs, skills, and scripts can carry broken commands, stale counts, or logic bugs.
5. **Mechanical first.** Run deterministic sweeps before LLM reasoning.
6. **Reproduce before claim.** Reproduce runtime findings in `.review-playground/` or downgrade to `question`.
7. **Gate, not actor.** Never push, edit PRs, or post GitHub comments from this skill.
8. **Diff-anchored findings.** Map inline findings to diff lines; place outside-diff concerns in the verdict body.
9. **Arch layer hands over once.** On `wk-arch-review` triggers, consume `.arch-cleared-{SHA}.json` or dispatch once.

## Step 1: Resolve Context & Surface Map

Refuse to run on uncommitted changes. Resolve base dynamically (never hardcode `main`):

```bash
DEFAULT=$(git symbolic-ref refs/remotes/origin/HEAD --short 2>/dev/null | sed 's@^origin/@@')
DEFAULT=${DEFAULT:-main}
PR_NUM=$(gh pr view --json number --jq .number 2>/dev/null || echo "")
BASE=$([ -n "$PR_NUM" ] && gh pr view "$PR_NUM" --json baseRefName --jq .baseRefName || echo "$DEFAULT")
git fetch origin "$BASE" --quiet
MERGE_BASE=$(git merge-base HEAD "origin/$BASE")
```

- **Stacked PR cumulative review:** if `$BASE` is a parent PR and any lower layer lacks clearance, run once from the
  top layer with `BASE="$DEFAULT"`. Attribute each finding to the lowest layer adding that line; Step 6 writes the
  verdict record for every covered layer head.
- Map `git diff "$BASE...HEAD" --stat`, `--name-status`, and `git log "$BASE..HEAD" --oneline`: changed public APIs,
  flags, env vars, tests, removed lines (net-new vs relocated), and diff kind.

## Step 2: Mechanical Sweeps

Run across `$BASE...HEAD` before launching any subagent:

- Secrets, tokens, hardcoded user-land paths, debug/TODO leftovers.
- Silent error swallowing, missing sad-path tests, broken doc/script commands or links.
- PR-body drift against actual diff; stale counts, versions, or cross-references.

## Step 3: Fresh Adversarial Subagent & Skeptics

1. **Dispatch a fresh zero-context subagent** with raw `git diff "$BASE...HEAD"` (never hand-transcribed) + PR purpose.
   Brief only command-verified env facts; forbid destructive commands on shared stateful resources.
2. **Required probes:** logic, boundary, security, auth-boundary, data-loss, concurrency, refactor regressions, plus:
   - **Connection/session lifecycle:** trace open-transaction and savepoint state (and connection owner) whenever the
     diff or a fix sketch disconnects, resets, reconnects, or swaps a connection/session.
   - **Fail-safe / default-on-error policies — probe past the entry point:**
     1. *Raise path:* dependency raising, not only returning error (`wk-workstyle` fail-open rescue).
     2. *Repeated call:* memoization caches failure deliberately rather than re-running/re-reporting on every read.
     3. *Later call sites:* downstream checks in the same request/job inherit the earlier decision.
     4. *Noise filters:* trace/log/poll filters keep errored items visible.
3. **Fresh skeptic per `blocker`:** dispatch an independent skeptic to try refuting each `blocker` with a reproduction;
   refuted → `question`.

## Step 4: Findings Format

```text
severity:   blocker | suggestion | question
file:       path | line: N (commentable diff line)
category:   correctness | security | data-loss | concurrency | error-handling | tests | docs | drift
finding:    one sentence
rationale:  1-3 sentences citing exact diff lines
fix-sketch: concrete code or command
```

Perf/request-count findings require a sequenced request comparison + measurement; unmeasured claims stay `question`.

## Step 5: Playground Validation & Mutation Testing

1. **Git-exclude `.review-playground/` locally** (never commit to `.gitignore`):
   ```bash
   git check-ignore -q .review-playground || echo '.review-playground/' >> "$(git rev-parse --git-path info/exclude)"
   ```
2. **Reproduce runtime findings** in `.review-playground/` with the real runtime (or pinned standalone script if the
   app cannot boot); unreproducible → `question`.
3. **Scope local runs to changed examples** (`<runner> <spec-file> -e '<changed method>'`), never a full suite or whole
   spec directory; exercise failure paths (timeouts, retries, malformed inputs, non-zero exits).
4. **Mutation-test every new test** (scoped to changed examples): flip conditional, hardcode return, swap args, drop
   assertion, revert call site → green = fake test. Verify matcher/filter fixtures use non-zero values and guard tests
   cannot pass without the guarded step.
   - **HARD RULE — restore every mutant from a pre-mutation file copy, never through VCS.** Copy each file into
     `.review-playground/` first; restore from that copy and verify with `cmp` before the next cycle.

## Step 6: Verdict & SHA Cache Records

Deduplicate by `(file, line, category)`:

- **Clear:** zero blockers + zero unverified high-confidence runtime claims → write
  `.review-playground/.cleared-{HEAD_SHA}.json` (SHA, base, timestamp, verdict, counts, fingerprints).
- **Blocked:** print blockers + write `.review-playground/.blocked-{HEAD_SHA}.json` (with reproducers + fix sketches).
- **Suggestions only:** offer `(A)` fix inline, `(B)` clear with TODO, or `(C)` defer.
- **Stacked PRs:** write the verdict record for every covered layer head.

## Step 7: Fix Loop & Hand Back (Max 3 Cycles)

1. **Scope off-ramp first** on `blocked`: when a fix needs a nontrivial new mechanism/design change, offer
   *narrow/revert triggering complexity + follow-up PR* alongside inline fix.
2. Caller fixes blockers via atomic `wk-commit` commits (bottom-up on stacks via `wk-pr` stacking rules) and **fixes
   every structurally-parallel sibling in the same round**.
3. Delta re-invoke: changes mapped strictly to recorded findings → re-validate only those findings and write new
   `.cleared-{HEAD_SHA}.json`; unmatched work → one delta review.
4. PR-body-only blocker → `gh pr edit` (no commit; `.cleared-{HEAD_SHA}.json` stays valid).
5. **Max 3 cycles** — stop on recurrence; diagnosis or design needs user input.
