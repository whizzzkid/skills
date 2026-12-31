---
name: wk-plan
description: >-
  Use when planning any non-trivial task — grills for ambiguities, researches
  the codebase in parallel, validates the plan from multiple personas, and
  produces an explicitly-numbered, agent-parallelizable plan ready for
  wk-workflow execution. Auto-invoked by wk-workflow Phase 1; directly
  invocable with /wk-plan <task>. Stops and clarifies when requirements are
  vague, conflicting, or missing acceptance criteria.
argument-hint: '<task description | "." to use current session context>'
allowed-tools:
  - AskUserQuestion
  - Agent
  - Bash
  - Read
  - Grep
  - Glob
  - Skill
model: opus
effort: xhigh
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2026.12.31-225014"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# Plan

Produce an explicit numbered plan with agent-assignment markers, minimized dependencies, and parallel phases by
default, before any code is written. Invoked directly (standalone plan) or by `wk-workflow` Phase 1.

## Step 0: Grill — Detect and resolve ambiguities

**HARD RULE:** Never plan a vague task. Stop and clarify before research begins.

Treat each signal as a blocker: 1) no acceptance criteria ("improve the API"); 2) scope boundary missing ("refactor
the auth flow"); 3) conflicting requirements with no priority; 4) undefined inputs (no ticket or repro); 5) vague
degree ("make it better"); 6) missing "what must NOT change" on shared code; 7) ≥2 distinct deliverables bundled —
confirm granularity; 8) fix approach undetermined (add/produce vs disable/suppress).

**HARD RULE — one question per message.** Ask a single question, wait, ask the next. Never a batched/numbered list.
Proceed to Step 1 only when every blocker resolves.

- **Already-done pre-check:** re-fired/looped prompt → before grilling, check open/merged PR, ticket status, artifact
  present. Complete → report and stop.
- **Offer only probed test environments.** Before offering a live-test target, run one read-only probe per
  precondition the test needs (e.g. who reviews recent PRs, branch protection/ruleset API); offer only confirmed
  options, else label the option "unverified". (An assumed environment cannot produce the scenario the test exists for.)
- **Multi-deliverable granularity:** ≥2 standalone deliverables → numbered list, ask "one PR or separate?" first.
- **Is-a-fix-warranted gate:** benign root cause → surface "no fix needed / close as working-as-intended" as
  `[HUMAN-IN-LOOP]`; revert already landed → plan re-land (cherry-pick / revert-the-revert), not re-implementation;
  perception-based symptom → surface the UI-affordance gap as the real follow-up.
  - **Reject/fail-closed step → quote observed traffic first.** Before planning any step that rejects on a missing or
    invalid input (handoff, spec, or ticket says "fail closed on missing X"), look up the existing fallback metric or
    log for that condition and quote its real-world rate per environment. High rate → plan "make it safe now" plus the
    upstream fix as a separate follow-up (a spec says the input is mandatory; traffic says whether it arrives — a
    fail-closed step on a commonly-missing input locks everyone out).
  - **Claimed saving → measure the baseline before drafting.** Acceptance criteria assert a request-count or latency
    saving → write out the request sequence before and after the change, and measure the baseline (network log,
    aborted vs completed). Model contradicts the claim → `[HUMAN-IN-LOOP]`: fix, redesign, or close as
    working-as-intended. Race/ordering bug → first plan step is a red reproduction on unfixed code (`wk-workflow`
    Phase 2). (A ticket's premise is a hypothesis; an aborted request can be the cheapest path.)
- **Fix-philosophy branch:** multiple valid fixes splitting "add/produce" vs "disable/suppress" → `[HUMAN-IN-LOOP]`.
  Consumer-only service must never produce — confirm role before drafting.

## Step 1: Research — Parallel context gathering

1. **Jira pre-flight:** ticket found → invoke `wk-jira` Stage 0+1+2; put acceptance criteria in the plan before
   exploration.
2. **User artifacts first:** concrete references (URLs, PRs, paths, errors, build IDs, stack frames) → fetch directly
   before spawning agents. GitHub comment URLs → `gh api repos/{owner}/{repo}/{pulls|issues}/comments/{id}`. MCP tools
   available → prefer over building a client.
3. **Parallel agents:** only when artifacts are exhausted and gaps remain, dispatch parallel `Agent` calls: A —
   codebase topology (files, modules, entry points, blast radius); B — spec/ticket context (Jira ACs, specs/ADRs, open
   PRs on same files); C — test coverage/history (existing tests, tested vs untested behaviors); D — prior art
   (closest implementation, shared helpers/lib modules, and the owning team's other repos for the same capability —
   job runner, scheduler, auth). Infra choice in scope → D runs before drafting infra options or filing provisioning
   requests, and the plan aligns with a sibling's solution or states why not. (The platform's paved road is not the
   team's: a same-team app's existing worker setup reshaped a design and voided a provisioning request.)
