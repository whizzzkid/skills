---
name: wk-workflow
description: >-
  Master workflow for development tasks. Activates whenever the agent begins
  planning, implementing, or executing any coding task — feature work, bug
  fixes, refactors, or infrastructure changes. Prescribes incremental commits,
  testing strategy, adversarial code review, PR lifecycle, documentation, and
  mandatory session retro, plus upstream OSS etiquette (contribution guides,
  issue find-or-create, docs and website sync). Supersedes and extends the
  global CLAUDE.md workflow.
model-invocable: true
user-invocable: false
model: opus
effort: medium
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2026.12.23-083317"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Workflow

Phases run ascending; review gate = Phase 5.5 (post-publish; no Phase 4).

## Mandatory Activation

Fire on EVERY task producing code changes, a commit, push, PR, or CI build — no opt-out, no "too small" exemption.
Resumed session → re-invoke before writing. A planning discussion is NOT a substitute — invoke before the first
Edit/Write/Bash.

**HARD RULE — VERY-HIGH-PRIORITY: live learning capture.** Invoke [`wk-learn`](../learn/README.md) immediately on
correction (including questions challenging size), scope redirect, user-supplied fix (even implicit remediation),
self-caught error (verifier refuting your claim, negative control staying green, any "I was wrong about X" — even mid
fix loop; every repair of your own output: corrected PR body, replaced watcher, fallback after an API error), or a
tool/environment/API failure needing a workaround (a caught error, not routine progress; any refused or 4xx call that
changes the next command counts, even when a skill documents the fallback) — in the response that catches it, before
continuing or ending it. Invoke after every skill run; never ask or offer. Phase 8 retro only
verifies live capture.

### Autonomy Rules

Execute without asking at each step. First match wins:

1. Ambiguous plan / third CI failure / user-owned design / explicit pause / destructive action → stop, ask.
   **Important:** name any pending user approval and wait before starting dependent work.
