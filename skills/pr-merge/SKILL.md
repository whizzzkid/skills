---
name: wk-pr-merge
description: >-
  Use when ready to merge a PR — verifies CI is green, all reviews approved,
  all reviewer comments resolved, no open action items, and an
  adversarial-review clearance covering the body of work,
  then retargets any stacked child PRs onto its base, merges, transitions
  the linked ticket to its terminal state, lists
  any follow-ups or deferred action items, captures a session retro, and
  cleans up the merged worktree.
argument-hint: '[<pr-number-or-url>] [--keep-branch]'
allowed-tools:
  - Bash
  - Read
  - Skill
  - AskUserQuestion
  - "mcp__claude_ai_Github-*__*"
  - "mcp__claude_ai_Jira_*__getJiraIssue"
  - "mcp__claude_ai_Jira_*__transitionJiraIssue"
  - "mcp__claude_ai_Jira_*__addCommentToJiraIssue"
  - "mcp__claude_ai_Jira_*__getTransitionsForJiraIssue"
  - "mcp__claude_ai_Jira_*__searchJiraIssuesUsingJql"
model: sonnet
effort: medium
model-invocable: false
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: "2026.12.31-235022"
  internal: false
  model:
    claude: claude-sonnet-4-6
    openai: gpt-5.6-terra
---

# PR Merge

Pre-merge checklist → merge → transition ticket → follow-ups → retro → cleanup.

## When to Use

- "merge this" / "ship it" / "merge the PR" or similar; NOT someone else's PR unless the user explicitly
  owns it.
- **HARD RULE — a past-tense merge signal is just as binding as an imperative one.** "PR landed" / "it's
  merged" → enter this skill before any other action, never an inline Jira MCP transition. Already-MERGED at
  Step 1 → skip to Step 7.
- **HARD RULE — enter the skill directly on a merge signal; never hand-do a cosmetic pre-step first** (no
  ticking checkboxes or body edits — Step 5 decides).
- **Merge request covering ≥2 PRs → state one merge policy before the first merge** — either the agent merges each in a
  stated order, or the user merges them all — confirm it, then apply it the same way to every PR. A PR the user merges
  mid-flow resumes at Step 7 under that policy. (Asking for one PR and acting alone on its sibling reads as
  inconsistent authority.)

## Step 1: Resolve the PR

```bash
gh pr view --json number,title,baseRefName,headRefName,headRefOid,url,reviewDecision,body,state,mergeCommit,autoMergeRequest
```

Extract `{number}`, `{title}`, `{base}`, `{head}`, `{head_sha}`, `{url}`, `{owner}/{repo}` (from URL, never
`$GITHUB_ORG`), `{body}`, `{state}`, `{merge_sha}`, `{entered_merged}` (default false).

- Read `autoMergeRequest` now and refresh it with `state` before every pre-merge report, including each stack member.
  Report enabled, off (null), or unknown (missing or failed read). Never promise the PR will wait.
- Auto-merge enabled with any gate or decision pending → warn immediately and offer to disable it.
  Require authorization before disabling; recheck state afterward.
- Unexpected merge → inspect timeline enable, disable and merge events before attributing it.
  Distinguish who enabled automation from who merged; leave unsupported attribution unknown.
- **HARD RULE — explicit PR identity owns every scoped command.** Use `{repo_with_owner}` (`{owner}/{repo}`)
  for reads, retargets, merges, branch deletion, verification; `$GITHUB_ORG` only for discovery without an
  explicit repo.
- Non-zero exit → stop: "No PR found." `{state} == "MERGED"` → set `{entered_merged} = true`, skip Steps 2–6,
  resume Step 7.
- **Important — detect stack membership from GitHub, never from local stack state.** Before Step 2, run
  `gh stack checkout {url}` (imports a remote-created stack), then `gh stack view --json`; stack member →
  [`references/stack-merge.md`](references/stack-merge.md) (membership parity:
  [`references/2026-07-30_remote-stack-membership-parity.md`](references/2026-07-30_remote-stack-membership-parity.md)).
  (A stack created on GitHub is absent from local tracking, so a bare `gh stack view` reads "not in a stack".)

## Steps 2–3: Verify CI is green and reviews are approved

```bash
gh pr checks {number} --repo "{repo_with_owner}" --json name,state,required \
  | jq '.[] | select(.required == true) | {name, state}'
```

Gate on required checks only, verified against `{head_sha}`: `--json required` error → fall back to the
check-runs API; `BLOCKED` with green → `wk-gh` ruleset diagnostic.

