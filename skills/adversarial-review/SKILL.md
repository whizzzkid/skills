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
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-sol
---

# Adversarial Review

Single pre-merge adversarial gate: deterministic sweeps, fresh zero-context adversarial subagent, per-blocker skeptic
refutation, playground reproduction, and mutation testing.

## Non-Negotiable Contract

1. **Clear lineage.** Publishing (`gh pr create`, push, `gh pr ready`) is ungated; merging requires clear review
   lineage. Tree-identical rewrites (`git diff --quiet <reviewed-sha> HEAD`) and finding-response commits carry
   clearance forward; unmatched new work gets one delta review.
   - **Delta-base resolution on rebase:** if `git merge-base --is-ancestor <reviewed-sha> HEAD` succeeds, delta base =
     `<reviewed-sha>`. If it fails (rebase/force-push), never diff from `<reviewed-sha>` — map the last reviewed PR
     commit to its rebased copy in `git log --no-merges <base>..HEAD` via `git patch-id --stable` first (subject line
     fallback); no match → treat whole PR (`<base>...HEAD`) as unmatched.
2. **Once per change — completion gate owns dispatch.** Cache verdicts in
   `.review-playground/.{cleared,blocked}-{HEAD_SHA}.json`; other skills read the cache rather than dispatching.
3. **Waiver is final.** A user waiver or fatigue signal halts dispatch for the session; never re-litigate.
4. **No docs-only exemption.** Docs, specs, skills, and scripts can carry broken commands, stale counts, or logic bugs.
5. **Mechanical first.** Run deterministic sweeps before LLM reasoning.
6. **Block before negotiate.** Blockers stop the caller; downgrade severity only with explicit user confirmation.
7. **Reproduce before claim.** Reproduce runtime findings in `.review-playground/` or downgrade to `question`.
8. **Diff-anchored findings.** Map inline findings to diff lines; place outside-diff concerns in the verdict body.
9. **Gate, not actor.** Never push, edit PRs, or post GitHub comments from this skill.
10. **Arch layer hands over once.** On `wk-arch-review` triggers, consume `.arch-cleared-{SHA}.json` or dispatch once.
11. **Artifact over authority.** A container executing branch-controlled code receives a host-fetched least-privilege
    artifact, never an agent or credential used only to fetch it.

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

Run every sweep unconditionally across `$BASE...HEAD` before launching any subagent. Use the first matching severity;
**escalate whenever a suggestion proves a HARD RULE violation**:

- Secrets, tokens, hardcoded user-land paths, debug/TODO leftovers.
- Silent error swallowing, missing sad-path tests, broken doc/script commands or links.
- PR-body drift against actual diff; stale counts, versions, or cross-references.

## Step 3: Fresh Adversarial Subagent & Skeptics

1. **Dispatch a fresh zero-context subagent** with raw `git diff "$BASE...HEAD"` (never hand-transcribed) + PR purpose.
   Brief only command-verified env facts (`ls <dir> | command grep <names>`) and state fetch commands for anything
   missing.
2. **Required stances (brief all 13):** `coverage`, `narrate-why`, `refactor`, `relocation`, `introduction-claim`,
   `runtime-behavior`, `absence-claim`, `intent`, `design-invariant`, `artifact-provenance`, `auth-boundary`,
   `transaction-state`, `fail-safe-policy`.
3. **Shared-resource guard (binds subagent and own playground runs):** name every resource shared with other checkouts
   or sessions (DB server, containers, caches, queues) and forbid destructive commands (`drop`, `reset`, `purge`,
   `truncate`, `prune`). Schema/data commands require a per-review DB whose name is proven from resolved config (an
   ignored env override hits the shared DB).
4. **Required deep probes:**
   - **Connection/session lifecycle:** trace open-transaction and savepoint state (and connection owner) whenever the
     diff or a fix sketch disconnects, resets, reconnects, or swaps a connection/session.
   - **Fail-safe / default-on-error policies — probe past the entry point:**
     1. *Raise path:* dependency raising, not only returning error (`wk-workstyle` fail-open rescue).
     2. *Repeated call:* memoization caches failure deliberately rather than re-running/re-reporting on every read.
     3. *Later call sites:* downstream checks in the same request/job inherit the earlier decision.
     4. *Noise filters:* trace/log/poll filters keep errored items visible.
5. **Fresh skeptic per `blocker`:** dispatch an independent skeptic to try refuting each `blocker` with a reproduction;
   refuted → `question`.

## Step 4: Findings Format & Severity

```text
severity:   blocker | suggestion | question
file:       path | line: N (commentable diff line)
category:   correctness | security | data-loss | concurrency | error-handling | tests | docs | drift
finding:    one sentence
rationale:  1-3 sentences citing exact diff lines
fix-sketch: concrete code or command
```

