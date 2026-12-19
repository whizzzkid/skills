---
name: wk-pr-resolve
description: >-
  Update a PR branch with its base and resolve review comments end to end:
  unconditional branch sync, conflict resolution, 3-surface comment triage,
  consult-first fix batching, atomic commits, thread replies/resolution, and
  post-push CI/comment re-poll.
argument-hint: '[pr-number-or-url | base-branch]'
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
env-vars:
  - WK_SKILLS_EMPLOYEE_EMAIL
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# PR Resolve

Sync an existing PR branch with its base, triage all review comments across every GitHub surface, apply fixes cleanly,
reply with evidence, resolve worked threads, and re-poll CI and bot feedback.

## Hard Rules

1. **Route every GitHub read/write through `wk-gh`.** `gh api` only; attach canonical footer to every outbound body
   (never commit trailers).
2. **Unconditional branch sync first (Step 2).** Always fetch, check ahead/behind, and integrate before triaging
   comments — "already up to date" is an outcome, not a skip. Zero comments still completes as "branch integrated and
   mergeable".
3. **Push/reply safety.** Confirm before pushing/replying unless the directive authorizes the full lifecycle
   ("merge-ready", "land this"). Never force-push except `--force-with-lease` on rebase/patch-replay.
4. **Reply substance.** Lead with what changed + commit SHA. Banned openers:
   `^(good catch|great|thanks|nice|well spotted|good point)`. Route outbound text via `wk-tone`.
5. **Resolve only worked threads.** Require landed fix, explicit dismissal, or tracked deferral (gate on fix landing,
   never CI).
6. **Commit discipline.** One atomic commit per triage unit via `wk-commit`; push once after all commits. Add
   `Co-Authored-By` only for another author's PR.
7. **Exclude self-review threads** (PR author or current user) **except:**
   - External replies inside a self-review thread.
   - Current user's **reviewer-era threads** (`submittedAt` precedes user's first commit on branch, or state is
     `CHANGES_REQUESTED`); reply with fix SHA and resolve like any reviewer thread.

## Step 1: Identify PR & Pre-Flight

1. Reject a dirty tree (offer stash, commit via `wk-commit`, or abort); capture `START_SHA=$(git rev-parse HEAD)`.
2. Fetch PR state:
   ```bash
   gh pr view "${1:-}" --json number,title,body,baseRefName,headRefName,headRefOid,author,state,isDraft,mergeable,mergeStateStatus,url
   ```
   Re-query if `mergeable == UNKNOWN`.
3. **Closed stacked PR with deleted base:** rebase onto default branch and open a replacement PR before triaging.

## Step 2: Sync Branch with Base (Unconditional)

1. Run `git diff --check`; resolve any conflict markers first.
2. Fetch `origin/{head}` (rebase if remote ahead) and `origin/{base}`. Compute `$AHEAD`/`$BEHIND` (recompute `$AHEAD`
   against the most recent base merge if HEAD already has one).
3. **Sequential ID collision pre-flight:** compare new sequential allocations (migrations, ADRs, schema IDs) on base vs
   branch since merge-base. On collision, rename the branch-owned artifact to the next free ID, update all links and
   indexes, and commit atomically via `wk-commit` before integrating.
