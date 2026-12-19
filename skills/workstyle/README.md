# wk-workstyle

> Unified universal code-quality, formatting, error-handling, and behavioral-first testing skill. Project config always
> wins; pairs with [`wk-workstyle-langs`](../workstyle-langs/README.md) for language idioms and shell/HTTP safety.

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-workstyle [scan\|check <path>]` |
| Model-invocable | automatic on any code write, edit, refactor, or pre-commit pass |

## How It Works

```mermaid
flowchart TD
    A[Step 0: Probe Repo Style Config] --> B[Smallest Complete Change]
    B --> C[Naming & Structure]
    C --> D[Async, Docs & Error Handling]
    D --> E[Behavioral-First Testing & Mutation Check]
    E --> F[Apply Auto-Fixes / Report Judgment Findings]
```

## Key Rule Areas

- **Project-config-wins probe** — detects `.editorconfig`, ESLint, Prettier, Ruff/Pyproject, RuboCop, golangci-lint,
  and rustfmt once per session; never overrides repo config or adds linter-disable directives.
- **Smallest complete change** — states `Building: ... Skipping: ...`, reuses existing helpers and stdlib before adding
  dependencies, and avoids unrequested fallbacks or abstractions.
- **Naming & structure** — semantic-accuracy naming gate across all scopes, 120-col wrap, guard clauses, max depth 3,
  ≤30–40 line functions, no multi-line/nested/in-argument ternaries, no boolean-trap params, Rule of Three deduplication.
- **Async, docs & error handling** — no temporal coupling or silent catches, WHY-only comments with mandatory
  stale-comment removal, raise-to-retry via class hooks, call-site fail-open rescues, and producer enumeration before
  remapping status codes.
- **Behavioral-first testing** — change classification, happy/sad/edge path mapping, real-framework fixtures, bounded
  waits, mutation verification (restored via file copy + `cmp`), and coverage as receipt.
- **Integrations** — invoked in [`wk-workflow`](../workflow/README.md) Phase 2/3, paired with
  [`wk-workstyle-langs`](../workstyle-langs/README.md) for language rules,
  [`wk-design-review`](../design-review/README.md) for CSS/design tokens, and [`wk-commit`](../commit/README.md) at
  commit boundaries.