- **Severity definitions:** `blocker` = correctness, security, data loss, HARD RULE violations; `suggestion` =
  naming/style/readability unless tied to a hard rule; `question` = genuine uncertainty. Omit hedging, filler, praise,
  and diff restatement.
- **Perf / request-count / latency findings:** write the request/render sequence for current code and for the fix, mark
  each "wasted" request completed or aborted, and measure (network log) — else label `question`, never a follow-up
  ticket. Verify every follow-up acceptance criterion is reachable.

## Step 5: Playground Validation & Mutation Testing

1. **Git-exclude `.review-playground/` locally** (never commit to `.gitignore`):
   ```bash
   git check-ignore -q .review-playground || echo '.review-playground/' >> "$(git rev-parse --git-path info/exclude)"
   ```
2. **Reproduce runtime findings** in `.review-playground/` with the real runtime (obeying Step 3's shared-resource
   guard); unreproducible → `question`.
   - **Standalone playground (app cannot boot):** fetch pinned upstream source, replicate method signatures, cite
     SHA/tag:
     ```bash
     gh api "repos/{owner}/{repo}/contents/{path}?ref={tag-or-sha}" --jq '.content' | base64 -d
     ```
   - **Runtime matrix:** run every interpreter the diff exercises, not just whatever is first on `PATH`.
3. **Scope local runs to changed examples** (`<runner> <spec-file> -e '<changed method>'`), never a full suite or whole
   spec directory; exercise failure paths (timeouts, retries, malformed inputs, non-zero exits).
4. **Mutation-test every new test** (scoped to changed examples): flip conditional, hardcode return, swap args, drop
   assertion, revert call site → green = fake test.
   - Verify matcher/filter fixtures use non-zero values (avoid zero-equals-zero survivors).
   - **Guard-test bypass probe:** when a guard/golden/snapshot/drift/regen test kills a mutant, obey its failure message
     literally (paste output, run named regen, edit only expected side) and re-run; green without the guarded step
     (version bump, migration) → bypass `blocker`.
   - **HARD RULE — restore every mutant from a pre-mutation file copy, never through VCS.** Copy each file into
     `.review-playground/` first; restore from that copy and verify with `cmp` before the next cycle.

## Step 6: Verdict, Bot Handling & SHA Cache Records

Deduplicate by `(file, line, category)`:

- **Clear:** zero blockers + zero unverified high-confidence runtime claims → print commit range, HEAD SHA, and counts;
  write `.review-playground/.cleared-{HEAD_SHA}.json` (SHA, base, timestamp, verdict, counts, fingerprints).
- **Blocked:** print blockers + write `.review-playground/.blocked-{HEAD_SHA}.json` (with reproducers + fix sketches).
- **Suggestions only:** offer `(A)` fix inline, `(B)` clear with TODO, or `(C)` defer. **Auto-mode default:** `A` when
  every fix-sketch is `<10` lines, else `B`.
- **Stacked PRs:** write the verdict record for every covered layer head.
- **Bot reviewers (`*[bot]`):** re-fetch post-push and match retracted/reposted threads by `(path, line, body_excerpt)`
  (never REST comment ID); emit `session_resolved_classes` keyed by `(path_prefix, concern_class)` so callers skip bot
  echoes; **bot flip-flop** (re-flagging a line it earlier made you change) = self-contradiction → dismiss citing the
  invariant, never oscillate.

## Step 7: Fix Loop & Hand Back (Max 3 Cycles)

1. **Scope off-ramp first** on `blocked`: when a fix needs a nontrivial new mechanism/design change, offer
   *narrow/revert triggering complexity + follow-up PR* alongside inline fix.
2. Caller fixes blockers via atomic `wk-commit` commits (bottom-up on stacks via `wk-pr` stacking rules — **never
   hand-rebase a pushed layer**). **Fix every structurally-parallel sibling in the same round;** for a
   value/message/constant-reporting defect, grep the entire changed file for every site of the same shape and fix each
   unless divergence is justified.
3. **No autosquash post-rebase:** do not autosquash post-rebase artifact fixes mid-chain — commit standalone, then apply
   the lineage rule.
4. Delta re-invoke: changes mapped strictly to recorded findings → re-validate only those findings and write new
   `.cleared-{HEAD_SHA}.json`; unmatched work → one delta review.
5. PR-body-only blocker → `gh pr edit` (no commit; `.cleared-{HEAD_SHA}.json` stays valid).
6. **Max 3 cycles** — stop on recurrence; diagnosis or design needs user input. Print verdict line to caller.
