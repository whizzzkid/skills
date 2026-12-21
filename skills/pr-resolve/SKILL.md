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
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# PR Resolve

Sync an existing PR branch with its base, triage all review comments across every GitHub surface, apply fixes cleanly,
reply with evidence, resolve worked threads, and re-poll CI and bot feedback.

- **Compaction recovery:** resume at the next uncompleted step; re-run Steps 2–3 (sync/fetch); never drop tail steps
  (test-merge check, CI wait+loop, final report).

## Hard Rules

1. **Route every GitHub read/write through `wk-gh`.** `gh api` only; use `wk-gh`'s canonical GraphQL `reviewThreads` /
   `resolveReviewThread` queries and run its **canonical outbound footer + pre-emit gate** on every outbound body (never
   commit trailers).
2. **Unconditional branch sync first (Step 2).** Always fetch, check ahead/behind, and integrate before triaging
   comments — "already up to date" is an outcome, not a skip. Zero comments still completes as "branch integrated and
   mergeable".
3. **Push/reply safety.** Confirm before pushing/replying unless the directive authorizes the full lifecycle
   ("merge-ready", "land this"); **"resolve comments" does NOT authorize push or reply**. Never force-push except
   `--force-with-lease` on rebase/patch-replay.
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

1. Reject a dirty tree (auto mode → abort; else offer stash, commit via `wk-commit`, or abort); capture
   `START_SHA=$(git rev-parse HEAD)`.
2. Fetch PR state:
   ```bash
   gh pr view "${1:-}" --json number,title,body,baseRefName,headRefName,headRefOid,author,state,isDraft,mergeable,mergeStateStatus,url
   ```
   Re-query if `mergeable == UNKNOWN`.
3. **Closed stacked PR with deleted base:** rebase onto default branch and open a replacement PR before triaging.

## Step 2: Sync Branch with Base (Unconditional)

1. Run `git diff --check`; resolve any conflict markers before fetching.
2. Fetch `origin/{head}` (rebase if remote ahead) and `origin/{base}`. Compute `$AHEAD`/`$BEHIND` (recompute `$AHEAD`
   against the most recent base merge if HEAD already has one).
3. **Sequential ID collision pre-flight:** compare new sequential allocations (migrations, ADRs, schema IDs) on base vs
   branch since merge-base.
   - Collision → rename branch-owned artifact to next free ID across both histories, update filenames/headings/links/
     indexes, and commit atomically via `wk-commit` before integrating.
   - **Ambiguous ownership → STOP and ask** which artifact may move; never resolve by picking one side of a textual
     conflict.
4. **Stacked chains (bottom-up):** update parent first, verify, rediscover live stack, compare trees
   (`git diff --quiet <verified-tip> <live-tip>`) before redoing work. If commit hooks are bound to one worktree, commit
   every layer from that worktree.
   - **Rebased lower layers + merge-based upper layers (non-`gh stack`):** repair with merges, never force-push. Prove
     each rebased lower layer content-identical apart from base (`git diff <old-lower> <new-lower>` shows only base-side
     changes), merge up, take `--ours` only on add/add conflicts over lower-layer files, and require
     `diff <(git diff <old-upper> HEAD) <(git diff <old-lower> <new-lower>)` empty before fast-forward push (inspect
     `HeadRefForcePushedEvent` for who rewrote). Either proof fails → stop and surface.
