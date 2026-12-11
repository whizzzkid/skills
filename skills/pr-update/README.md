# wk-pr-update

> Bring a PR branch up to date with its base using merge by default,
> patch-replay for a large draft, or rebase on explicit opt-in — with conflict
> resolution, re-validation, and remote-history-safe publishing.

**Version:** 2026.12.11-203621

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr-update [base-branch]` |
| Model-invocable | Automatic on: "update PR", "rebase on main", "sync with base", "pull in latest from main", or when CI surfaces a base-branch conflict |

## How It Works

```mermaid
stateDiagram-v2
    [*] --> Preflight
    Preflight --> Abort: dirty tree (auto mode)
    Preflight --> DetectBase: clean tree
    DetectBase --> AlreadyUpToDate: BEHIND == 0
    AlreadyUpToDate --> [*]
    DetectBase --> ChooseStrategy: BEHIND > 0
    ChooseStrategy --> Merge: default or ready PR
    ChooseStrategy --> Rebase: explicit linear history
    ChooseStrategy --> PatchReplay: draft and AHEAD >= 5
    Merge --> ConflictLoop: conflicts
    Rebase --> ConflictLoop: conflicts
    PatchReplay --> ConflictLoop: patch fails
    Merge --> ReValidate: clean
    Rebase --> ReValidate: clean
    PatchReplay --> ReValidate: applied
    ConflictLoop --> ReValidate: resolved
    ConflictLoop --> Reset: unresolvable
    Reset --> [*]
    ReValidate --> Push: tests pass
    ReValidate --> Reset: regression + user aborts
    Push --> MergeRemote: non-fast-forward after merge
    Push --> Replay: remote rewritten
    Replay --> Push: tree unchanged
    Replay --> ReValidate: tree changed
    MergeRemote --> ConflictLoop: conflicts
    MergeRemote --> ReValidate: merged cleanly
    Push --> SyncPR: success
    SyncPR --> CIRecheck: CI terminal
    CIRecheck --> Report: clean
    CIRecheck --> [*]: PR merged, hand off to pr-merge
    CIRecheck --> DetectBase: base moved, integrate again
    Report --> [*]
```

## Noteworthy

- **Merge is the default:** It preserves commit SHAs and review anchors. A large
  draft may use patch-replay; rebase requires explicit linear-history opt-in.
- **Push mode follows strategy:** Merge uses normal `git push`. Rebase and
  patch-replay rewrite history and therefore use `--force-with-lease`; plain
  `--force` is forbidden.
- **A remote advance after the local merge is integrated, not overwritten:**
  Fetch and inspect the remote-only commits, merge the fetched SHA, rerun the
  full validation stage, then retry a normal push.
- **A rewritten remote gets a replay, not a merge:** when the old upstream is no
  longer an ancestor of the fetched remote (stack tooling rewrote the layer
  after its parent merged), only the unpushed commits are cherry-picked onto
  the live tip and pushed as a fast-forward; a `gh stack` layer propagates
  base changes through `gh stack sync` rather than a merge.
- **Worktree-bound commit hooks pin every stack layer to one worktree:** When
  commit hooks run through a container mounting a single worktree, each layer is
  committed from that worktree (patch, detach the sibling, switch, apply, commit,
  merge upward), because a sibling-worktree commit cannot find the container.
- **A partially rebased stack is repaired with merges, not a force-push:** when
  lower layers were rebased while upper layers kept merge history, each rebased
  layer is proven content-identical apart from the base, merged upward taking
  the upper side on add/add conflicts, and checked by diff equality before a
  fast-forward push.
- **Merge state is re-checked after CI, not assumed:** once CI on the integrated head is terminal, the PR's state
  and merge status are re-read. A busy base can make it conflicted again, and a PR merged mid-watch hands off to
  [`wk-pr-merge`](../pr-merge/README.md) instead of being integrated again.
- **Sequential identifiers are reconciled before integration:** Compare new
  allocations on both histories and move the branch-owned artifact to the next
  free identifier before textual conflict resolution.
- **Behavior-preservation check supplements test passing:** After integration, every removed line is scanned
  for env lookups, fallback chains, rescue clauses, and guards. Tests passing proves new paths work; this
  scan proves old paths weren't silently dropped.
- **Base-bumped pins are checked tree-wide:** When the base changed a pinned version, tag, or digest, the whole
  integrated tree is grepped for the old value. A textual merge only sees overlapping hunks, so a branch-side copy
  of the old pin elsewhere merges clean and would otherwise ship stale.
- **Verification requests measure, never regenerate:** "Confirm nothing broke" re-asserts the last capture run's
  measured properties read-only. Captures are regenerated only when a measured value changed, and existing evidence
  is copied aside before any overwriting run.
- **Dirty tree aborts in auto mode:** The skill requires a clean working tree. Auto mode defaults to abort
  rather than stashing changes on the user's behalf — that mutation is outside the autonomy budget.
- **Invoked by [`wk-pr-resolve`](../pr-resolve/README.md) Step 2:** Rather than inline merge/rebase logic, [`wk-pr-resolve`](../pr-resolve/README.md) delegates
  base-branch integration here so the strategy heuristics and safety nets apply consistently everywhere.
- **[`wk-refactor`](../refactor/README.md) fires after every successful
  integration:** Immediately after integration, the refactor audit runs to catch
  behavior that was dropped by conflict resolution before the PR is pushed.