4. **Select strategy** (when `$BEHIND > 0`, `CONFLICTING`, or `DIRTY`):
   - **Merge (default):** `$AHEAD < 5` or ready PR → `git merge "origin/$BASE"`.
   - **Patch-replay:** `$AHEAD >= 5` + draft → snapshot net diff against old merge-base, reset to `origin/$BASE`, apply
     as one integration commit listing original SHAs. If base replaced most of the branch, rebuild from `origin/$BASE`
     and re-apply only the missing slice, listing dropped superseded hunks before push.
   - **Rebase `--onto`:** explicit opt-in or independently-merged stacked parent → `git rebase --onto "origin/$BASE"
     <boundary>`. (`gh stack` members propagate via `wk-pr`'s `gh stack sync`.)
5. **Conflicts:** never trust `git rerere` cached resolutions — recreate and resolve by hand; audit for dropped
   base-side safety guards; regenerate lockfiles/generated output last; stage from repo root.
6. **Re-validate:** install deps if lockfile changed; grep integrated tree for old pinned values if base bumped a pin;
   run build/lint/tests (abort: `git reset --hard "$START_SHA"`). Inspect `git diff "$START_SHA..HEAD"` for dropped env
   lookups, fallbacks, error handling, guards, or specs — confirm with user before pushing any unreplaced removal.

## Step 3: Fetch All 3 Comment Surfaces

Fetch all three surfaces and emit `surfaces: inline=N reviews=N conversation=N` + `pending-self-review: yes|no`:

1. **Inline GraphQL threads:** `pullRequest.reviewThreads` (`id`, `isResolved`, `isOutdated`, `path`, `line`,
   `comments`).
2. **Review bodies:** `gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --paginate`.
3. **Issue comments:** `gh api "repos/{owner}/{repo}/issues/$PR_NUMBER/comments" --paginate`.

Inject PR-description drift as `agent_observation`. Classify (`bot`, `reviewer`, `self-review` minus Hard Rule 7
exceptions); active = unresolved, non-excluded, not truly outdated; sort by `path`, then `line`.

## Step 4: Batch-Triage All Comments

- Honor any user-named target first; do not touch adjacent findings until it is resolved.
- Triage every active comment before editing any file (one batched pass, bots first; read full context + reply chain).
- **Reproduce external/bot findings as hypotheses** before changing code; refute false positives with evidence.

## Step 5: Consult-First Partition

Consultation-only — no edits, commits, pushes, or replies until decisions are collected:

- **`obvious-fix`:** unambiguous bugs or conceded feedback. Preview once in a numbered list; default queues all unless
  user says `stop` or `consult <indices>`.
- **`judgment-required`:** tradeoffs, refutations, deferrals, scope questions. Present one per message (`Comment {n}`,
  quote, proposed fix/reply, skip rationale). Keys: `(a)pply`, `(e)dit`, `(d)ismiss`, `(t)rack`, `(s)kip`, `(r)eply`.
- Report bucket counts, then execute without mid-run re-confirmation.

## Step 6: Execute Fixes & Commit

- Grep PR diff for sibling paths sharing each issue class and fix together.
- Changing an HTTP status or error class meaning → list every producer first per `wk-workstyle`.
- Per unit: edit → verify (build/lint/test; full dir for shared helpers) → atomic commit via `wk-commit` → record full
  SHA → draft reply leading with change + SHA.

## Step 7: Push, Reply, Resolve & Sync

- **Push once** (`git push` for merge; `git push --force-with-lease` for rebase/patch-replay). If remote was rewritten
  under unpushed commits, cherry-pick `<old-upstream>..HEAD` onto the live tip and fast-forward push (never merge or
  force-push over a rewrite).
- **Re-fetch unresolved GraphQL threads immediately before replying/resolving.** Match bot threads by
  `(path, finding title)`, never pre-push node IDs (bots retract and repost on push).
- Post replies via `wk-gh` + `wk-tone`; resolve worked threads via GraphQL `resolveReviewThread`. Re-check prior
  pending-review replies and resolve once `SUBMITTED`.
- Sync PR description via `wk-commit` PR Sync (preserve human-ticked checkboxes). Draft + all reviewer threads resolved
  → `gh pr ready "$PR_NUMBER"`.

## Step 8: Post-Push CI & Comment Re-Poll (Max 3 Loops)

1. Start CI watch on pushed HEAD in the same turn; stop and report if red/canceled.
2. On green CI, re-run Step 3 across all 3 surfaces (bots re-review every push).
3. New unresolved findings → loop Steps 4–8 (max **3 loops**).
4. Verify remote `headRefOid` == pushed SHA, CI terminal green, `mergeable` clean; report heads, strategy, conflicts,
   validation, and thread counts.
