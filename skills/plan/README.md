# wk-plan

> Use when planning any non-trivial task — grills for ambiguities, researches the codebase in parallel, validates from multiple personas, and produces an explicitly-numbered, agent-parallelizable plan ready for [wk-workflow](../workflow/README.md) execution.

**Version:** `2026.12.31-225014`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-plan <task description>` |
| Model-invocable | automatic when [wk-workflow](../workflow/README.md) Phase 1 begins; or when the user says "plan this", "let's plan", "make a plan for…" |

## How It Works

```mermaid
flowchart TD
    A[Task received] --> B{Ambiguous?}
    B -- yes --> C[Step 0: Grill — AskUserQuestion, one at a time]
    C --> D{Resolved?}
    D -- no --> C
    D -- yes --> E
    B -- no --> E["Step 1: Research — gates + parallel agents<br/>overlapping open PR: absorb, stack, or independent?"]
    E --> F[Step 2: Multi-persona analysis<br/>Implementor · Reviewer · Security · Ops · Product]
    F --> G{Unresolved concerns?}
    G -- scope conflict --> C
    G -- missing step --> S
    G -- out of scope --> S
    S[Step 2.5: Simplest-viable scope gate<br/>drop unrequested mechanism · generality · hardening · breadth<br/>one-off task → runbook, not code] --> H
    H[Step 3: Draft plan with probes<br/>prefactor · intra-file · spec · capability · docs · tool parity · producer] --> I[Step 4: Validate<br/>requirements · agent-readiness · parallelism · commits · probes]
    I --> J{Flags raised?}
    J -- yes --> H
    J -- no --> K[Step 5: Present + wait for approval]
    K --> L{Approved?}
    L -- no --> H
    L -- yes --> M[Hand off to workflow for execution]
```

## Plan Format

Every plan produced by this skill uses explicit markers:

```
### Phase A: <Title>  [PARALLEL]