Step 3 reviews: `APPROVED` or `null` → proceed. `CHANGES_REQUESTED` → block. No reviews → block.
`REVIEW_REQUIRED` + bot `COMMENTED` with resolved threads → push an empty commit to trigger re-evaluation.
`APPROVED` → list approving reviewers; every approver a bot → tell the user before any merge call and offer: merge it
themselves, get a human approval, or add a permission rule. (A bot-only approval satisfies the platform, but a
permission layer can still refuse it as "merge without review".)

## Step 4: Verify all review threads are resolved

**HARD RULE — route unresolved comments to [`wk-pr-resolve`](../pr-resolve/README.md) first.** Fetch via the
shared GraphQL query in
[`../pr-review/references/graphql-unresolved-threads.md`](../pr-review/references/graphql-unresolved-threads.md).

- **HARD RULE — never preemptively resolve OR block on the author's own self-review threads** — Step 6 merge
  attempt is the platform probe.
- Triage by severity: **Blocker/Major** → `Skill(wk-pr-resolve, args="{number}")`; **Minor/Info** → never gate
  merge, offer follow-up tickets in Step 8; **bot-thrash** (new Minor/Info after ≥1 push round) → offer
  merge-now with deferred follow-ups.

## Step 5: Verify no open action items

Sync verified test-plan items to `[x]` before scanning. Then:

```bash
echo "{body}" | grep -nE '^\s*- \[ \]'
```

Non-deferred item: verifiable → attempt, check off passes, report failures as blockers; unverifiable → block
and stop. "Deferred"/"Follow-up"/"Future work" items → not blockers; collect for Step 8.

**Step 5.5 — adversarial-review clearance.** Consume clearance; never dispatch review.
- Proceed on `clear` at HEAD; carry forward through tree-identical rewrites or finding responses.
- Unmatched work → stop and return to [`wk-workflow`](../workflow/README.md) Phase 5.5. Blocked → stop.
- **Important:** Missing record → disclose before merging and ask for an explicit session waiver.
  Record the waiver to proceed; a merge request alone never counts.

## Step 6: Merge

- **HARD RULE — re-resolve at every mutation boundary** — `state`, `headRefOid`, `mergeCommit`, `autoMergeRequest`
  before each push/merge. Already MERGED → skip to Step 7. After an interrupted push/merge, query state + remote
  head before retrying. See [concurrent merge reconciliation](references/concurrent-merge-reconciliation.md).
- **Important:** native stack member → use only [stack merge](references/stack-merge.md), never `gh pr merge`.
  If a merge refusal reveals membership, restart Step 1. Unclear membership or merge scope → stop.
- After a partial squash, fetch each remaining layer bottom-up and check its live parent before integrating.
  Keep the child side of a conflict wholesale only if the new base path matches the old parent in bytes and
  mode. Otherwise reconcile both changes and retest. Apply the full-tree checks in Step 10.
- **HARD RULE — retarget stacked children BEFORE merging with `--delete-branch`:**
  ```bash
  gh pr list --repo "{repo_with_owner}" --base {head} --state open --json number,headRefName
  ```
  Children found → `gh pr edit {child} --base {base} --repo "{repo_with_owner}"`.
  - **HARD RULE — unconfirmed retarget = HARD STOP.** Re-query; any child still on `{head}` → stop, do NOT
    merge. Transient 500s → retry 2x, then REST.
  - Retarget refused with `part of a stack` → never retry or fall back to REST (native stacks lock member bases);
    return to Step 1's stack import and merge via [`references/stack-merge.md`](references/stack-merge.md).
- **HARD RULE — select from the active ruleset before merging.** Read `allowed_merge_methods` via `wk-gh`
  Step 3; first allowed of squash > rebase > merge. Policy error → re-read rulesets.
- **Permission preflight (auto mode).** Check `$HOME/.claude/settings.json` and existing project settings files
  (list direct entries in `.claude` matching `settings*.json`; never expand a shell glob). Skip absent files.
  Run `command grep -F 'gh pr merge' "$file"` per file: 0 → verify an allow entry, 1 → no match, >1 or failed
  listing → report an incomplete check. No confirmed allow → before merging, warn that permissions may block it
  even with a human approval and green CI, and offer `{url}` (merge it themselves) or a `Bash(gh pr merge:*)` rule
  they add at the scope they pick — this repo's `.claude/settings.local.json` or user-wide (never self-edit
  settings). Then attempt; a denial follows the edge-case path below. (Warning up front turns a denial into a click,
  not a round trip.)
  - State that this skill's `allowed-tools` grants nothing here — it only skips prompts; the classifier is a separate
    layer — and that no skill-scoped grant is verified. Never imply one, and never offer the user-wide rule as the
    only fix. (A user who wants merge permission tied to the skill otherwise assumes it exists, or rejects the one
    option offered.)

```bash
gh pr merge {number} {selected-method-flag} --delete-branch --repo "{repo_with_owner}" --match-head-commit {head_sha}
```

