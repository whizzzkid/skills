# wk-pr-resolve

> Sync an existing PR branch with its base and resolve review comments end to end — conflict resolution, 3-surface
> comment triage, consult-first batching, atomic commits, thread resolution, and post-push CI/comment re-polling.

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr-resolve [pr-number-or-url \| base-branch]` |
| Model-invocable | Automatic on: "resolve PR comments", "address feedback", "update PR", "merge in main", or "sync with base" |

## How It Works

```mermaid
flowchart TD
    A[Step 1: Clean tree + START_SHA + PR state] --> B[Step 2: Unconditional base sync]
    B --> C[Sequential ID pre-flight + merge / patch-replay / rebase]
    C --> D[Re-validate + behavior-preservation diff]
    D --> E[Step 3: Fetch all 3 comment surfaces]
    E --> F[Step 4: Batch-triage + reproduce bot/external findings]
    F --> G[Step 5: Consult-first partition — obvious vs judgment]
    G --> H[Step 6: Atomic commits + sibling grep]
    H --> I[Step 7: Push once + re-fetch threads + reply & resolve]
    I --> J[Step 8: Watch CI + re-poll comments — max 3 loops]
```

## Key Rules & Capabilities

- **Unconditional branch sync first:** integrates base changes before comment triage — merge by default (`<5` ahead
  or ready PR), patch-replay (`≥5` ahead + draft), or `rebase --onto` (explicit opt-in / merged parent), with
  `--force-with-lease`, sequential ID collision pre-flight, manual conflict resolution (never trusting `git rerere`),
  lockfile regeneration, and a `$START_SHA..HEAD` behavior-preservation diff.
- **All 3 comment surfaces:** fetches inline GraphQL `reviewThreads`, review summary bodies, and issue comments every
  run, excluding own self-review threads except external replies and reviewer-era threads.
- **Consult-first batch triage:** triages every comment and reproduces bot/external findings as hypotheses before
  editing, partitioning into `obvious-fix` and `judgment-required` buckets.
- **Evidence-first replies & safe resolution:** leads replies with what changed + commit SHA (banning sycophantic
  openers), re-fetches threads immediately before replying/resolving, matches bot threads by `(path, finding title)`,
  and resolves only worked threads.
- **Post-push CI & comment re-poll:** watches CI on the pushed HEAD and re-polls all comment surfaces once green,
  capped at 3 loops.

## Integration Points

- [`wk-gh`](../gh/README.md) — org scoping, GraphQL queries, and canonical footers on all outbound comments.
- [`wk-commit`](../commit/README.md) — atomic commits per triage unit, `Co-Authored-By`, and PR description sync.
- [`wk-tone`](../tone/README.md) — voice for human-facing review replies.
- [`wk-workstyle`](../workstyle/README.md) — error-handling producer audits when changing status/error semantics.
- [`wk-pr`](../pr/README.md) — `gh stack sync` propagation when updating stacked PRs.
