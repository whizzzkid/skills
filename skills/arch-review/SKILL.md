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
  version: '2026.12.21-082123'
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
- Scope: `wk-arch-review` owns system architecture; `wk-design-review` owns
  UX/visual/a11y. Mixed doc → review system layer here, delegate UI layer.

## Non-Negotiable Contract

1. **Mandatory trigger** on any arch-bearing artifact (spec, ADR, RFC, design
   doc, HLD/LLD, plan, topology change, trust boundary, public API, migration).
   Authoring counts. Detect:
   `git diff --name-only "$BASE...HEAD" | grep -qiE 'docs/(specs?|adr|arch|design|rfc|plans?)/|architecture|design|spec|rfc|adr'`.
2. **One dispatch per artifact version.** Record clearance at
   `.review-playground/.arch-cleared-{SHA}.json`; all other callers read that
   record rather than re-running.
3. **Re-review only on change.** Artifact unchanged → print the existing
   record. Changed → run one delta-scoped re-review.
4. **Only this skill satisfies the gate** — general subagents skip the Eight
   Lenses and do not clear the gate.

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
  recommendation or security/compliance conclusion rests on before the draft or
  findings are complete — **never at the merge gate**.
  - Tool/subagent summaries drop qualifiers; security nuance lives in sources.
  - Contradicts or overstates source → correct it. Unread → mark **Unverified**.
    A linked citation proves existence, not accuracy.
  - WRITE mode: re-anchor meeting claims to primary sources or open questions;
    never name speakers, quote attendees, or link private notes in shared docs.

## Step 3: Critical Analysis — Eight Lenses

Address every lens; if clean, state `"none observed — <reason>"`.

- **A · SPOFs** — primary-only DBs, single queues/brokers, shared caches,
  DNS/TLS, schedulers, single-region control planes, auth monoliths, single
  secrets store/KMS, single CI/CD pipeline. Ask: "Down 5 min? 30 min?
  Permanently?"
- **B · Unhappy Paths** — timeouts, partial failures, queue overflow past
  retention, split-brain, split deploys (v1/v2 coexistence), **migration
  failure** (resumable, reversible, idempotent?), failed rollbacks,
  duplicate/out-of-order delivery, clock skew. Demand retry budgets, backoff +
  jitter, circuit breakers, idempotency keys, dead-letter queues.
- **C · Assumptions** — enumerate explicit and unstated assumptions; tag
  `Verified` / `Unverified` / `Risky`.
  - **Settled-vs-pending check:** for every value in a settled / resolved /
    "pin exactly" section, grep the whole document set for that value or
    concept marked pending / `TBD` / unresolved — any hit is a finding; leave
    the cell unresolved and name the resolving item.
  - **Single-literal consistency:** reject consistency assertions whose two
    sides trace to the same literal (comparing a guess to a copy of itself).
    Demand derivations from the named source of truth over restated literals.
  - **Verify config/frontmatter dispatch:** when a doc claims config or
    frontmatter (file-scope, routing, dispatch metadata) gates behavior, read
    the runtime engine to confirm it actually consumes that field; otherwise
    mark the claim **Unverified**.
- **D · Scalability** — 10×/100× bottlenecks, hot partitions/keys, O(n²) loops,
  pool/thread exhaustion, thundering herds, fan-out & **write amplification**
  (1 logical write → N physical writes/index updates), unbounded queues,
  replica lag tolerance.
- **E · Security** — trust boundary crossings, authn/authz enforcement,
  secrets/PII in logs/caches/queues/URLs/metrics, SSRF/injection,
  **confused-deputy** / IDOR (acting on caller-supplied IDs without authz),
  least privilege, encryption in transit/at rest, compromised-service blast
  radius.
- **F · Operability** — metrics/traces/logs per failure mode, **SLOs with error
  budgets** (alerts tied to error budgets, not raw metrics), graceful
  degradation, zero-downtime deploy/rollback/re-deploy, schema compatibility,
  kill switches, bounded runbooks.
- **G · Cost** — always-on compute for bursty load, cross-AZ/region egress,
  **cold-data storage class** & unbounded retention (paying premium for cold
  data), per-request unit economics at scale, cost ceilings and spend alerts.
- **H · Delivery Risk** — critical-path external deps, unproven tech, phased
  shippable milestones, minimum viable slice for the riskiest assumption,
  **bottom-up vs. top-down estimate audit** (task-derived vs. wishful; surface
  padding/optimism and longest-pole task), single-expert bottlenecks.

### Empirical Pass on Executable Logic

- **HARD RULE:** Lens findings on executable logic (parsers, matchers, graders,
  rule engines, state machines) are hypotheses, not conclusions.
- Drive the real implementation with adversarial inputs (boundaries, malformed
  syntax, empty/oversized payloads, concurrency) and record `PASS`/`FAIL`. Mark
  untested logic findings **Unverified**.

## Step 4: Output & Document-Quality Gate

- **Quality gate** (format per `wk-docs`):
  - YAML frontmatter: `title`, `type`, `status`, `author`, `created`,
    `last_updated`, `epic` (ticket URL), `reviewers`, `labels`, `related`
    (`{title, path-or-url}`).
  - Diátaxis separation (explanation / reference / guide) with a "How to read
    this doc" note; one high-level diagram + focused detail diagrams per block.
  - Resolvable internal links & verified ticket refs (`TBD` for unwritten
    artifacts); no fabricated sizing unless user-supplied.
  - **Incorporate findings without asking** when editing a target doc, then
    present the summary.
- **REVIEW** (`arch-review-<slug>.md`): **No padding, no hedging.** Quote the
  document location for every finding.
  - **No blast-radius pre-judgment:** the Executive Summary derives blast
    radius strictly from Eight-Lens findings (SPOFs, assumption failures,
    delivery risk) — never pre-judge it from diff size or `"doc-only"`.

### Findings Report Template

```markdown
# Architecture Review: <System Name>
**Reviewer role:** Distinguished Engineer · **Date:** <YYYY-MM-DD> · **Doc:** <path/URL @ rev>

## Context Block
- **Scale / Top-3 Quality Attrs / Env / Hard Constraints / Timeline**

## Executive Summary
<3–5 sentences: verdict, blast radius from lens findings, single biggest risk.>

## Critical Findings
#### [🔴 Critical] <finding title>
- **Lens:** <A–H> · **Where:** <section / line / component>
- **Problem:** <what is wrong and why it matters>
- **Failure mode:** <what breaks, trigger, customer-visible impact>
- **Recommendation:** <concrete change — "Do X because Y">
- **Effort:** <Hours | Days | Weeks> — <one-line rationale>
<repeat severity-ordered: 🔴 Critical · 🟠 High · 🟡 Medium · 🟢 Low · ℹ️ Info>

## Underlying Assumptions
| Assumption | Status | Risk if wrong |
|------------|--------|---------------|
| <assumption> | Verified / Unverified / Risky | <impact> |

## SPOF Map
- **<component>** — blast radius: <impact> · mitigation: <fix>

## Prioritised Actions
> Ordered by risk-reduction ÷ effort.
1. <action> — addresses <finding(s)> — effort <Hours|Days|Weeks>

## What the Design Gets Right
<short, honest acknowledgement of sound choices>
```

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