**Step A1**  [AGENT-READY]
- Goal: …
- Artifacts out: …
- Instructions: 1. … 2. …
- Commit after: feat(scope): message
```

| Marker | Meaning |
|---|---|
| `[PARALLEL]` | All steps in this phase run concurrently |
| `[SEQUENTIAL]` | Each step waits for the previous |
| `[AGENT-READY]` | Agent can complete autonomously |
| `[AGENT-GUIDED]` | Agent executes, reports back before continuing |
| `[HUMAN-IN-LOOP]` | User decision required before step completes |

## Research Gates

Before agent dispatch, clear these gates in order:

- **Jira ticket pre-flight** — resolve ticket status before any exploration.
- **User-provided artifacts first** — read URLs, PRs, files, build IDs, or stack frames before spawning agents.
- **MCP-before-client check** — prefer MCP for interactive third-party calls when available.
- **Overlapping open PR question** — when research finds an open PR on the same tables, schema, or hot path, ask once
  whether to absorb it (via [wk-pr-takeover](../pr-takeover/README.md)), stack on it, or stay independent before any
  design work; a stalled draft is offered for absorption first.
- **Same-team prior art before infra options** — the prior-art agent searches the owning team's other repos for the
  same capability (job runner, scheduler, auth); the plan aligns with a sibling's solution or says why not before
  proposing new infrastructure or filing provisioning requests.
- **Research held apart from design** — a mid-plan scope change re-runs only design and validation on the held
  findings, re-researching just the surface the change adds.

## Planning Probes

Run these probes during research and validation:

- **Entry points** — keep an in-flow feature in that flow. Add a separate command, flag or alias only on request.
- **Prefactor probe** — lift shared logic before adding a new caller of an existing pattern.
- **Intra-file duplication probe** — grep large mixed-content files before adding a new block.
- **Spec pre-flight** — extend an in-flight spec on an open PR before creating a new one, unless the overlap
  question chose otherwise.
- **New-capability probe** — add a mode to an existing skill before scaffolding a standalone skill.
- **Rule-set doc sync probe** — sync authoring guides that enumerate rule counts.
- **Tool-swap flag-parity probe** — verify replacement tool defaults and flags.
- **Producer-audit probe** — audit upstream producers before switching from named-file lookup to directory scan.
- **Frequency probe** — ask how often a task runs before planning new code for it; a once-or-twice task on machines
  the user controls gets copy-paste runbook steps (back up, verify, then delete), and automation is planned only for
  tasks that repeat, run unattended, or are error-prone enough to need a test.
- **Default-flip probe** — before recommending a flip of a library default (especially one that keeps or discards
  data), grep the library's README and source for internal consumers; state any found, else keep the user's design.
- **Vendor configuration** — confirm the exact value shape against documented field limits or an authorized
  non-production save. If neither establishes acceptance, ask before implementation.
- **Secret-ownership probe** — establish each runtime secret's provisioning
  owner and mode before assigning infrastructure or cross-repository work, and
  name the platform's current secret-management surface (or ask) before quoting
  a set-secret command from a doc.

## Noteworthy

- **Test-environment options are probed first** — every precondition a live test needs is checked read-only before the
  environment is offered; an unprobed option is labelled "unverified".
- **HARD RULE:** Do not start executing any step until the user explicitly approves the plan — silence is not approval.
- **The plan ends the turn unless approval is unambiguous:** auto mode proceeds in the same turn only when scope is
  unchanged since the approving prompt and no decision or unseen default is open; proceeding re-states the plan summary
  at the end of the turn so it is not buried under tool output.
- **HARD RULE:** Stop at Step 0 when requirements are vague, missing acceptance criteria, or conflicting — planning a wrong requirement produces more rework than grilling.
- **The plan is checked against the ticket's outcome, not just its bullets:** the problem statement is restated as a post-merge outcome and the plan must achieve it.
- **Claimed savings are measured first:** when acceptance criteria promise fewer requests or lower latency, the plan models the request sequence before and after and measures the baseline; a contradicting model goes to the user before any fix is drafted.
- **Fail-closed steps quote observed traffic:** before planning a step that rejects on a missing input, the plan quotes that condition's real-world rate from its existing metric or log — a spec-mandatory input that rarely arrives turns the step into a lockout.
- **Parallelism default:** Steps that don't share a write target and don't have a data dependency go in the same parallel phase. Sequential ordering must be justified.
- **Mandatory elements:** Every plan must include implementation steps, commit boundaries, docs updates, testing, one adversarial review at the completion gate, PR offer, CI fix loop, and session retro — the plan is invalid without all 8. Two more fire conditionally: element 9, a [`wk-arch-review`](../arch-review/README.md) step at draft-complete when the plan authors or modifies an arch-bearing artifact (spec, ADR, RFC, design doc); element 10, when a ticket key is in scope, Jira lifecycle transitions as named numbered steps (each `[AGENT-READY]` with an auto-mode-may-block caveat), not invisible side-effects.
- **Progressive disclosure:** SKILL.md stays under 500 lines; detailed probes are compressed into gates and validation checklist.
- **Multi-persona pass:** The plan is validated from Implementor, Reviewer, Security, Ops, and Product perspectives. Every concern is either addressed by a step or explicitly excluded with a rationale.
- **[wk-workflow](../workflow/README.md) integration:** Phase 1 calls `Skill(wk-plan)` instead of inline planning. An approved plan from this session short-circuits the workflow's own planning step.
- **Model:** Uses Opus-class models (`opus`, `gpt-5.6-sol`, `gemini-2.5-pro`) at `xhigh` effort for deep
  multi-persona reasoning.

## Integration Points

| Skill | Relationship |
|---|---|
| [wk-workflow](../workflow/README.md) | Phase 1 delegates to this skill; executes the approved plan |
| [wk-jira](../jira/README.md) | Step 1 pre-flight fetches ticket acceptance criteria via Stage 0+1+2 |
| [wk-pr-takeover](../pr-takeover/README.md) | Step 1 overlap question — an absorbed open PR is taken over before design |
| [wk-adversarial-review](../adversarial-review/README.md) | Every plan includes exactly one adversarial review step, at the completion gate |
| [wk-arch-review](../arch-review/README.md) | Mandatory element 9 — owns the authoring path: one review at draft-complete, before the plan is presented |
