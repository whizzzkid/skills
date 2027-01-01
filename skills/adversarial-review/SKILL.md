---
name: wk-adversarial-review
description: >-
  Adversarial review of the current branch before it merges; blocks until
  every finding clears. Runs exactly once per change, at the completion
  gate — plan fully executed, PR published and marked ready — so CI runs
  alongside it. Never per push, per commit, or per resolve cycle: every
  other caller reads the recorded verdict instead of dispatching.
argument-hint: '[optional: explicit base branch]'
allowed-tools:
  - "Bash(gh pr view:*)"
  - "Bash(gh pr diff:*)"
  - "Bash(gh pr list:*)"
  - "Bash(gh api repos:*)"
  - "Bash(gh api graphql:*)"
  - "Bash(git diff:*)"
  - "Bash(git log:*)"
  - "Bash(git status:*)"
  - "Bash(git merge-base:*)"
  - "Bash(git rev-parse:*)"
  - "Bash(git symbolic-ref:*)"
  - "Bash(git fetch:*)"
  - "Bash(grep:*)"
  - "Bash(rg:*)"
  - "Bash(awk:*)"
  - "Bash(sed:*)"
  - "Bash(find:*)"
  - Read
  - Grep
  - Glob
  - AskUserQuestion
  - Agent
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: "2027.01.01-001836"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Adversarial Review

## Non-Negotiable Contract

1. **Clear lineage.** Publishing is ungated; merging requires clear review lineage. Apply
   [`references/clearance-lineage.md`](references/clearance-lineage.md).
2. **No docs-only exemption.** Docs, specs, skills, executable instructions can carry logic errors, stale counts, or bad
   commands.
3. **One dispatch per change — completion gate owns it.** Every other caller reads
   `.review-playground/.{cleared,blocked}-{HEAD_SHA}.json`; missing means "not yet at the gate", never permission to
   run.
4. **One re-review only when lineage breaks; waiver is final.** A replacement design breaks lineage even if smaller
   or prompted by a finding. Review its delta once at completion, not before push. A waiver or fatigue signal stops
   dispatch for the rest of the session; never re-litigate it.
5. **Mechanical first.** Run all sweeps before LLM reasoning.
6. **Block before negotiate.** Blockers stop the caller. Downgrade severity only with explicit user confirmation.
7. **Reproduce before claim.** Runtime-behavior findings reproduced in `.review-playground/` or downgraded to
   `question`.
8. **Diff-anchored findings.** Commentable findings map to diff lines; outside-diff issues → file-level or verdict-body
   notes.
