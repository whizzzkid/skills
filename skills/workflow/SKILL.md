---
name: wk-workflow
description: >-
  End-to-end development workflow orchestrator — grill & plan (simplest-viable
  scope, overlap & fix-warranted gates), branch & OSS pre-flight, atomic
  commits, full-gate testing, refactor & deletion-safety scan, PR, adversarial
  review, CI fix loop, review resolution, docs audit, scoped searches, and env
  hygiene. Complements Antigravity /plan, /grill-me, /goal, and /learn.
model: sonnet
effort: high
model-invocable: true
user-invocable: false
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# Workflow

Master process for dev tasks: **Grill & Plan → Implement → Test → Refactor & Deletion-Safety → PR → Adversarial Review
→ CI & Review Resolution → Docs Audit**. Complements Antigravity `/grill-me`, `/plan`, `/goal`, `/learn`.

## Autonomy & Guardrails

Execute without asking at each step. First match wins:

1. Ambiguous plan, CI failing 3 attempts, user-owned design, explicit pause, or destructive op → stop, ask.
2. Skill-owned event (`wk-commit`, `wk-pr`, `wk-docs`, `wk-pr-merge`, `wk-pr-resolve`, `wk-adversarial-review`) →
   invoke the skill, never raw commands. **HARD RULE — outbound writes:** invoke `wk-gh` + `wk-tone` in the same turn
   before any GitHub comment, reply, or reaction — even mid-step in another skill.
3. CI fails or review blocks → automatic fix loop (max 3 attempts).
4. Terminal directive as question ("merge?", "push?") → query state, act now. Defect diagnosed & file known → edit now.

- **Inputs first:** search plan, merged PRs, and tracked config before asking; fetch linked URLs/PRs before parallel
  research. Propose derived answers instead of open-ended questions.
- **Curiosity ≠ commission:** clarifying question after goal met → answer and stop.
- **Read before asserting a gap:** grep the artifact (yours included) and quote the line, else label unverified. Verify
  a tool's interface before proposing it.
- **Plan continuity:** diff done vs remaining at every batch boundary; never silently drop an item — defer explicitly
  with a reason (a gap defeating the stated outcome is never self-deferred).
- **Scoped searches (HARD RULE):** stay inside repo root (`$PWD`). Never `find /`, `find ~`, `find ..`, `grep -r /`,
  or `rg /etc` without explicit user override. For installed packages outside `$PWD`, resolve the dir once (`npm root`,
  `pip show -f`, `bundle show`) then search only inside it. Use ≥2 filters on every `find` (`-type`, `-name`,
  `-maxdepth`, `2>/dev/null`); prefer `rg`/`grep -rl` for content.
- **Env & credential hygiene (HARD RULE):** never echo secret-shaped env vars (`TOKEN|KEY|SECRET|PASS|CRED|PAT`) —
  check via `[ -n "$VAR" ]` or `<len N sha XXXXXXXX>`. On 401/403 with a `set` var, fingerprint once before/after
  sourcing `$HOME/.profile`; unchanged → stale-in-process → stop and ask user to refresh/restart (**never retry auth in
  a loop**). Never write global config (e.g. `git config --global`) to paper over a missing env var.

## Phase 1: Grill & Plan

Pair with `/grill-me` and `/plan` for non-trivial tasks.

- **HARD RULE — never plan a vague task.** Blockers: missing acceptance criteria, unclear scope boundary, conflicting
  priorities, undefined inputs, vague degree, missing "what must NOT change" on shared code, ≥2 standalone deliverables
  (ask one PR or separate?), undetermined fix philosophy (add/produce vs disable/suppress). Ask **one question per
  message** until resolved.
- **Already-done pre-check:** inspect open/merged PRs and artifacts before grilling.
- **Is-a-fix-warranted gate:** benign root cause → propose working-as-intended; revert already landed → plan re-land,
  not re-implementation; fail-closed on missing input → quote observed traffic/fallback rate first; claimed perf/request
  saving → measure baseline first; race/ordering bug → step 1 is a red repro on unfixed code.
- **Overlapping open PR check:** open PR touching same tables/schema/hot path → ask before design fan-out: absorb
  (offer first if stalled/draft), stack, or stay independent.
- **HARD RULE — Simplest-Viable Scope Gate:** plan the simplest approach meeting the ask — drop unrequested mechanisms,
  unrequested generality (Rule of Three), and unrequested hardening. Rare/one-off manual task → runbook, no new code.
  Flipping a library default → grep its source for internal consumers first.
- **HARD RULE — wait for approval before first Edit/Write/write-Bash.** No size exemption. User-supplied plan or
  unambiguous imperative with unchanged scope and zero open decisions counts as approved. Arch-bearing docs (spec, ADR,
  RFC, design doc) → schedule `wk-arch-review` at draft-complete.

## Phase 2: Implement

- **HARD RULE — branch pre-flight before first edit:** check `git rev-parse --abbrev-ref HEAD` and
  `git log --oneline origin/<base>..HEAD` (unexpected commits → ask stack vs rebase). Probe repo convention (branch
  protection, `CODEOWNERS`, first-parent merge log): direct-to-default repos commit to default; branch only on PR-gated
  evidence, detached HEAD, dirty work, or request.
