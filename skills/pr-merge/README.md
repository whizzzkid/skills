# wk-pr-merge

> Verify 5-point pre-merge readiness, safely retarget stacked child PRs, select the ruleset-allowed merge method, and
> merge cleanly via explicit `--repo`.

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr-merge [<pr-number-or-url>] [--keep-branch]` |
| Model-invocable | Disabled (`model-invocable: false`) — requires explicit user invocation |

## How It Works

```mermaid
flowchart TD
    A[Step 1: Resolve PR + explicit owner/repo] --> B[Step 2: 5-point pre-merge gate]
    B --> C{All 5 gates pass?}
    C -->|no| D[Stop or route to wk-pr-resolve / wk-adversarial-review]
    C -->|yes| E[Step 3: Re-resolve remote state]
    E --> F[Retarget open stacked child PRs + re-query confirm]
    F --> G[Select merge method from ruleset: squash > rebase > merge]
    G --> H[gh pr merge --delete-branch --repo owner/repo]
    H --> I[Step 4: Surface deferred follow-ups]
```

## Key Rules & Capabilities

- **Explicit user invocation only:** `model-invocable: false` prevents autonomous merges without user direction.
- **Explicit `--repo {owner}/{repo}`:** forces API merge and avoids local checkout failures across every read,
  retarget, and merge command.
- **5-point pre-merge gate:** verifies live required CI on current `headRefOid`, approved reviews (surfacing bot-only
  approvals), resolved non-self-review blocker/major GraphQL threads, no unchecked non-deferred test-plan items, and
  [`wk-adversarial-review`](../adversarial-review/README.md) clearance or explicit waiver.
- **Safe stacked-PR retargeting:** retargets open child PRs onto the parent's base *before* `--delete-branch` and
  re-queries to confirm; an unconfirmed retarget is a hard stop.
- **Ruleset-driven merge method & multi-PR consistency:** selects the first allowed method (`squash > rebase > merge`)
  from active repo rulesets, re-resolves remote state at every mutation boundary, and confirms one policy/order before
  multi-PR merges.

## Integration Points

- [`wk-gh`](../gh/README.md) — org scoping, ruleset inspection (`allowed_merge_methods`), and GraphQL queries.
- [`wk-pr-resolve`](../pr-resolve/README.md) — resolves any open blocker/major review threads found during Step 2.
- [`wk-adversarial-review`](../adversarial-review/README.md) — provides the `.cleared-{HEAD_SHA}.json` lineage
  consumed at Step 2.
- [`wk-workflow`](../workflow/README.md) — return target when unmatched new work lacks clearance.