4. **Overlapping open PR → scope question before design.** Research finds an open PR touching the same tables,
   schema, or hot path → ask one `[HUMAN-IN-LOOP]` question before any design fan-out: absorb it (`wk-pr-takeover`),
   stack on it, or stay independent. Stalled (draft, no recent activity) → offer absorb first. (The answer changes
   the data model; designing around the PR first forces a rewrite and a restart.)
5. **Hold research apart from design.** Keep Step 1 findings separate from Steps 2–4 output; a mid-plan scope change
   re-runs only the design and validation stages on the held findings, re-researching just the surface the change
   adds. (Re-dispatching every reader per scope change re-buys findings that still hold.)

Contradictions between agents → probe further, not guess. User tags a file by path AND describes its role → read
it and compare purpose to description; mismatch + better sibling → surface before drafting.

## Step 2: Multi-Persona Validation

Ask "What must this plan include to be acceptable?" as Implementor/Reviewer, Security/Ops, and Product, using the
question set in [persona checklist](references/persona-checklist.md). Per concern: missing step → add; scope
conflict → re-clarify (Step 0); out of scope → record in Exclusions with one-line rationale.

## Step 2.5: Simplest-Viable Scope Gate

**HARD RULE:** Plan the **simplest approach satisfying the stated requirement** — never more capable, general, or
defensive than asked.

List every approach the plan introduces that the user did not name: **unrequested mechanism** (auth scheme,
transport, caching, retry chain the task didn't mention); **unrequested generality** (parameterized where concrete was
asked; Rule of Three); **unrequested hardening/breadth** (guards for out-of-scope inputs; systems outside target).
Justify each survivor in one line; drop the rest. Uncertain → `[HUMAN-IN-LOOP]` with simplest alternative.

- **Important:** Feature requested inside an existing flow → change only that flow. Drop parallel entry points
  (subcommand, flag, alias) unless explicitly requested. Naming a feature doesn't request a command.

- **Frequency probe — runbook before code.** Before planning a new command, script, or tests, establish how often the
  task runs. Once or twice, on machines the user controls → plan copy-paste steps with safety checks (back up → verify
  → delete), no new code. Automate only when it repeats, runs unattended, or manual steps are error-prone enough to
  warrant a test. (A sibling command makes extending it easy, not warranted; a one-off never repays new code's upkeep.)
- **Default-flip probe — read what the default protects.** A simpler alternative flips a library or framework default
  (especially one that keeps or discards data) → grep the library's README and source for the setting and list every
  internal consumer before recommending it. Any consumer → state it in the recommendation; unresolved → keep the
  user's chosen design. (Checking only who reads the data misses the library itself: retained records can back its
  own dedup or locking.)
- **Secret-ownership probe:** separate consumption from provisioning. Manual → operational prerequisite. Unknown →
  `[HUMAN-IN-LOOP]`. Name the platform's current secret-management surface before quoting a set-secret command; a
  CLI copied from a generator doc or README is unverified until checked against current practice — unconfirmed →
  ask. (Secret tooling migrates; a stale doc command sends the operator down a retired path.)
- **Vendor configuration:** Before choosing a value shape, cite the vendor's field constraints (including
  top-level type) or verify the exact value was accepted in an authorized non-production save. Neither →
  `[HUMAN-IN-LOOP]` before implementation. A stubbed reader cannot prove the vendor accepts the value.
- **Search-scope boundary:** stay inside project root. Never `find /` or `grep -r /`.

## Step 3: Draft the Plan

