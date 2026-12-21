# wk-pr-review

> Adversarial PR code review with `light`/`medium`/`heavy` modes, empirical claim verification, GraphQL thread
> deduplication, bot-finding validation, strict fail-closed approval gating, and pending GitHub review posting.

**Version:** `2026.12.21-082123`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr-review [light\|medium\|heavy] [approve] [<pr-number-or-url>] [focus...]` |
| Model-invocable | Automatic on: "review this PR", "do a PR review", or "review and approve PR" |

## How It Works

```mermaid
flowchart TD
    A[Parse mode + approve + focus] --> B[Phase 1: Context, claim ledger, arch/design triggers]
    B --> C[Phase 2: GraphQL thread fetch, dedupe, bot queue]
    C --> D[Phase 3: Empirical verification + wk-adversarial-review]
    D --> E[Phase 4: Compose hunk-validated inline comments]
    E --> F{approve token + all gates pass?}
    F -->|no| G[Phase 5: POST pending review — omit event]
    F -->|yes| H[Disable auto-merge if comments exist → submit APPROVE]
    G --> I[Print exact posted body in terminal]
    H --> I
```

## Key Rules & Capabilities

- **Review modes:** `light` (static + one targeted run per finding), `medium` (default, full adversarial harness), and
  `heavy` (explicit user confirmation required; local-only, never deploys or touches production).
- **Strict fail-closed approval:** requires the literal `approve` token in the current task, live re-query of
  `headRefOid`, required checks, and `autoMergeRequest`, and disables auto-merge before approving whenever actionable
  comments exist.
- **Empirical claim verification:** replays logic, concurrency, guard, and environment claims; un-run reasoning
  downgrades to `question:`.
- **Thread deduplication & bot validation:** queries GraphQL `reviewThreads` to avoid duplicate comments, validates
  active bot findings (`Confirmed`/`Refuted`/`Inconclusive`), and never resolves threads without consent.
- **Severity & payload hygiene:** uses `concern:`/`suggestion:`/`question:`/`praise:`, skips lintable nits, attributes
  agent evidence, wraps hostile payloads in code spans, validates `+`/context `RIGHT` diff hunk lines, posts via file
  payload, and prints the exact posted body.

## Integration Points

- [`wk-gh`](../gh/README.md) — org scoping, required-status rules, and canonical footers on body and inline comments.
- [`wk-adversarial-review`](../adversarial-review/README.md) — deep adversarial investigation in `medium`/`heavy` modes.
- [`wk-arch-review`](../arch-review/README.md) — topology and architecture review when architecture surfaces change.
- [`wk-design-review`](../design-review/README.md) — UX/UI/a11y consultation when design surfaces change.
