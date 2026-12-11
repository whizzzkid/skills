---
name: wk-pr-update
description: >-
  Update a PR branch with the latest from its base — merge by default (no
  force-push), patch-replay when ≥5 commits ahead, rebase only on explicit
  opt-in; resolves conflicts, re-validates, pushes, then syncs the description.
  Use for "update PR", "merge in main", "sync with base", or a CI
  base-branch conflict.
argument-hint: '[<base-branch>]'
allowed-tools:
  - Bash
  - Read
  - Grep
  - Glob
  - AskUserQuestion
  - Skill
  - "Bash(git:*)"
  - "Bash(gh pr view:*)"
  - "Bash(gh pr edit:*)"
  - "Bash(gh pr checks:*)"
  - Write
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: "2026.12.11-203621"
  internal: false
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# PR Update

## Hard Rules

1. **Never run on a dirty tree.** Stash or commit first; pre-flight refuses otherwise.
2. **Never force-push without `--force-with-lease`.** `--force` alone loses concurrent contributor work; lease aborts
   the push if the remote moved.
3. **Never silently drop commits.** Patch-replay must reproduce the branch's net diff exactly; if conflict resolution
   alters the diff, surface it before pushing.
4. **Never push without re-validation.** Branch must build + pass tests after integration, not before.
5. **Never skip PR description sync.** Updating the branch but leaving a stale PR body violates `wk-commit`'s PR Sync
   HARD RULE.
6. **All GitHub reads/writes follow [`wk-gh`](../gh/README.md).**
7. **Detect sequential identifier collisions before integration.** Compare new allocations on both histories; never
   leave a same-ID conflict for the merge.

## Stage 0: Pre-flight

Reject dirty tree (auto mode → abort); otherwise offer (a) stash, (b) commit via `wk-commit`, (c) abort. Capture
`$START_SHA` for safety net.

## Stage 1: Detect base, fetch, compute commit count

Validate PR is OPEN. Base: argument > PR base > repo default. Fetch and compute `$AHEAD`/`$BEHIND`. `$BEHIND == 0` →
exit early, already up to date. Then, before Stage 2:

- **Sequential identifier collision pre-flight:** compare artifacts introduced on each side since the merge base for
  every repository-wide sequential namespace (architecture decisions, migrations, schema identifiers, the repository's
  equivalents). Same identifier allocated to different artifacts → rename the branch-owned artifact to the next free
  identifier across both histories; reconcile filenames, headings, links, indexes, and inline references before
  integration; commit the atomic rename via `wk-commit`, then run merge, rebase, or patch-replay from a clean tree.
  Ownership ambiguous → stop and ask which artifact may move; never resolve by taking one side of the later textual
  conflict.
- **Merge-aware `$AHEAD` recomputation:** HEAD already contains a base-branch merge → recompute against the most recent
  base-merge; recomputed `$AHEAD ≤ 5` → prefer merge over patch-replay. Details:
  [`references/merge-aware-recompute.md`](references/merge-aware-recompute.md).
