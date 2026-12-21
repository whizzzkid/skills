# wk-adversarial-review

> Single pre-merge adversarial review gate — deterministic sweeps, fresh zero-context adversarial subagent,
> per-blocker skeptic refutation, `.review-playground/` reproduction, mutation testing, and SHA-cached clearance.

**Version:** `2026.12.21-082123`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-adversarial-review [base-branch]` |
| Model-invocable | Automatic once per change at the pre-merge completion gate after `gh pr ready` |

## How It Works

```mermaid
flowchart TD
    A[Step 1: Resolve dynamic base + surface map] --> B[Step 2: Mechanical sweeps]
    B --> C[Step 3: Fresh zero-context adversarial subagent]
    C --> D[Fresh skeptic subagent per blocker]
    D --> E[Step 5: Playground reproduction + mutation testing]
    E --> F{Step 6: Verdict?}
    F -->|clear| G[Write .review-playground/.cleared-SHA.json]
    F -->|blocked| H[Step 7: Scope off-ramp + atomic fixes + sibling grep]
    H -->|delta re-verify, max 3 cycles| E
```

## Key Rules & Capabilities

- **Clear lineage & SHA cache:** publishing is ungated, merging is gated once per change via
  `.review-playground/.{cleared,blocked}-{HEAD_SHA}.json` (git-excluded via `.git/info/exclude`); user waivers are
  final for the session.
- **No docs-only exemption:** docs, specs, skills, and scripts undergo the same mechanical sweeps and adversarial
  checks.
- **Fresh subagent + skeptic per blocker:** pipes raw `git diff` into a zero-context subagent, probes fail-safe
  policies past their entry point (raise path, memoization, downstream sites, noise filters), and dispatches a fresh
  skeptic to refute each blocker.
- **Scoped playground & safe mutation testing:** reproduces runtime claims in `.review-playground/` (else downgrades to
  `question`), scopes local runs to changed examples, and restores mutants from pre-mutation file copies (never VCS).
- **Gate, not actor:** never pushes, edits PRs, or posts comments; stacked PRs run once cumulatively and record
  verdicts for every covered layer head; caps fix loops at 3 cycles with a scope off-ramp.

## Integration Points

- [`wk-pr`](../pr/README.md) — dispatches this gate once after marking a PR ready; handles stack propagation on fixes.
- [`wk-pr-merge`](../pr-merge/README.md) — consumes `.cleared-{HEAD_SHA}.json` clearance lineage before merging.
- [`wk-pr-review`](../pr-review/README.md) — consumes existing clearance or dispatches in `medium`/`heavy` review modes.
- [`wk-arch-review`](../arch-review/README.md) — consulted once when architecture surfaces change.
- [`wk-commit`](../commit/README.md) — atomic commits for blocker fixes in the caller's fix loop.
- [`wk-workstyle`](../workstyle/README.md) — fail-open call-site rescue rules checked on fail-safe policies.