Run the probes below, then synthesize into a fenced plan block: task title, scope boundary, measurable done
criteria, parallel budget, exclusions, numbered phases.

- **Markers:** every step carries exactly one: `[AGENT-READY]` (autonomous), `[AGENT-GUIDED]` (execute + report
  back), `[HUMAN-IN-LOOP]` (user decision required).
- **Parallelism:** default to parallel; declare sequential dependencies explicitly (`depends on Phase <X>`). Never
  serialize for tidiness. Max 5 phase depth — collapse or run earlier.
- **Commits:** smallest possible — each does one logical thing, passes CI, includes doc updates.
- **Prefactor probe:** new caller of existing pattern → grep the operation, identify duplicated prologue/epilogue,
  lift into helper, migrate existing caller (separate commit), extend.
- **Duplication probe:** adding to a large mixed-content file (>200 lines) → grep it for the function/event/feature
  name first; match → remove/replace/merge, never add alongside. New spec → grep open PRs; found → stack and
  extend unless the Step 1 overlap answer chose otherwise. New skill → ask if it's a new verb on an existing
  skill's noun; yes → add routing mode.
- **Rule-set doc sync:** diff modifies check/validator/rule file → grep guides for count-enumerations; add sync step.
- **Tool/producer swap:** tool swap → probe replacement defaults match prior behavior; identify gap-closing flags.
  Lookup→scan switch → audit upstream producer; add filter step.

Mandatory plan elements: 1) implementation steps covering full scope; 2) commit boundary after each unit;
3) `wk-docs` for every changed behavior; 4) testing: happy/sad/edge; 5) `wk-adversarial-review` — once, at completion
gate after PR published; 6) PR offer step; 7) CI fix loop (up to 3 rounds); 8) `wk-retro`; 9) `wk-arch-review` at
draft-complete when plan authors/modifies arch-bearing artifacts (spec, ADR, RFC, design doc) — run mechanical
detector; hit makes it mandatory, doc-only included; 10) Jira lifecycle steps (only when ticket in scope) as named
numbered steps, not invisible side-effects, marked `[AGENT-READY]` with auto-mode caveat.

## Step 4: Validate the Plan

Check before presenting; flag every failure inline (`⚠️ MISSING: …`) and resolve all before Step 5:

- Every clarified requirement → ≥1 step; every persona concern → addressed or excluded.
- Ticket's problem restated as a post-merge outcome ("after merge, CI fails on a lint error in X"); the plan
  achieves it, not only the task bullets.
- Every `[AGENT-READY]` has concrete instructions; every `[HUMAN-IN-LOOP]` names the decision.
- No unjustified sequential ordering; parallel budget = max phase width; every phase boundary has a commit.
- All 10 mandatory elements present. Arch artifact → element 9 present. Ticket → Jira lifecycle steps present.
- Jira pre-flight, user artifacts, overlapping-PR, prefactor, duplication, rule-set sync, tool/producer swap,
  frequency, default-flip, vendor configuration and secret-ownership probes each ran when applicable.
  Fold findings into mandatory corrections immediately; re-present only if scope, phasing or PR count changes.

## Step 5: Present and Wait for Approval

Post this summary, then the full plan block:
> "Plan for: <title>. <N> phases, <M> steps, <P> parallelizable. ~<C> commits.
> Key risks: <1-2>. Open questions/exclusions: <list>."

**HARD RULE: Do not execute until user approves.** Silence is not approval. Auto mode + unambiguous imperative in
original prompt = approval — present and proceed same turn.

- **Same-turn proceed needs unchanged scope and no open decision.** Proceed same turn only when scope is unchanged
  since the approving prompt AND the plan carries no `[HUMAN-IN-LOOP]` step, open question, or assumed default the
  user has not seen. Otherwise end the turn on the plan — it is the message's final content. Proceeding → re-state
  the summary at the end of the turn's final message. (A plan followed by a long tool run scrolls away unseen; a
  mid-session scope expansion was never approved.)

After approval → hand off to `wk-workflow` (`Skill(wk-plan, args="<task>")` from its Phase 1); the approved plan
replaces Phase 1 and `wk-workflow` skips its own planning.

## Post-Completion

Invoke `wk-learn plan`.