2. Skill-owned event (commit, PR, docs, merge, retro) → invoke the skill, never raw `git commit`/`gh pr merge`/ad-hoc
   planning. **HARD RULE — outbound writes too:** before any comment, reply, reaction, or message (GitHub, Jira, Slack,
   docs), invoke its owner (`wk-gh`, `wk-jira`, `wk-slack`) plus `wk-tone` that turn — even mid-step in an active
   parent skill (a parent's "post a comment" step loads nothing; a host attribution reminder is not the footer).
3. CI fails or review blocks → automatic fix loop, up to 3 attempts.
4. Terminal directive as a question ("merge?", "push?") → query state, act now; never wait/poll.
5. Defect diagnosed / analysis done, owning file known → edit it now; never re-state tradeoffs. A turn with no new
   facts ends in a write.
6. Feedback mid-action → recheck authorization before continuing. Apply clarified restrictions to the named
   actor and action; runtime side effects and publishing are separate. Finish only still-authorized work.

- A mandated PR lifecycle authorizes push + PR creation; ask only if publishing is optional.
- **Execution bans read broadly:** "don't run {tool}" covers all heavy local ops; check changed files only.
- **Important — never ask what your inputs answer** — search plan, merged PRs, tracked config first. Before a choice
  question, re-read each linked doc for that decision's rule (not only the shape you fetched it for) and check the data
  it names (status flags, membership); propose the answer. **Linked artifact first:** prompt references a URL/PR →
  fetch it before parallel research.
- **Curiosity ≠ commission:** clarifying question after the goal is met → answer, stop; no unasked new proposal.
- **Verify mechanism before offering options** — read Y's interface before claiming "accomplish X via Y"; same for
  comments on an external tool's behavior ([how](references/verify-cli-flags.md#tool-behavior-claims)).
- **Read before asserting a gap** — grep the artifact (yours included) that turn and quote the line, else label it
  unverified. (Session memory of what you wrote is not the file.)
- **Announce-and-invoke same turn:** a skill counts only if its `Skill` call is in the response. Presence + routing:
  [`skill-reference`](references/skill-reference.md).

**HARD RULE — needs shell? then no worktree isolation.** `isolation: "worktree"` blocks Bash, Grep, Glob —
Read/Edit/Write only, with no runtime error. Decide at dispatch: tests, lint, build, commit, push, PR → skip
isolation, or the coordinator runs those shell ops on worktree paths after agents finish.

**Continuity:** the Phase 1 plan is the session contract: enumerate every deliverable before acting. Interrupted →
update plan, re-state top item, resume earliest incomplete.

- **Important — diff the plan at every batch boundary, not only at the end.** List done vs remaining against the
  original plan; start the next item without asking when the originating directive ("fix all") covers it. A
  sub-agent's "targets met" is not plan completion.
- Item not being done → defer it explicitly, with a reason, same message; never drop it silently. A mid-work gap that
  defeats the ticket's stated outcome is in scope — fix it or ask, never self-defer.

## Phase 1: Plan

Record the original request and expected hand-written lines changed (added + deleted) in the plan. Before each
push, compare the cumulative task diff with that estimate. At ~3×, pause and ask before proceeding. In every
PR update report net lines separately for code, tests and docs.

**HARD RULE:** invoke `wk-plan` before any planning: `Skill(wk-plan, args="<task from session context>")`.

- **Ticket key in context (`[A-Z][A-Z0-9]+-\d+`) → `Skill(wk-jira)` claim first, then `wk-plan`;** re-check live
  ticket status at every PR create/ready/merge. (The claim rule lives in `wk-jira`, otherwise never loaded.)
- Plan supplied → validate only (references resolve, order valid), then Phase 2. Optional sibling-repo work is opt-in:
  confirm before touching another repo.
- Complex task → `advisor` server tool: [`advisor-tool`](references/advisor-tool.md).

**HARD RULE — wait for plan approval before first Edit/Write/Bash write-action (incl. fetching/reading *for* a build).**
No size exemption ("too small"/"obviously right" both violate). Present → approve → execute; a user-supplied plan is
approved.

## Phase 2: Implement

**HARD RULE — branch pre-flight before first edit.** `git rev-parse --abbrev-ref HEAD` must match the intended base
before any Edit/Write. Linked worktree → resolve paths under `git rev-parse --show-toplevel`. Then check content, not
just name: after a fetch, `git log --oneline origin/<base>..HEAD` (base = default unless the plan stacks) must list
only this task's commits; any other → stacked on unmerged work → ask stack vs rebase onto `origin/<base>` before
editing. (A name check passes on a branch cut from a feature branch; edits then anchor to text that never merged.)
Rebase/cherry-pick conflict → `git log --oneline -5`; base ≠ worktree parent → stop, never force through.

- **Important — probe repo convention before creating any branch, not at PR time.** The current task branch is
  authoritative. On the (dynamically resolved) default branch → gather PR-gated evidence: branch protection,
  `CODEOWNERS`, feature-branch merges in `git log --first-parent -10 origin/<default>`. User's direct non-merge commits,
  no protection → commit to default. Branch only on PR-gated evidence, detached HEAD, unrelated dirty work, or request.
- **HARD RULE — upstream OSS pre-flight before first edit.** Public repo owned by someone other than the user or
  `$GITHUB_ORG` (`gh repo view --json visibility,owner`) → read every contributor-facing guide first (`CONTRIBUTING*`,
  templates, AI policy; full list in Details); record and follow each obligation (issue-first, DCO `Signed-off-by:`,
  commit format, changelog, test/lint, docs build) — the project's rule wins over a wk-* default. Search issues and
  PRs (`--state all`) before any work; duplicate or in-flight PR → stop and ask.
  Details: [`oss-upstream-contribution`](references/2026-10-23_oss-upstream-contribution.md).
- **Low noise upstream** per Details' low-noise rules; never put internal names, tickets, data, or URLs in public
  text.
- **Pre-patch routing:** `.md` → [`wk-markdown`](../markdown/README.md); Mermaid → [`wk-mermaid`](../mermaid/README.md);
  arch-bearing → [`wk-arch-review`](../arch-review/README.md) detector, then draft-complete gate.
- **Scope each phase PR to that phase's stated deliverable.** Multi-phase spec/plan → build only what the current
  phase needs; scaffolding, jobs, schema fields, config keys, or columns only a later phase uses wait for it. (Pre-built
  later-phase code inflates review and locks in unvalidated design.)
- **Important: try removal or simplification before adding code.** Try narrowing a claim before building proof.
  Shared integrations → grep 2–3 sibling repos first within authorized scope.
- **HARD RULE — weigh every addition against the user's stated goal, not its local edge case.**
  - New prompt, flag, or config key → grep its reader in the same change before committing; none → delete it.
  - Prefer the tool's native commands; a wrapper subcommand must save real keystrokes, stay a few lines, and pass
    everything else through.
  - User's process choice forces a workaround → say "this is X done by hand; X is simpler" before automating it.
  - A non-interactive or headless run never overwrites a stored machine fact; it keeps the stored value.
  - (Each addition looked justified alone; together they left the user unable to operate their own setup.)
- Step by step; after each: (1) tests, (2) `wk-workstyle`, (3) `wk-docs` for affected docs, (4) `wk-commit`. Never
  batch steps, defer docs, or skip tests between commits. Print before/after SHAs on branch-rewriting ops.
- **HARD RULE — never commit while a parallel agent may hold a mutated file.** Agents possibly live → confirm every
  agent finished, then `git diff` each production file against the intended change; an unexplained hunk blocks the
  commit. Mutation-testing agents mutate copies, or only files no other agent loads. (Agents share the working tree; a
  temporary mutant is indistinguishable from a real edit.)
- **Cross-cutting changes** (normalization, renames, schema): grep all sites → implement all → commit → one adversarial
  review → ≤1 follow-up.
- **Artifact sync:** structural change → [sync artifacts](references/doc-sync-mechanics.md), same commit. External
  failure → [reproduce before fixing](references/external-call-reproduction.md).
- **HARD RULE — a race/ordering bug goes red against unfixed code before the first fix edit.** Reproduce first; green →
  premise refuted: read the framework path that should produce it, then ask before any edit. (A fix for a race the
  framework prevents passes every test while its negative control stays green.)

Edit-scope pre-flights: enumerate every affected site; fix all in one pass before tests:
[`edit-scope-preflights`](references/edit-scope-preflights.md).

- **A new step inherits only the guards that ran before it.** Step consumes an input → walk entrypoint → new call,
  listing the validations run by that line; every bound or format assumption in code or comments cites one, else guard
  locally plus a sad-path test whose malformed input passes the earlier, weaker checks. (A bound taken from the
  validated shape breaks when that validation runs later.)
- **HARD RULE — coupled edits land all-or-nothing.** An edit another edit depends on (a reference and its file, a call
  and its definition, two injections that only work together) → name the coupling invariant, check every precondition
  (each anchor, target, file) before applying any edit, fail loudly on a miss; one sad-path test per absent
  precondition before committing. An edit helper silently skipping a missing anchor needs an explicit guard.
  (Independent halves reproduce the bug, or wire nothing, on a target missing one anchor.)

Code standards:

- **Version pins** exact (no `latest`/`^`/`~`); **regexes** use named captures; **Bash:** absolute paths, no `cd`.
  Pin files and more: [`code-standards-extended`](references/code-standards-extended.md).
- **Very important — one command per Bash call.** Never chain with `&&`, `||`, or `;`; independent → parallel,
  dependent → sequential calls (chains defeat per-command review; classifiers block what they cannot decompose).
  Pre-send: split any such call — stage, commit, push are three calls; an edit and its verify grep are two. Surface
  denials; never silently restructure.
- **CLI flags:** [`verify-cli-flags`](references/verify-cli-flags.md). **Platform-API traps:**
  [`platform-api-traps`](references/platform-api-traps.md).
- **HARD RULE — reuse existing config/secret resolution; never invent parallel overrides.** User names a convention →
  adopt it. ([`reuse-existing-mechanism`](references/reuse-existing-mechanism.md))

## Phase 3: Test

**HARD RULE — select execution environment before validation.** Before first build/lint/test, inspect container,
devcontainer, runner, repo instructions; use the documented runnable container, else say so before host fallback.
Tests running a tool's `init`/`apply` (host-mutating) → container only, never the host. Explicit validation waiver
short-circuits provisioning — never build an env for a removed gate; name what stays unverified. Mixed toolchains:
[announce subsystem ownership](references/environment-guardrails.md).

- **An environment failure blocks only the gates that need it.** Registry auth, credentials, daemon, or install
  failure → keep implementing and committing; surface the blocker once (fix CTA, no retry loop) scoped to the gates it
  leaves unverified; never mark those passed. (Halting writes nothing the user asked for.)

Expect a gate to exceed a minute → announce it, run it as a separate background task and stream output
to a readable log. Report progress during the run; an end-only filter hides activity.

Cover **happy** (expected flow), **sad** (failures, invalid input, error handling), **edge** (boundaries, nulls,
concurrency, off-by-one). Verify:

- All tests pass; each commit passes independently. **Local lint before every push** — inspect hook config for every
  pre-push gate. Re-run every gate on final HEAD, not a mid-session snapshot.
- **Important — "every path" invariant → termination matrix before the first push.** Fix promising no path leaves X
  in state Y → list every way the process ends (each deliberate exit code, uncaught exception, signal, external
  update refused once and twice, crash before vs after the success write); test each cell before publishing.
  (Path-by-path patching draws one new review finding per push.)
- Validate transformations with formerly-failing input. **Fix-symptom match:** the fix targets the exact reported
  symptom.
- **Important — a fast/narrow check is never the authoritative gate; run the full gate.** Pre-commit subsets and
  feature-scoped suite-selector runs are narrow; repo-wide scanners (style, lint-like, localization tests) cover every
  file, so they gate every change. (A green narrow run feels authoritative while CI stays red.)
- **Dependent verification fails fast** — run expected-red and green gates separately (one shell → `set -euo pipefail`).
- **Never take a verdict from `$?` after a pipe** (`wk-workstyle-shell`).
- **Important — a "slow" build is a hang until its processes prove busy; diagnose before optimizing.** Before
  changing flags, caching, or parallelism, run the [diagnosis](references/environment-guardrails.md). (A 0%-CPU
  process is blocked; no flag fixes a lock wait or mixed-toolchain headers.)
- User-loadable artifact: [`build last`](references/2026-08-04_final-development-build.md); generated:
  [`acceptance`](references/2026-08-01_generated-artifact-acceptance.md). Data-only change → compare published set
  membership/count before vs after.
- **Important — a published statistic passes a meaning check, not only a render check.** Before shipping a data
  artifact (chart, dashboard, report): (1) state each number's population and denominator in one sentence; (2) test
  domain priors — cumulative shares never fall as the window widens, one population's shares sum to ~100%, a cutoff or
  event cycle cannot manufacture a zero; (3) prefer full-follow-up cohorts with a complete outcome breakdown over a
  partial-population share; (4) one definition per concept across views; (5) recompute independently before showing
  the user. (Render and privacy checks pass while a number reads as nonsense to a domain reader.)
- Shell-script tests: [`shell-script-test-checks`](references/shell-script-test-checks.md).

## Phase 3.5: Refactor & Deletion-Safety Scan

Scan every new/modified function for existing helpers, repeated literals, near-duplicates (≥3 lines), nested
conditionals, re-implemented patterns. Post-correction → re-diff the full change set; revert hunks whose justification
no longer holds. Classify **Apply now** (reuse helper, lift duplicate, flatten conditional — one commit; re-run tests),
**Defer** (TODO in PR "Follow-ups"), **Skip** (no real win).

Deletion-safety: classify every removed line/symbol/file intentional or accidental; unexplained removal = blocker.
Live callers, a guard/validation/test dropped without replacement, or a still-imported file (or responsibility not
moved) → accidental → restore or migrate. Unrelated cleanup → own commit. Detail:
[`deletion-safety-scan`](references/deletion-safety-scan.md).

## Phase 3.6: Frontend Live Preview

Only for diffs changing browser-rendered UI (`.tsx/.jsx/.vue/.svelte/.html/.css/.scss`); else "frontend preview:
N/A". Launch via `run` skill or dev-server; drive every changed view with Playwright; capture snapshots/console;
platform-pinned baselines → regenerate in CI container, never local host
([artifacts](references/2026-08-04_linux-visual-artifacts.md)). Load failure, console error, or broken interaction →
blocker. Leave the app running → Phase 5.

- **Assert each UI claim on its measured property, not a screenshot or DOM text alone.** Restore/persistence/caching
  → network request counts or a window marker (a re-fetch renders the same text). "Same size/box as X" → equal
  `getBoundingClientRect()` width and height across variants (content-sized labels differ; share one fixed width).
- **Every capture shared (PR, docs, hand-off) matches HEAD.** Rendered output changed → one capture script re-run for
  all, overwrite, delete superseded files, then claim the fix; never share one older than the last visual commit. (A
  stale image outweighs any prose caveat.)

**HARD RULE — lifecycle-dependent UI goes live right after its first wiring commit.** Relies on framework lifecycle
(persisted/permanent nodes, frame busy state, morphing, cache restore) → drive it in a real browser before docs or PR,
then add each browser-observed lifecycle step to the fake harness as a regression test. (A hand-rolled fake models only
the lifecycle its author knew; it passed what the browser broke.)

## Phase 5: PR

**HARD RULE — "push succeeded" / "PR created" is NOT "work complete".** After push, `gh pr view 2>/dev/null`; no open
PR on a feature branch → `wk-pr` immediately (commit-to-default per the Phase 2 probe — never re-decided — needs no
PR). PR open → Phase 6 CI watch, same turn.

- **Important:** follow-up branch → fetch, then branch from `origin/<default>`, never `FETCH_HEAD` (linked worktrees
  share it).
- **Upstream issue — find, else create, before the PR** (OSS upstream, after local validation):
  [file one](references/2026-10-23_oss-upstream-contribution.md#upstream-issue). Issue-first → file at pre-flight,
  await any required ack.
- `wk-pr` (never raw `gh pr create`) after tests and Phase 3.5/3.6 pass. **Important:** each stacked PR independently
  completes Phases 5→6.5.
- **Post-push sync:** `wk-commit` handles PR description sync and stale comment resolution. **HARD RULE:** auto-sync
  drifted artifacts — never ask. After push, code change, or pivot: audit PR title/body, self-review, ticket, docs;
  update same turn; on pivot, resolve stale self-review threads and re-post via `wk-self-review`. Confirm only if
  ambiguous.
- Before reworking a PR branch, [reconcile against the actual base](references/pre-rework-base-reconcile.md).

## Phase 5.5: Adversarial Review

Invoke `wk-adversarial-review` with the PR published and ready — **the workflow's only dispatch point.**

**HARD RULE — review gates merge, not publish.** Push/PR/readying need no verdict; merge and `gh pr merge --auto`
need clear review lineage (not SHA equality). No size or docs-only exemption.

Verdict: **clear** → re-stage via `wk-self-review` if fix commits landed, then Phase 6; **blocked** → fix via
`wk-commit`, re-invoke until clear, never merge on blocked; **suggestions-only** → follow the skill's A/B/C prompt.

**HARD RULE — never defer a security guard.** Missing guard/input validation (SSRF, injection, path traversal) →
blocker-class, apply now; never propose deferring without explicit user instruction. Split off a tooling swap, never
the guard.

## Phase 6: CI Fix Loop

Fix CI until green, alongside Phase 5.5.

- Never re-run a green pre-push gate locally after pushing the same SHA. Generic → `gh pr checks --watch --fail-fast`;
  Buildkite → `wk-buildkite`.
- **Important — start the CI watch in the same turn as every PR create or push, and complete it.** Never report a
  phase or PR done before CI is green or a diagnosed failure is surfaced; never hand off. Long watches → background;
  **interleave** independent tasks.
- **Wait on a background task's completion notification, never a process-match loop**
  ([per-OS](references/platform-api-traps.md)). Must probe → bracket one char (`[t]ask`).
- Diagnosis: [`ci-diagnosis-table`](references/ci-diagnosis-table.md). Fix ordering:
  [`ci-fix-candidate-ordering`](references/ci-fix-candidate-ordering.md).
- Fix loop: (1) targeted fix, (2) failing gate locally, (3) `wk-commit`, (4) push, (5) update PR, (6) re-enter. Max 3
  attempts per run, each different; before attempt 3, state the axis varied. After 3, hand off.

**HARD RULE:** verify every test-plan checkbox before updating the PR description and before merge/auto-merge. Run each
runnable verification; leave a box unchecked only when impossible, noting why.

## Phase 6.5: Review-Comment Resolution

Poll unresolved threads → `wk-pr-resolve` while any remain → re-poll after each pass and push (bots re-review per
push) → CI red → Phase 6 → exit on zero unresolved + green CI. Spans sessions. Never run Phase 8 retro while a
post-push pass has unaddressed threads.

## Phase 7: Documentation Audit

Invoke `wk-docs`; verify README, ADRs, specs, `docs/README.md`.

- **Docs and website ship with the change.** Update every user-facing surface touched: README, `docs/`, website/docs
  source (dirs: OSS reference), CLI help/man pages, examples, changelog. Build the site with its documented
  command; "website: N/A" only after confirming no site source covers the change.
- **Existing project → never bootstrap.** Upstream OSS or an established docs layout → follow it; `wk-docs` bootstrap
  is only for user-owned repos with no docs.

## Phase 8: Session Retro — NON-NEGOTIABLE

**HARD RULE:** invoke `wk-retro` at end of every session, no exceptions. `gh pr ready` is not a terminus — the next
action is `Skill(wk-retro)`.

## Checklist

Confirm each before claiming done:

- [ ] Atomic commits, each passing tests/CI alone; `wk-workstyle` + docs updated with code
- [ ] Tests cover happy/sad/edge; `wk-adversarial-review` clear before merge; CI green on current HEAD
- [ ] PR description current; all threads resolved; version pins exact; scripts have correct permissions
- [ ] Diagrams use Mermaid; regexes use named captures; ADRs for arch decisions
- [ ] Upstream OSS: guides followed, issue found or filed and linked, docs + website updated
- [ ] Session retro via `wk-retro`; plan re-read, every step finished or explicitly deferred

## Post-Completion

Invoke `wk-learn workflow`.