Pin `{head_sha}` to the head that passed review and CI. Head changed → restart at Step 1; never retry
without the pin. Always pass `--repo` (forces API merge; avoids worktree checkout failures). Edge cases:
[`references/merge-edge-cases.md`](references/merge-edge-cases.md).

## Steps 7–8: Transition the linked ticket, then output follow-ups

- **Squash tree differs from tested head** → verify the tested fork, tested tip, squash commit and sole parent.
  Inspect fork → parent changes separately. Compare fork → tested tip and parent → squash with
  `git diff --binary <from> <to>` and `git patch-id --stable` on each successful diff.
  Require one nonempty ID per patch. Equal IDs support patch parity, not byte equality or passing tests
  (whitespace is ignored). Missing evidence, differing IDs or unexplained changes → investigate before closure.

Step 7: follow [`references/ticket-transition.md`](references/ticket-transition.md). Release requested
(Step 7.5) → ask draft vs. publish, then `gh release create`.

- **Important — detect keys only with that reference's footer strip + boundary scan, never a bare key-pattern grep.**
  The canonical footer's encoded `%7B<UTC>` reads as a `<letter><year>-<month>` key, sending the transition after a
  nonexistent issue.

Step 8: collect from the PR body deferred section, review threads resolved as deferrals, and Step 7 tasks requiring
manual transition. **Important:** Ask via `AskUserQuestion` for each: **Start now** | **Handoff prompt** |
**File ticket**. Wait for each answer; listing the items resolves none.

## Steps 9–10: Capture session learnings, then clean up worktree

**HARD RULE — Steps 7-10 are one atomic unit.** A user question mid-flow is not a stop signal — answer and
resume. Compaction does not reset the unit. **Important:** invoke `Skill(wk-retro)` after the merge, every run — a
retro file written before the merge never satisfies Step 9 (it misses every later correction). Before calling any step
done, name the artifact and the events it covers; an artifact that merely exists proves nothing.

Before cleanup, print one status per Step 7–9 and substep, including the retro interruption scan and
`wk-learn pr-merge` (invoke it here, after the retro). Mark done with evidence, not applicable with reason,
or skipped with reason. Any skip or unanswered follow-up blocks cleanup.

Step 10 — **HARD RULE — run dead last, after every Step 8 follow-up is resolved.** `{entered_merged}` → audit
for open children before branch deletion. Removal: [`references/worktree-cleanup.md`](references/worktree-cleanup.md).

- **Partial stack:** Before removing a merged checkout, verify each remaining child's checkout is clean,
  on the expected branch at its remote tip, with no unfinished integration. Otherwise keep the merged checkout.
  - Original parent in tested child's ancestry after squash → compare the original parent's full Git tree with
    the new base's. If identical, require the reconciled child's tree to equal its tested tree, even after a
    clean auto-merge. Compare resolved `git rev-parse <revision>^{tree}` IDs; missing evidence blocks cleanup.
  - Different base content → inspect the delta and retest the child; never discard new base changes to force parity.
- **HARD RULE — the precondition check is the authorization; never ask before removing the merged worktree.** All
  hold → remove, then report: `git status --short` empty after throwaway-artifact cleanup; local `HEAD` is the merged
  PR's `headRefOid` or its ancestor (`git fetch origin "pull/{number}/head"`, then `git merge-base --is-ancestor HEAD
  {headRefOid}` exits 0; test against `headRefOid`, never the base: a squash commit never has `HEAD` as an ancestor);
  no open PR targets `{head}`. The worktree being the session's CWD is not a failed precondition. Any fails → name it
  and ask. (Asking for a step the skill already authorizes costs a round trip and reads as indecision.)
- **Worktree is the session CWD → run removal and branch delete as one sequenced call, never in parallel.** Use the
  reference's single `cd "$main" && git worktree remove … && git branch -D …` chain; every later call starts with
  `cd "$main"`. (Every Bash call starts in the session CWD; once removal deletes it, concurrent and later calls fail
  to start whatever `-C` path they pass.)
- **Clean up every PR the merge closed, not only `{head}`.** For each closing keyword in `{body}` that names a PR,
  confirm its `ClosedEvent.closer` is `{number}`. Then check the same three preconditions against that PR's head, and
  remove its worktree and local branch in the same sequenced call. Delete its remote branch only when the acting user
  authored it; otherwise name the branch and ask. Probe and chain:
  [`references/worktree-cleanup.md`](references/worktree-cleanup.md). (Without this, a PR the merge superseded keeps
  its worktree, often the session CWD, and both of its branches.)

Requires `gh` CLI + Jira MCP authenticated, `$GITHUB_ORG` for discovery.

## Post-Completion

Verify the Step 9 closing learning ran before cleanup; never repeat it.