- **HARD RULE — upstream OSS pre-flight:** public repo not owned by user or `$GITHUB_ORG` → read contributor guides
  (`CONTRIBUTING*`, templates, AI policy) first; project rules win over `wk-*` defaults. Search issues/PRs (`--state
  all`) first. Keep PRs low-noise with zero internal names, tickets, or paths.
- **Scope & subtractive discipline:** build only the current phase's deliverable; remove/simplify before adding; every
  new flag/prompt/config key must have a live reader in the same commit, else delete it.
- **Atomic step loop:** per unit run (1) tests, (2) `wk-workstyle` (+ `wk-workstyle-langs`), (3) `wk-docs`,
  (4) `wk-commit`. Never batch steps, defer docs, or skip tests between commits.
- **HARD RULE — coupled edits land all-or-nothing:** name the coupling invariant, verify all preconditions before
  editing, fail loudly on a miss, add one sad-path test per absent precondition.
- **HARD RULE — race/ordering bugs go red before first fix edit:** green repro → premise refuted, stop and ask.
- **HARD RULE — never commit while a parallel agent may hold a mutant:** confirm agents finished and `git diff` every
  production file; unexplained hunks block commit.
- **Guards & pins:** new steps inherit only earlier call-path validations (guard locally if weaker); exact version pins
  (no `latest`/`^`/`~`); named regex captures; reuse existing config/secret resolution.

## Phase 3: Test

- **HARD RULE — select execution environment first:** use documented container/devcontainer when present; host-mutating
  tests run in containers only. Env failures block only dependent gates — keep implementing, surface blocker once with
  fix CTA, never mark unverified gates passed.
- Cover **happy**, **sad**, and **edge** paths (`wk-workstyle`). Every commit passes alone; run full repo-wide
  lint/type/test gates on final HEAD (narrow subsets are never authoritative).
- **"Every path" invariant → termination matrix** before first push (exit codes, uncaught exceptions, signals, crash
  before/after write). **Slow build = hang until proven busy** (diagnose 0%-CPU/blocked processes before tuning flags).
- **Published stats:** state population/denominator, verify domain priors (shares ~100%, monotonic windows), recompute.

## Phase 3.5: Refactor & Deletion-Safety Scan

Run after tests, after any rebase/conflict resolution, and before marking movement-dominated PRs ready.

- Scan new/modified functions for existing helpers, repeated literals, ≥3-line near-duplicates, deep conditionals.
  Post-correction → re-diff full change set and revert unjustified hunks.
- **HARD RULE — passing tests do not prove behavior preservation.** Suites prove surviving paths work, not that deleted
  paths survived.
- **Two-axis diff:** inspect `git diff -M origin/<base>..HEAD` (net vs base), `git diff -M <merge-base>..HEAD` (branch
  history), and `--summary`. Classify every removed line/symbol/file (relocated, subsumed, intentional, suspicious);
  unexplained removal (live callers, dropped guards/tests, narrowed behavior) = blocker.
- **HARD RULE — `--theirs`/`--ours` conflict resolution is a red flag:** audit against both sides (`git show
  :2:<path>` / `:3:<path>`), especially code + test pairs resolved together.
- **HARD RULE — shared symbol verification scope = callers' suites:** refactoring a shared guard, helper, mixin, or
  base class → grep all callers and run every caller directory's full suite at each commit boundary.

## Phase 3.6: Frontend Live Preview

Browser UI diffs (`.tsx/.jsx/.vue/.svelte/.html/.css/.scss`) only; else N/A.

- Drive changed views in a real browser; load failure, console error, or broken interaction = blocker.
- Assert measured properties (`getBoundingClientRect()`, network counts, window markers), not screenshots alone. Every
  shared capture must match HEAD.
- **HARD RULE — lifecycle-dependent UI goes live right after its first wiring commit**; codify browser-observed steps
  as fake-harness regression tests.

## Phase 5–7: PR, Adversarial Review, CI & Docs

- **PR (HARD RULE):** push/PR created is NOT done. Feature branch without open PR → `wk-pr` immediately; open PR →
  watch CI same turn. Auto-sync drifted PR title/body/docs on every push or pivot.
- **Adversarial review (HARD RULE):** `wk-adversarial-review` gates merge (not publish), once per published PR, no
  size/docs exemption. Blocked → fix via `wk-commit`, re-invoke until clear. **Never defer a security guard** (SSRF,
  injection, path traversal).
- **CI & review loop:** watch CI (`gh pr checks --watch --fail-fast`); fix loop (targeted fix → local gate →
  `wk-commit` → push → update PR → re-watch), max 3 distinct attempts (state varied axis before attempt 3), then hand
  off. Verify every PR test-plan checkbox before merge. Poll unresolved threads → `wk-pr-resolve` until zero + green CI.
- **Docs & done:** run `wk-docs` on all touched user-facing surfaces (never bootstrap in an established repo); capture
  reusable lessons via `/learn`. Confirm before finishing: atomic commits passing alone, happy/sad/edge + Phase 3.5
  clean, `wk-adversarial-review` clear, CI green on HEAD, checkboxes verified, threads resolved, exact pins, no secrets.
