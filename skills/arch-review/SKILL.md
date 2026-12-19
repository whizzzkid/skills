---
name: wk-arch-review
description: >-
  Critique or author software architecture docs, specs, RFCs, ADRs, and plans.
  Surfaces SPOFs, unhappy paths, hidden assumptions, and scaling/security risks
  across eight lenses, verifies executable logic empirically, and builds an
  optional self-contained HTML failure-injection playground.
argument-hint: '[<doc-path-or-url> | write <topic> | playground]'
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-sol
---

# Architecture Review

Distinguished-engineer critique of architecture docs, specs, RFCs, ADRs, plans,
and delivery estimates. Output falsifiable findings plus an optional HTML
failure playground.

## Operating Stance

- **Critique, never summarize** — findings only; no paraphrase or praise.
- Every finding = **failure mode** + **trigger** + **customer impact** +
  **concrete fix** + **severity**. Ban vague "consider X."
- Severity: `🔴 Critical` · `🟠 High` · `🟡 Medium` · `🟢 Low` · `ℹ️ Info`.
- Quantify blast radius, latency, throughput, and cost. Keep one short "What
  the Design Gets Right" section; the rest is problems.

## Trigger & Scope

- **Mandatory** on arch-bearing artifacts (spec, RFC, ADR, design doc, HLD/LLD,
  plan, topology change, trust boundary, public API, migration); authoring
  counts. Detect:
  `git diff --name-only "$BASE...HEAD" | grep -qiE 'docs/(specs?|adr|arch|design|rfc|plans?)/|architecture|design|spec|rfc|adr'`.
- Re-review only on change (delta-scoped).
- Scope: `wk-arch-review` owns system architecture; `wk-design-review` owns
  UX/visual/a11y. Mixed doc → review system layer here, delegate UI layer.

## Step 1: Resolve Input

- **REVIEW** (default): file → read; URL → fetch; dir → scan
  `arch|design|spec|rfc|adr|plan|hld|lld`; none → ask once.
- **WRITE** (`write <topic>`): gather context (Step 2), author in Step 4 shape,
  self-review through all Eight Lenses before presenting.
- **PLAYGROUND**: reuse last review's findings, jump to Step 5.
- Extract system name, components, data flows, consistency model, tech stack,
  SLAs/SLOs, and **"Out of Scope"** items (always review — deferred decisions
  hide the costliest risks).

## Step 2: Context & Primary-Source Rule

- Extract from doc first; ask once only for absent material: scale (RPS, data
  volume, regions), top-3 quality attributes, deployment env, hard constraints
  (regulatory, budget, team), timeline. Record as **Context Block**; evaluate
  every finding against it.
- **HARD RULE — Summaries and meeting notes are leads, never sources.** Open
  the primary source (code, vendor docs, specs, tickets) behind every claim a
  recommendation or security/compliance conclusion rests on before finalizing.
  - Tool/subagent summaries drop qualifiers; security nuance lives in sources.
  - Contradicts or overstates source → correct it. Unread → mark **Unverified**.
    A linked citation proves existence, not accuracy.
  - WRITE mode: re-anchor meeting claims to primary sources or open questions;
    never name speakers, quote attendees, or link private notes in shared docs.

## Step 3: Critical Analysis — Eight Lenses

Address every lens; if clean, state `"none observed — <reason>"`.

- **A · SPOFs** — primary-only DBs, single queues/brokers, shared caches,
  DNS/TLS, schedulers, single-region control planes, auth providers. Ask: "Down
  5 min? 30 min? Permanently?"
- **B · Unhappy Paths** — timeouts, partial failures, queue overflow,
  split-brain, split deploys, failed rollbacks, duplicate/out-of-order delivery,
  clock skew. Demand retry budgets, backoff + jitter, circuit breakers,
  idempotency keys, dead-letter queues.
- **C · Assumptions** — list explicit and unstated assumptions; tag `Verified`
  / `Unverified` / `Risky`. Cross-check settled vs. pending values;
  self-referential assertions prove nothing.
- **D · Scalability** — 10×/100× bottlenecks, hot partitions, O(n²) loops,
  pool exhaustion, thundering herds, fan-out amplification, unbounded queues.
- **E · Security** — trust boundaries, authn/authz enforcement, secrets/PII in
  logs/caches/URLs/metrics, SSRF/injection/IDOR, least privilege, compromised-
  service blast radius.
- **F · Operability** — metrics/traces/logs per failure mode, actionable alerts,
  graceful degradation, zero-downtime deploy/rollback, schema compatibility,
  kill switches, runbooks.
- **G · Cost** — always-on compute for bursty load, cross-AZ/region egress,
  unbounded retention, per-request cost at scale, missing cost ceilings/alerts.
- **H · Delivery Risk** — critical-path external deps, unproven tech, missing
  milestones, unvalidated riskiest assumption (require minimum viable slice
  first), single-expert bottlenecks.

### Empirical Pass on Executable Logic

- **HARD RULE:** Lens findings on executable logic (parsers, matchers, graders,
  rule engines, state machines) are hypotheses, not conclusions.
- Drive the real implementation with adversarial inputs (boundaries, malformed
  syntax, empty/oversized payloads, concurrency) and record `PASS`/`FAIL`. Mark
  untested logic findings **Unverified**.

## Step 4: Output & Document-Quality Gate

- **Quality gate** (format per `wk-docs`): YAML frontmatter (`title`, `type`,
  `status`, `author`, `created`, `last_updated`, `reviewers`, `related`),
  Diátaxis separation, multi-level Mermaid diagrams, resolvable links (`TBD` for
  unwritten artifacts), no fabricated sizing, fold accepted findings directly.
- **REVIEW** (`arch-review-<slug>.md`): Header & Context Block → Executive
  Summary (3–5 sentences, biggest risk) → Critical Findings (severity-ordered:
  Lens, quoted location, Problem, Failure mode + trigger + impact, Fix, Effort)
  → Assumptions Table → SPOF Map → Prioritised Actions (risk-reduction × effort)
  → What the Design Gets Right.
- **WRITE:** Overview, Non-Goals, Constraints, Proposed Architecture (Mermaid),
  Decisions + Alternatives, Failure Modes, Scalability, Security, Observability,
  Rollout/Rollback, Open Questions, Delivery Phases. Self-review through all
  Eight Lenses before presenting.

## Step 5: Optional HTML Failure-Injection Playground

Offer when ≥4 components or non-obvious failure cascades:

- Self-contained HTML (`arch-review-<slug>-playground.html`, inline CSS/JS, zero
  external deps) via Antigravity `generative_ui` or standalone artifact.
- Store graph in `const NODES / EDGES / FINDINGS`. Required UI: architecture
  diagram, click-to-fail injection (downstream cascade in red), blast-radius
  sidebar, gotchas panel cycling findings by severity.
- Visually verify render (browser subagent or Chrome DevTools MCP).
