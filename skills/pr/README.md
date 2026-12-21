# wk-pr

> Full GitHub pull request authoring lifecycle — dynamic base detection, draft creation, fork CI gating, submitted
> self-review, CI polling, marking ready, stacking/splitting, and PR takeover.

**Version:** `2026.12.21-082123`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr [base-branch \| split <pr> \| takeover <pr> [--stack]]` |
| Model-invocable | Automatic on: "create a PR", "open a PR", "stack/split this PR", "take over PR", or "mark PR ready" |

## How It Works

```mermaid
flowchart TD
    A[Start] --> B[Step 1: Dynamic merge-base detection + scope]
    B --> C{Push remote is a fork?}
    C -->|yes| F[Green CI-only fork PR first]
    C -->|no| D[Step 2: gh pr create --draft --base BEST_BASE]
    F --> D
    D --> E[Step 3: Sync description + submitted COMMENT self-review]
    E --> G[Poll CI in background]
    G --> H[Step 4: Drift check + unresolved bot threads]
    H --> I[Step 5: Tick verified test-plan boxes + gh pr ready]
    I --> J[Dispatch wk-adversarial-review once before merge]
```

## Key Rules & Capabilities

- **GitHub routing & verified IDs:** every GitHub read/write routes through [`wk-gh`](../gh/README.md) using `<<'EOF'`
  heredocs. Every SHA, run ID, URL, and `$PR_NUMBER` comes from a command run in the current turn.
- **Dynamic base resolution:** computes the closest merge-base across default and open PR heads (`$BEST_BASE`) before
  creating a PR; `--base` is never hand-typed.
- **Draft-first & no early return:** opens every PR as `--draft` and continues through sync, self-review, CI polling,
  automated feedback triage ([`wk-pr-resolve`](../pr-resolve/README.md)), test-plan checkoff, and `gh pr ready`.
- **Submitted self-review:** posts one submitted `COMMENT` review (never pending, never scattered comments) with
  hunk-validated line anchors, explaining non-obvious design decisions and tradeoffs.
- **Adversarial review gates merge, not publish:** dispatches [`wk-adversarial-review`](../adversarial-review/README.md)
  once after marking ready; separates repo-enforced gates from skill conventions.
- **Stacking & splitting:** enforces the 5 split invariants (functional equivalence, isolation, stack-order coherence,
  description completeness, reviewer digestibility), drafts the original PR before splitting, caps stacks at ≤5
  children, and derives merge order strictly from `baseRefName`.
- **PR takeover:** enforces no self-approval, `Co-Authored-By` trailers per [`wk-commit`](../commit/README.md),
  auto-switch to stack mode above 30% diff growth, and a pre-work commit signature gate.

## Integration Points

- [`wk-gh`](../gh/README.md) — org scoping, heredoc safety, and canonical footers for all GitHub writes.
- [`wk-commit`](../commit/README.md) — conventional titles, atomic fix commits, and `Co-Authored-By` trailers.
- [`wk-pr-resolve`](../pr-resolve/README.md) — drift checks and unresolved thread resolution.
- [`wk-adversarial-review`](../adversarial-review/README.md) — single pre-merge completion gate after `gh pr ready`.
- [`wk-workflow`](../workflow/README.md) — full implementation flow during PR takeovers.
- [`wk-tone`](../tone/README.md) — voice for takeover handoff comments.
