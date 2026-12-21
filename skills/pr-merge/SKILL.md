---
name: wk-pr-merge
description: >-
  Verify 5-point pre-merge readiness (live required CI, reviews, GraphQL
  threads, test-plan boxes, adversarial-review clearance), safely retarget
  stacked child PRs, select the ruleset-allowed merge method, and merge via
  explicit --repo.
argument-hint: '[<pr-number-or-url>] [--keep-branch]'
model: sonnet
effort: medium
model-invocable: false
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# PR Merge

Verify all five pre-merge gates, retarget stacked children, merge with the ruleset-allowed method, handle releases and
deferred follow-ups, and clean up merged/superseded branches.

## Hard Rules

1. **PR ownership guard:** merge only the user's own PR — **NOT someone else's PR unless the user explicitly owns it**.
2. **Route via `wk-gh` with explicit `--repo "{owner}/{repo}"`.** Derive `{owner}/{repo}` from the PR URL (never
   `$GITHUB_ORG`) and pass `--repo` on every read, retarget, merge, and branch-delete call (forces API merge, avoids
   checkout errors). Use `wk-gh`'s canonical GraphQL `reviewThreads` query.
3. **Enter directly on any merge signal** ("merge this", "ship it", "PR landed", "it's merged") without cosmetic
   pre-edits. Already `MERGED` → set `{entered_merged} = true` and skip straight to Step 4.
4. **Multi-PR merges (`>= 2` PRs):** confirm one merge policy and exact order before the first merge (agent merges all
   in order, or user merges all) and apply it uniformly. **Mid-flow user merge:** a PR the user merges mid-flow resumes
   at Step 4 under that same policy.
5. **Re-resolve remote state at every mutation boundary** (`state`, `headRefOid`, `mergeCommit`). Already `MERGED` →
   Step 4; after any interrupted call, re-query before retrying.
6. **Retarget stacked child PRs BEFORE merging with `--delete-branch` — unconfirmed retarget = HARD STOP.**
7. **Post-merge atomic tail (Step 4):** post-merge steps are one atomic unit. A user question mid-flow is **not** a stop
   signal — answer and resume. Compaction does not reset the unit.

## Step 1: Resolve PR Identity

```bash
gh pr view "${1:-}" \
  --json number,title,baseRefName,headRefName,headRefOid,url,reviewDecision,body,state,mergeCommit
```

Extract `{number}`, `{title}`, `{base}`, `{head}`, `{head_sha}`, `{url}`, `{owner}/{repo}`, `{body}`, `{state}`,
`{merge_sha}`, and `{entered_merged}` (default `false`). Non-zero exit → stop (`"No PR found"`). `{state} == "MERGED"`
→ set `{entered_merged} = true` and skip to Step 4. If `gh stack` is installed, detect remote stack membership via
`gh stack checkout "{url}"` + `gh stack view --json` (never trust local stack state alone).

## Step 2: 5-Point Pre-Merge Gate

All five gates must pass before Step 3:

1. **Live required CI on current `headRefOid`:**
   ```bash
   gh pr checks "$PR_NUMBER" --repo "{owner}/{repo}" --json name,state,required \
     | jq '.[] | select(.required == true) | {name, state}'
   ```
   Verify against `{head_sha}` (fallback to check-runs API if `--json required` is unsupported). Green + `BLOCKED` →
   inspect rulesets via `wk-gh`.
2. **Approved review (surface bot-only approvals):** `APPROVED` or `null` → proceed; `CHANGES_REQUESTED` or zero
   reviews → block; `REVIEW_REQUIRED` + bot `COMMENTED` with resolved threads → push empty commit to re-evaluate. When
   `APPROVED`, check approving reviewers: if every approver is a bot (`*[bot]`), surface to user before merging and
   offer merging themselves or waiting for human approval.
3. **Non-self-review blocker/major threads resolved (GraphQL via `wk-gh`):** query `pullRequest.reviewThreads`. Never
   preemptively resolve or block on the author's own self-review threads. Unresolved **Blocker/Major** → route to
   `wk-pr-resolve`; **Minor/Info** → collect for Step 4; bot-thrash after `>= 1` push round → offer merge-now with
   deferred follow-ups.
4. **No unchecked non-deferred test-plan items:** sync verified boxes to `[x]`, then scan `{body}` with
   `grep -nE '^\s*- \[ \]'`. Verifiable items → verify and tick (failures block); unverifiable non-deferred items →
   block. Items under "Deferred"/"Follow-up"/"Future work" → collect for Step 4.
5. **Adversarial-review clearance or explicit waiver:** consume only (never dispatch here). Clear at HEAD
   (`.review-playground/.cleared-{HEAD_SHA}.json`), tree-identical rewrite, or finding-response commits → proceed.
   Missing, `blocked`, or unmatched work → stop and return to `wk-workflow` / `wk-adversarial-review`. Explicit waiver
   this session → note and proceed.

## Step 3: Retarget Children & Merge

1. **Re-resolve remote state** (`state`, `headRefOid`, `mergeCommit`). Already `MERGED` → Step 4.
2. **Retarget open stacked children** before `--delete-branch`:
   ```bash
   gh pr list --repo "{owner}/{repo}" --base "{head}" --state open --json number,headRefName
   ```
   - For each child: `gh pr edit "{child}" --base "{base}" --repo "{owner}/{repo}"`.
   - **Re-query to confirm zero children remain on `{head}`.** Transient 500s → retry 2x then REST PATCH. Any child
     still targeting `{head}` → **HARD STOP**.
   - **Native-stack locked-base refusal:** if retarget is refused with `part of a stack`, **never retry or fall back to
     REST** (native stacks lock member bases) — return to Step 1's `gh stack checkout` import and merge via `gh stack`
     tooling.
3. **Select merge method from active repo ruleset:** read `allowed_merge_methods` via `wk-gh`; pick first allowed of
   **`squash` > `rebase` > `merge`**. Policy error → re-read rulesets.
4. **Merge** (omit `--delete-branch` only if `--keep-branch` was passed):
   ```bash
   gh pr merge "$PR_NUMBER" "$METHOD_FLAG" --delete-branch --repo "{owner}/{repo}"
   ```
   Verify `state == MERGED` and capture `mergeCommit`.

## Step 4: Post-Merge Tail (Atomic Unit)

1. **Release prompt (Step 7.5):** if a release is requested, ask **draft vs. publish**, then run `gh release create`.
2. **Follow-ups:** collect deferred items from PR body and deferred review threads; present merge summary (PR URL,
   merge SHA, retargeted children) and ask how to handle each follow-up: **Start now**, **Handoff prompt**, or **Track
   later**.
3. **Worktree & branch cleanup (dead last, after all follow-ups):**
   - **`{entered_merged}` audit:** if `{entered_merged}` is `true`, audit for open stacked children targeting `{head}`
     before deleting any branch.
   - **Preconditions (all hold → remove without asking; any fails → name it and ask):** clean `git status --short`;
     local `HEAD` is ancestor of `{head_sha}` (`git fetch origin "pull/{number}/head"` +
     `git merge-base --is-ancestor HEAD {head_sha}`, never test against base because squash commits break ancestry);
     zero open PRs target `{head}`. If worktree is the session CWD, run `cd "$main" && git worktree remove ... &&
     git branch -D ...` as one sequenced call.
   - **Superseded/closed PR cleanup:** for each closing keyword in `{body}` naming a PR, confirm its
     `ClosedEvent.closer` is `{number}`, verify the same three preconditions against that PR's head, and remove its
     worktree and local branch in the same sequenced call. **Delete its remote branch only when the acting user
     authored it;** otherwise name the branch and ask.
