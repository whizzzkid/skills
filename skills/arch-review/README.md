# wk-arch-review

Critical review and authoring of software architecture documents, specs, RFCs,
ADRs, implementation plans, and delivery estimates. Surfaces SPOFs, unhappy
paths, hidden assumptions, and scaling/security risks across eight lenses,
verifies executable logic empirically, and builds an optional self-contained
HTML failure-injection playground.

**Version:** `2026.12.21-082123`

## Trigger

- Reviewing or authoring an architecture doc, spec, RFC, ADR, HLD/LLD, or
  implementation plan
- Evaluating topology changes, trust boundaries, public APIs, or migrations
- Reviewing delivery estimates for feasibility and risk
- Auto-invoked by [`wk-pr-review`](../pr-review/README.md) and
  [`wk-docs`](../docs/README.md) when a diff or draft is architecture-bearing

## Key Phases

```mermaid
flowchart TD
    A["Resolve input<br/>REVIEW, WRITE, or PLAYGROUND"] --> B["Gather Context Block<br/>verify primary sources"]
    B --> C["Eight Lenses A-H<br/>plus empirical logic pass"]
    C --> D["Findings report or spec<br/>with document-quality gate"]
    D --> E{"Playground<br/>requested?"}
    E -->|yes| F["Self-contained HTML<br/>failure-injection playground"]
    E -->|no| G["Done"]
    F --> G
```

## Analysis Lenses

Eight lenses addressed in every review (clean lenses state why):

| Lens | Focus |
|------|-------|
| A — SPOFs | Primary-only datastores, single queues/caches, DNS, schedulers, control planes |
| B — Unhappy Paths | Timeouts, queue overflow, split-brain, failed rollbacks, retries, idempotency |
| C — Assumptions | Explicit and unstated assumptions tagged Verified / Unverified / Risky |
| D — Scalability | 10×/100× bottlenecks, hot partitions, O(n²), pool exhaustion, fan-out |
| E — Security | Trust boundaries, authn/authz, PII/secrets exposure, SSRF/injection, blast radius |
| F — Operability | Metrics/traces/logs, graceful degradation, zero-downtime rollback, kill switches |
| G — Cost | Always-on compute, cross-AZ/region egress, retention growth, cost ceilings |
| H — Delivery Risk | External deps, unproven tech, phased milestones, riskiest-assumption slice |

## Hard Rules & Integration

- **Critique, never summarize:** every finding names failure mode, trigger,
  customer impact, concrete fix, and severity (`🔴`/`🟠`/`🟡`/`🟢`/`ℹ️`).
- **Primary-source rule:** summaries and meeting notes are leads, never
  citations; unread sources are marked **Unverified**.
- **Empirical pass:** executable logic (parsers, matchers, state machines) is
  tested with adversarial inputs and marked `PASS`/`FAIL` (else **Unverified**).
- **Playground:** self-contained HTML artifact via Antigravity `generative_ui`
  or standalone artifact with click-to-fail blast-radius visualization.
- **Scope boundary:** owns system architecture; [`wk-design-review`](../design-review/README.md)
  owns UX, visual, interaction, and accessibility design.
- **Related:** [`wk-docs`](../docs/README.md) (document formatting and RFC
  gate), [`wk-pr-review`](../pr-review/README.md), and
  [`wk-adversarial-review`](../adversarial-review/README.md).
