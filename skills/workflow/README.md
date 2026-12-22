# wk-workflow

> End-to-end development workflow orchestrator — grill & plan, branch/OSS pre-flight, atomic commits, full-gate
> testing, refactor & deletion-safety scan, PR, adversarial review, CI fix loop, review resolution, and docs audit.

**Version:** `2026.12.22-093114`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | not directly invocable |
| Model-invocable | automatic on every development task that produces code changes, commits, or a PR |

## How It Works

```mermaid
flowchart TD
    A[Phase 1: Grill & Plan] --> B[Phase 2: Implement]
    B --> B1[Per unit: tests → wk-workstyle → wk-docs → wk-commit]
    B1 --> C[Phase 3: Test — happy / sad / edge]
    C --> C1[Phase 3.5: Refactor & Deletion-Safety Scan]
    C1 --> C2[Phase 3.6: Frontend Live Preview if UI]
    C2 --> P[Phase 5: wk-pr]
    P --> R[Phase 5.5: wk-adversarial-review]
    R -->|blocked| F[Fix via wk-commit]
    F --> R
    R -->|clear| CI[Phase 6: CI Fix Loop — max 3]
    CI --> RES[Phase 6.5: wk-pr-resolve]
    RES --> D[Phase 7: wk-docs Audit]
```

## Key Principles & Gates

- **Complements Antigravity native commands** — pairs with `/grill-me`, `/plan`, `/goal`, and `/learn` while adding
  hard engineering gates (simplest-viable scope, fix-warranted gate, overlapping PR check, approval before edits).
- **Scoped searches & env hygiene** — keeps `find`/`grep`/`rg` inside the project root with ≥2 filters, never echoes
  secret-shaped env vars, and stops stale-credential auth retry loops after one fingerprint check.
- **Unconditional branch & upstream OSS pre-flight** — always cuts a feature branch from `origin/<default>` before the
  first edit and opens a PR via [`wk-pr`](../pr/README.md) for all changes (direct-to-default only on explicit user
  request); reads contributor guides and searches existing issues/PRs on public upstream repos.
- **Atomic step loop** — each logical unit runs tests, [`wk-workstyle`](../workstyle/README.md) (plus
  [`wk-workstyle-langs`](../workstyle-langs/README.md)), [`wk-docs`](../docs/README.md), and
  [`wk-commit`](../commit/README.md).
- **Refactor & deletion-safety scan** — two-axis diff on movement-dominated diffs, `--theirs`/`--ours` conflict audit,
  and running callers' test suites when refactoring shared symbols.
- **PR, adversarial review & CI loop** — always opens/updates a PR via [`wk-pr`](../pr/README.md), gates merge on
  [`wk-adversarial-review`](../adversarial-review/README.md), watches CI to green, resolves threads via
  [`wk-pr-resolve`](../pr-resolve/README.md), and routes outbound GitHub writes through [`wk-gh`](../gh/README.md) and
  [`wk-tone`](../tone/README.md).
- **Architecture & merge handoffs** — schedules [`wk-arch-review`](../arch-review/README.md) for arch-bearing docs and
  hands off cleared PRs to [`wk-pr-merge`](../pr-merge/README.md).