5. **Select strategy** (when `$BEHIND > 0`, `CONFLICTING`, or `DIRTY`):
   - **Merge (default):** `$AHEAD < 5` or ready PR → `git merge "origin/$BASE"`.
   - **Patch-replay:** `$AHEAD >= 5` + draft → snapshot net diff against old merge-base, reset to `origin/$BASE`, apply
     as one integration commit listing original SHAs. If base replaced most of the branch, rebuild from `origin/$BASE`
     and re-apply only the missing slice, listing dropped superseded hunks before push.
   - **Rebase `--onto`:** explicit opt-in or independently-merged stacked parent → `git rebase --onto "origin/$BASE"
     <boundary>`. **Squash-merged parent** → cherry-pick instead; after `--update-refs`, verify `HEAD` before
     committing. (`gh stack` members propagate via `wk-pr`'s `gh stack sync`.)
6. **Conflicts:** never trust `git rerere` cached resolutions — recreate and resolve by hand; audit for dropped
   base-side safety guards; regenerate lockfiles/generated output last; stage from repo root.
7. **Re-validate:**
   - Install deps if lockfile changed.
   - **Pin-bump grep:** list pins base changed via
     `git diff "$(git merge-base "$START_SHA" "$BASE_REF")" "$BASE_REF"`, then grep the whole integrated head with
     `command grep -rnF -- '<old-value>' .` (rc 0 hit, 1 clean, ≥2 error) and update stale copies.
   - **Read-only evidence rule:** "confirm nothing broke" → measure read-only without writing files; regenerate captures
     only when a measured value changed, copying existing evidence aside first.
   - **4-way outcome (first match wins):**
     1. All green → proceed.
     2. Fails in integration-touched code → diagnose, fix on integrated branch, re-validate (abort via
        `git reset --hard "$START_SHA"`).
     3. Fails in unrelated code → re-run on `$BASE_REF`; reproducible there → surface without blocking push.
     4. No test command detected → note gap, surface to user, proceed.
   - **Behavior-preservation check:** inspect `git diff "$START_SHA..HEAD"` for dropped env lookups, fallbacks, error
     handling, guards, or specs — confirm with user before pushing any unreplaced removal.

## Step 3: Fetch All 3 Comment Surfaces

Fetch all three surfaces via `wk-gh` and emit `surfaces: inline=N reviews=N conversation=N` +
`pending-self-review: yes|no`:

1. **Inline GraphQL threads:** `wk-gh` canonical `pullRequest.reviewThreads` query.
2. **Review bodies:** `gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --paginate`.
3. **Issue comments:** `gh api "repos/{owner}/{repo}/issues/$PR_NUMBER/comments" --paginate`.

Inject PR-description drift as `agent_observation`. Classify (`bot`, `reviewer`, `self-review` minus Hard Rule 7
exceptions); active = unresolved, non-excluded, not truly outdated; sort by `path`, then `line`.

## Step 4: Batch-Triage All Comments

- **Named-target ambiguity stop:** honor any user-named target first; name the exact finding before writing code; if
  multiple findings match, **stop and ask which** (never infer); do not touch adjacent findings until the stated one is
  resolved.
- Triage every active comment before editing any file (one batched pass, bots first; read full context + reply chain).
- **Reproduce external/bot findings as hypotheses** before changing code; refute false positives with evidence.

## Step 5: Consult-First Partition

Consultation-only — no edits, commits, pushes, or replies until decisions are collected:

- **`obvious-fix`:** unambiguous bugs or feedback whose rationale concedes the comment is right (re-route to obvious).
  Preview once in a numbered list; default queues all unless user says `stop` or `consult <indices>`.
- **`judgment-required`:** tradeoffs, refutations, deferrals, scope questions. Present one per message. Keys:
  `(a)pply`, `(e)dit`, `(d)ismiss`, `(t)rack`, `(s)kip`, `(r)eply`.
- **Pre-emit gate (mechanical):** before each message, verify exactly one `Comment {n}` header and full §4 block (quote,
  proposed fix/reply, skip rationale).
- **Auto mode:** confident disposition → treat as decided, act and report.
- After all decisions collected, report bucket counts, then print `"Moving to implementation."` and execute without
  mid-run re-confirmation.

## Step 6: Execute Fixes & Commit

- Grep PR diff for sibling paths sharing each issue class and fix together; **probe real config path** before editing
  shorthand-named files.
- Changing an HTTP status or error class meaning → list every producer first per `wk-workstyle`.
- Per unit: edit → verify (build/lint/test; full dir for shared helpers) → atomic commit via `wk-commit` → record full
  SHA → draft reply leading with change + SHA.

## Step 7: Confirm, Push, Reply, Resolve & Sync

- **Confirm Everything gate:** skip when Step 5 decisions are explicit (`a/e/d/t/s`). Fire only when `(e)` was not
  echoed verbatim, co-author name was inferred, or batch is ambiguous. Auto mode: consent is scoped per write class
  (push ≠ reply ≠ resolve); re-confirm only the blocked action.
- **History-rewritten check:** if history was rewritten, re-check `$AHEAD`/`$BEHIND` before pushing.
- **Push once** (`git push` for merge; `git push --force-with-lease` for rebase/patch-replay).
  - **Non-fast-forward classification:** capture old upstream SHA, fetch; if still an ancestor of remote and
    `git cherry @{u} HEAD` prints no `-` line → inspect, merge, re-validate. Otherwise remote was rewritten → cherry-pick
    `<old-upstream>..HEAD` onto live tip, fast-forward push, repoint local branch (re-run Step 2.7 if
    `git diff --quiet <old-upstream> <live-tip>` is non-zero; merge commit in range or conflict → stop and surface).
- **Re-fetch unresolved GraphQL threads immediately before replying/resolving.** Match bot threads by
  `(path, finding title)`, never pre-push node IDs (bots retract and repost on push). **One bot triage round per push.**
- Post replies via `wk-gh` (canonical footer + pre-emit gate) + `wk-tone`; resolve worked threads via `wk-gh`'s
  `resolveReviewThread` mutation; **re-query after all resolutions**.
- **Pending-review replies:** on every status report, re-query `state` of any reply previously held in a pending review;
  once `SUBMITTED`, react and resolve in the same turn, unasked.
- Sync PR description via `wk-commit` PR Sync (preserve human-ticked checkboxes). Draft + all reviewer threads resolved
  → `gh pr ready "$PR_NUMBER"`.

## Step 8: Post-Push Test-Merge, CI & Re-Poll (Max 3 Loops)

1. **Post-push test-merge conflict check:** run `git merge --no-commit --no-ff "origin/$BASE"` (`git merge --abort`
   after); clean → note clean; conflicts → ask whether to resolve.
2. Start CI watch on pushed HEAD in the same turn; stop and report if red/canceled.
3. **Post-CI state re-check:** once CI is terminal, re-query `gh pr view --json state,mergeStateStatus`:
   - `MERGED` → hand off to `wk-pr-merge` post-merge steps (never integrate again).
   - `DIRTY` / `BEHIND` → loop Step 2 once more.
4. On green CI, re-run Step 3 across all 3 surfaces (bots re-review every push). New unresolved findings → loop
   Steps 4–8 (max **3 loops**).
5. Verify remote `headRefOid` == pushed SHA and CI terminal green, then emit **per-stage final report** (one line per
   stage; note skipped stages explicitly, never omit):
   ```text
   Updated `<branch>` onto `origin/<base>`:
   - heads: `<before>` → `<after>`; base `origin/<base>` @ `<base-sha>`
   - strategy: <merge|patch-replay|rebase|up-to-date>
   - conflicts: <count or none>
   - validation: <suite/lint outcome or skipped reason>
   - threads: <resolved/deferred/open counts>; PR #<n> synced and pushed
   ```