9. **Gate, not actor.** Do not push, edit the PR, or post review comments from this skill.
10. **Arch layer hands over, once.** Arch-bearing artifact or topology change in the diff (`wk-arch-review`'s trigger) →
    read its record, else dispatch it once and fold the findings; never re-derive topology critique here.
11. **Artifact over authority.** A container executing branch-controlled code receives a host-fetched least-privilege
    artifact, never an agent or credential used only to fetch it.

## Step 1: Resolve Context and Build Surface Map

Resolve the authoritative base dynamically; hardcoding `main` is forbidden. Requires: `gh` authenticated; base
resolvable via `gh pr view` or `git symbolic-ref refs/remotes/origin/HEAD`; write access to `.review-playground/`
(gitignored); runtime matrix installed via `mise` or equivalent when matrix checks run.

```bash
DEFAULT=$(git symbolic-ref refs/remotes/origin/HEAD --short 2>/dev/null | sed 's@^origin/@@')
PR_NUM=$(gh pr view --json number --jq .number 2>/dev/null || echo "")
if [ -n "$PR_NUM" ]; then
  BASE=$(gh pr view "$PR_NUM" --json baseRefName --jq .baseRefName)
else
  BASE="${DEFAULT:?Resolve the default branch first}"
fi
```

- **Stacked PR → review the whole stack once.** `BASE` is a parent layer and a lower layer's head has no clear record →
  run from the top layer with `BASE="$DEFAULT"`: one dispatch over the cumulative diff, never one per layer. Attribute
  each finding to the lowest layer whose own diff adds the line; Step 6 writes the verdict record for every layer head
  the diff covers. (Per-layer diffs miss cross-layer interactions and multiply dispatches; a top-only record leaves
  every lower layer's merge gate without one.)

Refuse uncommitted changes. Fetch the selected base and check history before building the map:

```bash
git fetch origin "$BASE" --quiet
git rev-parse --is-shallow-repository
```

- Complete history → set `MERGE_BASE=$(git merge-base HEAD "origin/$BASE")`. Stop on failure. Use
  `git diff "$MERGE_BASE" HEAD` with `--stat` and `--name-status`, plus `git log "origin/$BASE..HEAD" --oneline`.
- Shallow → use the host comparison for the selected base and HEAD, including files, commits and diff.
  Read pre-change files at its merge-base SHA, not the moving base tip. Pass this evidence to every reviewer;
  forbid local ancestry diffs. Unverified range or incomplete response → stop.

Per changed file capture: new/modified functions, methods, classes, signatures, CLI flags, env vars, public API entries;
new/modified tests and fixtures; removed lines, with refactors marked **net-new** vs **relocated**; touched docs, specs,
READMEs, in-code help strings, plugin manifests; diff kind (`feature`, `bugfix`, `refactor`, `docs`, `infra`).

## Step 2: Mechanical Sweep Catalog

Run every sweep unconditionally. Use first matching severity; escalate when a suggestion proves a HARD RULE violation.
Core sweeps (IDs 2.0–2.91): [`references/sweep-catalog.md`](references/sweep-catalog.md). Lower-frequency sweeps:
[`references/sweep-catalog-extended.md`](references/sweep-catalog-extended.md), applied under the same unconditional
rule when the trigger matches.

## Step 3: Fresh Adversarial Subagent

After sweeps, dispatch one fresh subagent without session context. Give it two briefs in order:

1. **Necessity first.** Pass the original request and Step 1 diff directly, withholding the PR rationale.
   Ask for the smallest viable design, estimated lines and what each extra part buys. If intent is missing, ask.
   Surface a viable simplification before line review; never clear on this pass alone.
2. Supply the PR title/body purpose. Verify excerpt boundaries; never transcribe hunks. Require adversarial,
   objective, naming-aware, diff-sensitive review with every stance in
[`references/subagent-stances.md`](references/subagent-stances.md) (coverage, narrate-why, refactor, relocation,
introduction-claim, runtime-behavior, absence-claim, intent, design-invariant, artifact-provenance,
auth-boundary, transaction-state, fail-safe-policy). `category:` values:
[`references/hunt-categories.md`](references/hunt-categories.md).

- **Check changed contracts.** If a catch-all argument hides required keywords, name and forward them explicitly.
  For updated messages, test the transition from posting to skipping: should the previous message remain,
  change or disappear? Check new text against existing output for duplication.

- **Can approval bypass the required review?** Trace every issuing path, including automatic approval. Compare the
  issuer's inputs and thresholds with the consumer's. Require evidence of completed review bound to that approval
  and revision; identity, revision and a pre-review status alone cannot distinguish a bypass.

- **One skeptic per blocker.** After the subagent returns, dispatch a fresh skeptic per `blocker` that tries to refute
  it with a reproduction (Contract 7); refuted → `question`. (Skeptics downgraded an over-severe blocker and surfaced
  framework side effects and mutation survivors that request specs miss.)

- **Brief only verified environment facts.** Prove every claim about the reviewer's environment (installed versions,
  present sources, fixtures, services) with a command before dispatch (`ls <dir> | command grep <names>`); state the
  fetch command for anything missing. (A false "already installed" sends reviewers hunting for sources and burns time.)

- **Brief shared stateful resources as off-limits.** Name every resource the checkout shares with other checkouts or
  sessions (DB server, containers, caches, queues) and forbid destructive commands on it (drop, reset, purge, truncate,
  prune). A schema/data command needs a per-review database whose name is first proven from the env's resolved config;
  an override the env ignores (hardcoded name) hits the shared one. ("Read-only on the checkout" never covers a shared
  server: a reviewer's drop wiped another worktree's test database.)

- **Connection/session lifecycle → trace transaction state, fix sketches included.** A diff that disconnects, resets,
  reconnects, or swaps a connection or session — or a fix sketch this review proposes that does — must have the
  subagent trace every open-transaction and savepoint state on it, and which caller owns the connection at that moment.
  (A framework disconnect resets transaction state, silently discarding work a rescuing savepoint still believes
  pending; happy-path recovery proves nothing about it.)

- **Fail-safe / default-on-error policy → probe it past its entry point.** A diff promising a safe outcome when a
  dependency fails (fail-open, fail-closed, "unreadable reads as off") must have the subagent check each policy on:
  1. **Raise path:** the dependency raising, not only returning failure — hold the call site to
     `wk-workstyle-error-handling`'s fail-open call-site rescue rule; do not restate it here.
  2. **Repeated call:** a memoized/cached result caches failure as deliberately as success; success-only memoization
     re-runs the failure and re-reports it on every read.
  3. **Later call site:** every later check in the same unit of work (job, request) inherits the earlier decision, not
     a fresh default; a mid-job "unreadable → off" drops work the start check admitted.
  4. **Noise filter:** a trace/log/poll filter keeps errored items; dropping them hides a failing dependency's only
     signal.

  (A review that checked each policy only at its entry point cleared a design a bot then broke on three of these.)

## Step 4: Findings Format and Severity
```
severity:   blocker | suggestion | question
file:       path
line:       N (must exist in the diff's commentable set)
category:   one of the hunt categories
finding:    one sentence
rationale:  1-3 sentences, citing exact diff lines
fix-sketch: concrete code or command, not narrative
```

`blocker`: correctness, security, data loss, HARD RULE violations. `suggestion`: naming/style/readability unless tied to
a hard rule. `question`: genuine uncertainty. Omit hedging, filler, praise, diff restatement.

- **Important: new credential access by third-party code is a `blocker`.** Judge what the code can reach, not the
  comment. Require isolation or remove the access path; clearing one variable alone is not proof.
  - Require a CI probe through the real launcher: a harmless marker visible to the control must be inaccessible
    to the isolated process. Never test with live credentials.
  - Require CI tests for every hand-run security check in the same fix, including valid and tampered downloads
    when verifying integrity.

- **Perf / request-count / latency finding → sequence it before raising or deferring it.** Write the request/render
  sequence for current code and for the fix, mark each "wasted" request completed or aborted, and measure (network log)
  — else label it `question`, never a follow-up ticket. Check each follow-up acceptance criterion is reachable. (An
  early-aborted request is often already the cheapest path; the inferred fix doubled requests.)

## Step 5: Playground Validation

- Create `.review-playground/` only if needed (never commit a `.gitignore` entry for it); confine writes there; Step 3's
  shared-resource ban binds your own runs too. One script per runtime-behavior finding; drive each with the production
  runtime.
  - `git check-ignore -q .review-playground` fails → append `.review-playground/` to
    `$(git rev-parse --git-path info/exclude)` (local, uncommitted, shared by every worktree). (Unignored, it shows as
    untracked and reads as uncommitted work on re-invoke.)
- **Important — scope every local run to the changed examples; never a suite or a whole spec directory.** CI owns suite
  pass/fail (a green local run adds nothing; a red one is usually environmental, not a PR defect). Name the changed
  method's spec file and filter to it (`<runner> <spec-file> -e '<changed method>'`). Spend local effort driving the
  change's failure paths (timeouts, exhausted retries, malformed/partial responses, degraded deps, non-zero exits).
- Mutation-test each new test within the same changed-example scope (a full directory per mutant multiplies cost).
  - Run a passing no-op control with the same filter. Verify the intended examples actually run in both arms;
    zero or mismatched selections invalidate the comparison. Fix the harness before judging the test.
  - Flip a conditional, hardcode a return, swap args, remove an assertion, or revert a new call site to its old path.
  - Green under broad exception handling → trace the changed path to completion and check rescue logs.
    Swallowed exception → rerun an equivalent non-crashing mutant. Unproven completion → inconclusive.
    Only a confirmed survivor suggests a fake test or untested wiring.
  - Matcher/filter comparing field X → confirm the test fixtures set X to a production-realistic non-zero value; a
    helper's zero default lets a `spec.X == f.X` mutant survive (empty equals empty). Report the fixture gap.
  - Guard test (golden, snapshot, drift/regen check) killing a mutant → obey its failure message literally (paste its
    printed output, run its named regen, edit only the expected side), re-run; green without the guarded step (version
    bump, migration) → bypass `blocker`. (A consistency check proves agreement, never that the transition happened.)
- **HARD RULE — restore every mutant from a pre-mutation copy, never through VCS.** Copy the file into
  `.review-playground/` before mutating; restore on the host from that copy and `cmp` it before the next cycle. (VCS
  restore assumes a clean tree and a reachable git dir: on the host it discards uncommitted work; in a container a
  worktree's `.git` file points at an unmounted host path, git exits 128, and the mutant stays in the file.)
- App cannot boot → standalone playground: fetch pinned upstream source, replicate method signatures, cite SHA/tag:

  ```bash
  gh api "repos/{owner}/{repo}/contents/{path}?ref={tag-or-sha}" --jq '.content' | base64 -d
  ```

- Runtime matrix: run every interpreter the diff exercises, not whatever is first on `PATH`. Specialized shapes
  (producer→consumer layout, cluster promotion/dedup, interface contract change, allowlist/privilege target contract,
  cross-step file persistence) or an all-docs/prose/fixture diff: apply the matching block. Both (incl. per-language
  version sources): [`references/playground-specialized-checks.md`](references/playground-specialized-checks.md).

## Step 6: Verdict and Records

Deduplicate by `(file, line, category)`. Report one design finding per shared cause, retaining all affected sites,
blockers and evidence. Return one verdict.
- **Clear:** zero blockers and zero unverified high-confidence runtime claims. Print commit range, HEAD SHA, and counts.
  Write `.review-playground/.cleared-{HEAD_SHA}.json` with SHA, base, timestamp, verdict, counts, and finding
  fingerprints.
- **Blocked:** print every blocker and write `.review-playground/.blocked-{HEAD_SHA}.json` with the same metadata plus
  each finding's fingerprint, reproducer, and fix sketch. Caller fixes and re-invokes.
- **Suggestions only:** state cost versus risk, including why a fix may not be worthwhile. Offer A/B/C:
  fix all in-line, clear with TODO, or defer to tracked work. Auto mode defaults to A for all fixes <10 lines each,
  else B.
- **Second opinion (2.0):** If the tool fails before returning a review, record `not run` and the error in each
  verdict record and the hand-off. Keep clearance blocked until a clean run; a failed launch is not zero findings.
- **Stack review (Step 1):** write each record once per covered layer head, not only for the top.

Bot reviewers (`*[bot]`) present → also: bots retract and repost replacement threads post-push, so re-fetch after push
and match by `(path, line, body_excerpt)`, not REST comment ID; emit `session_resolved_classes` keyed by
`(path_prefix, concern_class)` so callers skip bot echoes; bot flip-flop (re-flagging a line it earlier made you change)
= self-contradiction → dismiss citing the invariant, never oscillate.

## Step 7: Fix Loop and Hand Back

On blocked verdict, offer the scope off-ramp first: when a blocker's remedy is a nontrivial new mechanism/feature or
design change (not a contained fix), offer *narrow/revert the triggering change + defer the deeper fix to a follow-up
PR* alongside fix-inline — prefer it when the blocker sits in complexity this PR introduced (removing that code often
beats adding more to make it correct). Then:

1. Caller fixes each blocker via `wk-commit` (one atomic commit per fix). Stack → fix on the finding's attributed layer
   (Step 1), bottom-up, then propagate upward per `wk-pr`'s stacking rules; never hand-rebase a pushed layer.
2. **Important:** Fix all structurally similar defects in the same round.
   - Value, message or constant reporting → grep the whole changed file; fix each match or justify divergence.
   - Partial write failure → grep the full diff for every loop that writes per item. Simulate a failed
     middle write in each. Do later items run? If not, what retries them? Catching outside the loop skips the rest.
3. Re-invoke: delta maps only to recorded findings → validate those findings, skip full sweeps and subagent; all fixed →
   write current-HEAD clear record. Unmatched new work → run one delta-scoped review per Contract 4.
4. Loop targeted validation until clear, max 3 cycles. After 3 cycles, stop; recurrence means diagnosis or design is
   wrong.

PR-body-only blocker (sweep 2.8/2.10 body drift, no code change) → fix via `gh pr edit`, no new commit; re-verify
against the same HEAD SHA. The `.cleared-{HEAD_SHA}.json` stays valid (code unchanged); a no-op commit pollutes history.
Do not autosquash post-rebase artifact fixes mid-chain — commit standalone, then apply the lineage rule. Print the
verdict line to the caller (Contract 9: gate, not actor).

## Post-Completion

Invoke `wk-learn adversarial-review`.
