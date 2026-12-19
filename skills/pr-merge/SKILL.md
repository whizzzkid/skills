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
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# PR Merge

Verify all five pre-merge gates, retarget stacked children, merge with the ruleset-allowed method, and surface deferred
follow-ups.

## Hard Rules

1. **Route via `wk-gh` with explicit `--repo "{owner}/{repo}"`.** Derive `{owner}/{repo}` from the PR URL (never
   `$GITHUB_ORG`) and pass `--repo` on every read, retarget, and merge call (forces API merge, avoids checkout errors).
2. **Enter directly on any merge signal** ("merge this", "ship it", "PR landed", "it's merged") without cosmetic
   pre-edits. Already `MERGED` → skip straight to Step 4.
3. **Multi-PR merges (`>= 2` PRs):** confirm one merge policy and exact order before the first merge (agent merges all
   in order, or user merges all) and apply it uniformly.
4. **Re-resolve remote state at every mutation boundary** (`state`, `headRefOid`, `mergeCommit`). Already `MERGED` →
   Step 4; after any interrupted call, re-query before retrying.
5. **Retarget stacked child PRs BEFORE merging with `--delete-branch` — unconfirmed retarget = HARD STOP.**

## Step 1: Resolve PR Identity

```bash
gh pr view "${1:-}" \
  --json number,title,baseRefName,headRefName,headRefOid,url,reviewDecision,body,state,mergeCommit
```

Extract `{number}`, `{title}`, `{base}`, `{head}`, `{head_sha}`, `{url}`, `{owner}/{repo}`, `{body}`, `{state}`,
`{merge_sha}`. Non-zero exit → stop ("No PR found"). `{state} == "MERGED"` → Step 4. If `gh stack` is installed, check
remote stack membership (`gh stack checkout "{url}"` + `gh stack view --json`).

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
3. **Non-self-review blocker/major threads resolved (GraphQL):** query `pullRequest.reviewThreads`. Never preemptively
   resolve or block on the author's own self-review threads. Unresolved **Blocker/Major** → route to `wk-pr-resolve`;
   **Minor/Info** → collect for Step 4; bot-thrash after `>= 1` push round → offer merge-now with deferred follow-ups.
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
     still targeting `{head}` → **HARD STOP**. Refused with `part of a stack` → merge via `gh stack` tooling instead.
3. **Select merge method from active repo ruleset:** read `allowed_merge_methods` via `wk-gh`; pick first allowed of
   **`squash` > `rebase` > `merge`**. Policy error → re-read rulesets.
4. **Merge** (omit `--delete-branch` only if `--keep-branch` was passed):
   ```bash
   gh pr merge "$PR_NUMBER" "$METHOD_FLAG" --delete-branch --repo "{owner}/{repo}"
   ```
   Verify `state == MERGED` and capture `mergeCommit`.

## Step 4: Post-Merge Follow-Ups

Collect deferred items from PR body and deferred review threads; present merge summary (PR URL, merge SHA, retargeted
children) and ask how to handle each follow-up: **Start now**, **Handoff prompt**, or **Track later**.