- **Independently-merged parent detection:** stacked parents merged into base via separate PRs make any strategy replay
  the duplicated prefix (massive add/add conflicts). Compare files added on the branch since the fork point against
  files added on base since the fork. Significant overlap → identify the boundary commit (last parent-originated commit
  before this branch's own work) and set `STACKED_PARENT_DETECTED=true`; Stage 2 routes to `rebase --onto` (Stage 3b).
- **Stacked chains — work bottom-up:** update parent first, verify, then integrate into child. Rediscover the live stack
  after each parent update. Compare trees (`git diff --quiet <verified-tip> <live-tip>`) before redoing work — a
  stack-tool rewrite gives new SHAs over an identical tree.
  - **Commit hooks bound to one worktree (e.g. run through a devcontainer mounting a single path) → commit every
    layer from that worktree.** Save the change as a patch, `git switch --detach` any other worktree holding the layer,
    switch the bound worktree to it, apply, commit, merge upward; load that layer's DB schema before its specs. Or
    start the sibling's own stack (`wk-devcontainer`). (A sibling-worktree commit fails "Dev container not found".)
  - **Lower layers rebased, upper layers merge-based → repair with merges, never a force-push** (not a `gh stack`
    member — Stage 2). Prove each rebased lower layer content-identical apart from the base
    (`git diff <old-lower> <new-lower>` lists only base-side changes); merge it up, take the upper side (`--ours`) only
    on add/add conflicts over files the lower layer added; then require
    `diff <(git diff <old-upper> HEAD) <(git diff <old-lower> <new-lower>)` empty before a fast-forward push. Either
    proof fails → stop and surface. Read the PR timeline's `HeadRefForcePushedEvent` to learn who rewrote the layers.
    (Rebased copies share no merge base with the old commits, so lower-layer files an upper layer edited arrive as
    add/add; the upper side is safe only when the rewrite changed nothing but the base.)

## Stage 2: Choose integration strategy

**HARD RULE — merge is the default.** `< 5` ahead or ready-for-review PR → merge. `≥ 5` ahead + draft → patch-replay.
Independently-merged parent → rebase `--onto`. User asks for linear history → rebase (explicit opt-in only). Full table
with rationale: [`references/strategy-table.md`](references/strategy-table.md).

- **`gh stack` member (`gh stack view` lists the branch) → propagate via `wk-pr`'s stack rules, not a merge.** The
  tool's cascade rebase discards merge commits, so merge-based local history goes non-fast-forward at the next sync.

## Stage 3a: Merge strategy (default)

```bash
git merge "$BASE_REF"
```

Conflicts → Stage 4; clean → Stage 5. Record `strategy=merge`; Stage 6 uses a normal push and preserves both local and
remote history if the remote branch advances before that push.

## Stage 3b: Rebase strategy (explicit opt-in)

`git rebase "$BASE_REF"`. Merged-parent branches → `--onto` to skip already-merged commits; squash-merged parent →
cherry-pick instead. After `--update-refs`, verify HEAD before committing. Conflicts → Stage 4. Stacked-branch handling
and no-op detection: [`references/rebase-strategy-details.md`](references/rebase-strategy-details.md).

## Stage 3c: Patch-replay strategy (`$AHEAD ≥ 5`)

Snapshot the net diff against the OLD merge-base, reset to new base, apply as one integration commit listing original
SHAs in the body. Conflicts → Stage 4. Procedure and commit format:
[`references/patch-replay-strategy.md`](references/patch-replay-strategy.md).

- **Base already replaced most of the branch's code** (superseded takeover, long-stale PR) → rebuild from the new base
  and re-apply only the still-missing slice; never resolve conflicts through code the base replaced (re-litigates
  landed work). List every dropped superseded hunk before pushing (never-drop-commits rule).

## Stage 4: Conflict resolution loop

**HARD RULE — never trust a rerere-cached resolution.** Recreate and re-resolve by hand. Prefer branch intent unless
base supersedes it. Regenerate lockfiles/generated output last. Auto mode resolves only trivial conflicts; semantic
conflicts prompt. Procedure, lockfile handling, abort path:
[`references/conflict-resolution.md`](references/conflict-resolution.md).

## Stage 5: Re-validate

Build + test **after** integration; pre-integration validation does not transfer.

- **Dependency install pre-check:** diff the dependency lockfile between pre- and post-integration base; changed →
  install dependencies before the suite (else a "missing dependency" error masquerades as a regression).
- **Base bumped a pinned value → grep the whole integrated tree for the old value, not only conflicted files.** List
  the pins (versions, tags, digests) the base changed:
  `git diff "$(git merge-base "$START_SHA" "$BASE_REF")" "$BASE_REF"`. Then run
  `command grep -rnF -- '<old-value>' .` on the integrated head (rc 0 hit, 1 clean, ≥2 error); update every copy that
  must follow the base, leave intentional history (changelogs) alone. (A textual merge sees only overlapping hunks; a
  branch-side copy of the old pin outside them merges clean and ships stale.)
- Detect the test command from the signals in [`references/ecosystem-detection.md`](references/ecosystem-detection.md)
  (lockfile names, first hit wins, example invocations); run the suite plus type/lint checks if cheap.
- **"Confirm nothing broke" → measure read-only; never regenerate evidence first.** Re-assert the last capture run's
  measured properties (sizes, computed styles, state transitions, console errors) on the integrated head without
  writing files. Regenerate captures only when a measured value changed; copy existing evidence aside before any
  overwriting run. (A resolution that kept the branch side verbatim — `git diff --quiet "$START_SHA" HEAD -- <file>`
  rc 0 — is not a visual fix; an interrupted overwrite destroys verified evidence.)

Act on the outcome — take the first that matches:

1. All green → Stage 6.
2. Tests fail in code the integration touched → real regression: diagnose, fix on the integrated branch, re-validate.
   Never push a known-broken integration.
3. Tests fail in code unrelated to the integration → re-run on `$BASE_REF` to confirm; reproducible there → surface to
   the user but do not block the integration push.
4. No test command detected → note the gap, surface it to the user, proceed.

Validation surfaces a regression and user says "abort" → return the branch to its pre-integration state, retry after
fixing what broke it:

```bash
git reset --hard "$START_SHA"
```

**Behavior-preservation check:** diff `$START_SHA..HEAD` for removed env lookups, fallbacks, error handling, guards, and
spec blocks. Surface any removed behavior with no replacement; do not push until the user confirms. Scan categories:
[`references/behavior-preservation-check.md`](references/behavior-preservation-check.md).

## Stage 6: Push and sync PR description

Merge strategy → normal push. Rebase/patch-replay → `--force-with-lease`. Non-fast-forward → capture the upstream SHA,
fetch; still an ancestor of the remote and `git cherry @{u} HEAD` prints no `-` line → inspect, merge, re-validate;
else the remote was rewritten → rule below.
**HARD RULE:** after push, sync PR title/body via `wk-commit` PR Sync.
**HARD RULE:** preserve human-ticked test-plan checkboxes verbatim during the sync.
Push logic, remote-advance reconciliation, PR sync rules: [`references/push-and-sync.md`](references/push-and-sync.md).
- **Remote rewritten under unpushed commits → replay only those commits onto the live tip; never merge, never
  force-push.** (Observed: stack tooling rewrites a layer after its parent merges.) Cherry-pick
  `<old-upstream>..HEAD` onto the live tip, push as a fast-forward, repoint the local branch.
  `git diff --quiet <old-upstream> <live-tip>` non-zero → re-run Stage 5 before that push. Merge commit in the range or
  a cherry-pick conflict → stop and surface. (A merge reinstates the commits the rewrite discarded; a force-push
  discards the rewrite.) Commands: [`references/push-and-sync.md`](references/push-and-sync.md).
- **Re-check after CI goes terminal, before any merge-ready report.** Watch CI on the integrated head in the background,
  then re-query `gh pr view --json state,mergeStateStatus`: `MERGED` → hand off to `wk-pr-merge`'s post-merge steps,
  never integrate again; `DIRTY`/`BEHIND` → loop from Stage 1 once more. (A busy base moves while CI runs, and the user
  may merge the PR mid-watch.)

## Stage 7: Final report

Write one line per stage actually run; stage skipped (no PR, no test command, etc.) → say so on its line, never omit the
line. **Always name the branch head before and after, plus the base it landed on.**

> "Updated `feat/foo` onto `origin/main`:
> - heads: `<before>` → `<after>`; base `origin/main` @ `<base>`
> - strategy: patch-replay (7 commits → 1 integration commit)
> - conflicts: 2 resolved (auto: 1, asked: 1)
> - validation: 142/142 tests passing, typecheck clean
> - PR #NNN synced and pushed"

Routing with `wk-workflow`, `wk-pr`, `wk-commit`:
[`references/skill-coordination.md`](references/skill-coordination.md).

## Post-Completion

Invoke `wk-learn pr-update`.
