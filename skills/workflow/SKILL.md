---
name: wk-workflow
description: >-
  End-to-end dev workflow orchestrator — grill & plan (simplest-viable scope,
  overlap & fix-warranted gates, 4-agent research), branch & OSS pre-flight,
  atomic commits, full-gate testing, refactor & deletion-safety scan, PR,
  adversarial review, CI fix loop, review resolution, docs audit, scoped
  searches, and env hygiene. Complements /plan, /grill-me, /goal, and /learn.
model: sonnet
effort: high
model-invocable: true
user-invocable: false
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.22-093114'
  model:
    openai: gpt-5.6-terra
---

# Workflow

Master dev process: **Grill & Plan → Implement → Test → Refactor & Deletion-Safety → PR → Adversarial Review → CI &
Review Resolution → Docs Audit**. Complements Antigravity `/grill-me`, `/plan`, `/goal`, `/learn`.
**Mandatory activation:** fire on EVERY task producing code/doc/config changes, a commit, push, PR, or CI build — no
opt-out, no "too small" exemption.

## Autonomy & Guardrails

Execute without asking at each step. First match wins:

1. Ambiguous plan, CI failing 3 attempts, user-owned design, explicit pause, or destructive op → stop, ask.
2. Skill-owned event (`wk-commit`, `wk-pr`, `wk-docs`, `wk-pr-merge`, `wk-pr-resolve`, `wk-adversarial-review`) →
   invoke skill, never raw commands. **HARD RULE — outbound writes:** invoke `wk-gh` + `wk-tone` same turn before any
   GitHub comment, reply, or reaction — even mid-step in another skill.
3. CI fails or review blocks → auto fix loop (max 3 attempts).
4. Terminal directive as question ("merge?", "push?") → query state, act now; never wait/poll.
5. Defect diagnosed / analysis done & owning file known → edit now; never re-state tradeoffs. A turn with no new facts
   ends in a write.
6. Feedback mid-action → finish authorized action, then adjust.

- **Mandated PR lifecycle** authorizes push + PR creation; ask only if publishing is optional.
- **Broad execution bans:** "don't run `{tool}`" covers all heavy local ops; check changed files only.
- **Inputs first:** search plan, merged PRs, and tracked config before asking; fetch linked URLs/PRs before parallel
  research. Before a choice question, re-read each linked doc for that decision's rule (not only the shape fetched) and
  check named data (status flags, membership); propose derived answer.
- **Curiosity ≠ commission:** clarifying question after goal met → answer, stop; no unasked proposal.
- **Read before asserting a gap:** grep artifact (yours included) that turn and quote line, else label unverified. Read
  tool `Y`'s interface before proposing "accomplish `X` via `Y`" or commenting on external tool behavior.
- **Continuity & interruption resume:** Phase 1 plan is the session contract. Interrupted → update plan, re-state top
  item, resume earliest incomplete. Diff done vs remaining at every batch boundary; subagent's "targets met" ≠ plan
  completion. Never silently drop an item — defer explicitly with reason (gap defeating stated outcome is never
  self-deferred).
- **One command per Bash call (Very important):** never chain `&&`, `||`, or `;`. Run independent calls in parallel,
  dependent calls sequentially (stage, commit, push = 3 calls; edit + verify grep = 2). Surface denials; never silently
  restructure. Use absolute paths, never `cd`.

## Scoped Searches & Env Hygiene

- **Scoped searches (HARD RULE):** stay inside `$PWD`. Never `find /`, `find ~`, `find ..`, `grep -r /`, or `rg /etc`
  without explicit user override.
  - **Package outside `$PWD`:** resolve dir once (`npm root`, `pip show -f`, `bundle show`), search only inside it,
    note override.
  - **`find` hygiene:** ≥2 filters (`-type`, `-name`, `-maxdepth`, `2>/dev/null`); prefer `ls`/Glob for flat dirs and
    `rg`/`grep -rl` for content. `find` >1s or non-zero → capture learning; never re-run without tighter filters.
  - **HARD RULE — never self-authorize out-of-scope searches:** `SCOPE_GUARD_OFF=1` is user-only (exported session var,
    never command prefix). Never rewrite a literal root to `$VAR` to bypass a block.
  - **Reshape by subtraction:** on false block, drop only the blocked element (`cd`, out-of-repo temp path) and keep
    the prescribed verification method — never swap primitives. Cross-repo fallback: root delegated agent in target
    worktree, `git grep -n "<term>"` (single pattern, no `-r`), or ask user for scope.
- **Env & credential hygiene (HARD RULE):** never echo secret-shaped vars (`TOKEN|KEY|SECRET|PASS|CRED|PAT`) — report
  `<len N sha XXXXXXXX>` or `[ -n "$VAR" ]`; never fabricate defaults; never write global config (`git config --global`)
  to paper over a missing var.
  - **Classify via `printenv` exit status** (never `${!var+x}`): `set` (non-empty), `empty` (`""`), `missing` (unset).
  - **Missing/empty check:** source `$HOME/.profile` read-only in subprocess (`bash -c 'source "$HOME/.profile"
    2>/dev/null; printenv VAR >/dev/null'`), never current process. Before reporting missing, probe login shell
    (`"$SHELL" -lic '[[ -n ${VAR:-} ]]' >/dev/null 2>&1`); if found, run consumers through that wrapper.
  - **Set-but-stale auth (401/403):** fingerprint (`len:sha8`) before/after **one** subprocess `$HOME/.profile` source.
    Unchanged → stale-in-process → stop, ask user to refresh/restart. **Never hunt a second profile or retry a 3rd
    time.**

## Phase 1: Grill & Plan

Pair with `/grill-me` and `/plan` for non-trivial tasks.

- **HARD RULE — never plan a vague task.** Blockers: missing acceptance criteria, unclear scope boundary, conflicting
  priorities, undefined inputs, vague degree, missing "what must NOT change" on shared code, ≥2 standalone deliverables
  (list, ask "one PR or separate?"), undetermined fix philosophy (add/produce vs disable/suppress). Ask **one question
  per message** until resolved.
- **Already-done pre-check:** inspect open/merged PRs and artifacts before grilling.
- **Offer only probed test envs:** run one read-only probe per precondition before offering a live-test target; offer
  only confirmed options, else label "unverified".
- **Is-a-fix-warranted gate:**
  - Benign root cause → propose working-as-intended (`[HUMAN-IN-LOOP]`).
  - Revert already landed → plan re-land (cherry-pick / revert-the-revert), not re-implementation.
  - Perception-based symptom → surface UI-affordance gap as real follow-up.
  - Consumer-only service must never produce → confirm role before drafting.
  - Fail-closed on missing input → quote observed traffic/fallback rate per env first; high rate → make safe now +
    separate upstream follow-up.
  - Claimed perf/request saving → write before/after request sequence and measure baseline first; race/ordering bug →
    step 1 is a red repro on unfixed code.
- **4-agent parallel research & hold research apart from design:** fetch linked URLs/PRs first; when gaps remain
  dispatch parallel agents: **A** codebase topology/blast radius, **B** spec/ticket/open PRs on same files, **C** test
  coverage/history, **D** prior art & sibling repos (for infra choices, run D before drafting infra options). Keep
  research separate from design — mid-plan scope change re-runs design/validation on held findings, re-researching only
  added surface.
- **Overlapping open PR:** open PR touching same tables/schema/hot path → ask one `[HUMAN-IN-LOOP]` question before
  design fan-out: absorb (offer first if stalled/draft), stack, or stay independent.
- **Multi-persona validation:** evaluate as Implementor/Reviewer, Security/Ops, and Product. Missing step → add; scope
  conflict → re-clarify; out of scope → Exclusions with 1-line rationale.
- **HARD RULE — Simplest-Viable Scope Gate:** simplest approach meeting ask — drop unrequested mechanisms, unrequested
  generality (Rule of Three), and unrequested hardening.
  - **Frequency probe:** rare/one-off manual task → runbook with safety checks, no new code.
  - **Default-flip probe:** flipping library default → grep README and source for internal consumers first.
  - **Secret-ownership probe:** separate consumption from provisioning; manual → operational prereq; unknown →
    `[HUMAN-IN-LOOP]`. Verify platform's current secret-management surface before quoting a set-secret CLI.
- **Plan probes & markers:** tag every step `[AGENT-READY]` (autonomous), `[AGENT-GUIDED]` (execute + report), or
  `[HUMAN-IN-LOOP]` (user decision). Run applicable probes:
  - **Prefactor:** grep existing pattern, lift duplicated prologue/epilogue, migrate caller (separate commit), extend.
  - **Duplication:** >200-line mixed-content file → grep function/event/feature name first (merge/replace, never add
    alongside); new spec → grep open PRs; new skill → verb on existing skill's noun?
  - **Rule-set doc sync:** diff edits check/validator/rule file → grep guides for count-enumerations, add sync step.
  - **Tool/producer swap:** probe replacement defaults & gap-closing flags; lookup→scan → audit upstream producer, add
    filter step.
- **Approval & same-turn proceed (HARD RULE):** wait for approval before first Edit/Write/write-Bash (no size
  exemption). User-supplied plan → validate references resolve and order valid, then Phase 2 (counts as approved).
  Optional sibling-repo work is opt-in — confirm before touching another repo. Proceed same turn only when scope is
  unchanged since approving prompt AND plan has no `[HUMAN-IN-LOOP]`, open question, or unseen default; else end turn
  on plan (if proceeding, re-state summary at end of final message). Arch-bearing docs (spec, ADR, RFC, design doc) →
  schedule `wk-arch-review` at draft-complete.

## Phase 2: Implement

- **HARD RULE — branch pre-flight before first edit:** check `git rev-parse --abbrev-ref HEAD` and
  `git log --oneline origin/<base>..HEAD` (unexpected commits → ask stack vs rebase). Rebase/cherry-pick conflict →
  `git log --oneline -5`; base ≠ worktree parent → stop, never force through. **Always work on a feature branch** cut
  from `origin/<default>` (never commit directly to the default branch unless the user explicitly requests direct-to-
  default in the current task); if currently on the default branch or detached HEAD, create a feature branch before
  editing.
- **HARD RULE — upstream OSS pre-flight:** check `gh repo view --json visibility,owner`. Public repo not owned by user
  or `$GITHUB_ORG` → read contributor guides (`CONTRIBUTING*`, templates, AI policy) first; record and follow all
  obligations (issue-first, DCO `Signed-off-by:`, commit format, changelog, test/lint, docs build) — project rules win
  over `wk-*`. Search issues/PRs (`--state all`) first; duplicate/in-flight PR → stop, ask. Issue-first → file at
  pre-flight and await ack; else find/create upstream issue before PR. Low noise; zero internal names/tickets/paths.
- **Scope, subtractive & weigh-every-addition rules:** build only current phase's deliverable; remove/simplify first.
  - New flag/prompt/config key → grep live reader in same commit, else delete.
  - Prefer native tool commands; wrapper subcommand must save real keystrokes, stay a few lines, pass everything else.
  - Process choice forces workaround → say "this is X done by hand; X is simpler" before automating.
  - Non-interactive/headless run never overwrites stored machine fact; keep stored value.
- **Atomic step loop:** per unit run (1) tests, (2) `wk-workstyle` (+ `wk-workstyle-langs`), (3) `wk-docs`,
  (4) `wk-commit`. Never batch steps, defer docs, or skip tests between commits. Print before/after SHAs on
  branch-rewriting ops.
- **Cross-cutting, edit-scope & repro protocols:**
  - Cross-cutting (normalization, renames, schema): grep all sites → implement all → commit → one adversarial review →
    ≤1 follow-up.
  - Edit-scope pre-flight: enumerate every affected site, fix all in one pass before tests.
  - External failure → reproduce before fixing. **HARD RULE:** race/ordering bugs go red against unfixed code before
    first fix edit (green → premise refuted, stop & ask).
- **HARD RULE — coupled edits land all-or-nothing:** name invariant, verify all preconditions before editing, fail
  loudly on miss, add one sad-path test per absent precondition.
- **HARD RULE — never commit while a parallel agent may hold a mutant:** confirm agents finished and `git diff` every
  production file; unexplained hunks block commit.
- **Guard inheritance & pins:** new steps inherit only earlier call-path validations — cite one per bound/format
  assumption, else guard locally + sad-path test whose malformed input passes earlier weaker checks. Exact version pins
  (no `latest`/`^`/`~`); named regex captures; reuse existing config/secret resolution.

## Phase 3: Test

- **HARD RULE — select execution env first:** use documented container/devcontainer when present; host-mutating tests
  (`init`/`apply`) run in containers only. Explicit validation waiver short-circuits provisioning — never build an env
  for a removed gate; name what stays unverified. Env failures block only dependent gates — keep implementing, surface
  blocker once with fix CTA, never mark unverified gates passed.
- Cover **happy**, **sad**, and **edge** paths (`wk-workstyle`). Every commit passes alone. Run **local lint before
  every push** (inspect hook config for pre-push gates) and re-run every repo-wide lint/type/test gate on final HEAD
  (narrow subsets are never authoritative).
- **Dependent verification fails fast:** run expected-red and green gates separately (one shell → `set -euo pipefail`).
- **"Every path" invariant → termination matrix** before first push (exit codes, uncaught exceptions, signals, external
  update refused once/twice, crash before/after write). **Slow build = hang until proven busy** (diagnose 0%-CPU/blocked
  processes before tuning flags).
- **Published stats (meaning check):** (1) state population & denominator in 1 sentence; (2) test domain priors
  (cumulative shares never fall as window widens, population shares ~100%, cutoff/cycle cannot manufacture zero);
  (3) prefer full-follow-up cohorts with complete outcome breakdown; (4) one definition per concept across views;
  (5) recompute independently before showing user.

## Phase 3.5: Refactor & Deletion-Safety Scan

Run after tests, after any rebase/conflict resolution, and before marking movement-dominated PRs ready (renames >50% of
touched files or net-zero LOC across many files).

- Scan new/modified functions for existing helpers, repeated literals, ≥3-line near-duplicates, deep conditionals.
  Post-correction → re-diff full change set, revert unjustified hunks. Triage: **Apply now** (reuse helper, lift
  duplicate, flatten conditional — one commit, re-run tests), **Defer** (TODO in PR "Follow-ups"), **Skip** (no win).
- **HARD RULE — passing tests do not prove behavior preservation.** Suites prove surviving paths work, not that deleted
  paths survived.
- **Stage 0 — kind & shape check:** classify (`extract-helper`, `move-file`, `rename`, `split-file`, `pure-rebase`,
  `inline-helper`, `collapse/merge`); shape mismatch → stop & surface; unclear → ask once. **Removal-direction
  silence** (large-negative net diff) = red flag needing explicit justification.
- **Two-axis diff:** inspect `git diff -M origin/<base>..HEAD` (net vs base), `git diff -M <merge-base>..HEAD` (branch
  history), and `--summary`. Classify removed lines/symbols/files (relocated, subsumed, intentional, suspicious);
  unexplained removal (live callers, dropped guards/tests, narrowed behavior) = blocker.
- **Stage 3 — semantic compare:** diff base vs HEAD per file for dropped branches, changed defaults, exception types,
  return shapes, or test coverage. **Formatting-only claim** → prove via position-stripped AST compare per file +
  known-structural-change negative control. **Split into N children** → coverage map (every source concern maps to one
  child; unmapped = finding).
- **HARD RULE — `--theirs`/`--ours` conflict resolution is a red flag:** audit against both sides (`git show
  :2:<path>` / `:3:<path>`), especially code + test pairs resolved together.
- **HARD RULE — shared symbol verification scope = callers' suites:** refactoring a shared guard/helper/mixin/base
  class → grep all callers and run every caller directory's full suite at each commit boundary.

## Phase 3.6: Frontend Live Preview

Browser UI diffs (`.tsx/.jsx/.vue/.svelte/.html/.css/.scss`) only; else N/A.

- Drive changed views in a real browser; load failure, console error, or broken interaction = blocker. Regenerate
  platform-pinned visual baselines in CI container, never local host.
- Assert measured properties (`getBoundingClientRect()`, network counts, window markers), not screenshots alone. Every
  shared capture must match HEAD.
- **HARD RULE — lifecycle-dependent UI goes live right after its first wiring commit**; codify browser-observed steps
  as fake-harness regression tests.

## Phase 5–7: PR, Adversarial Review, CI & Docs

- **PR (HARD RULE — always create a PR for all changes):** every task that modifies files MUST end in an open PR via
  `wk-pr` (never raw `gh pr create`, never stop with an unpushed local branch or commit directly to default unless the
  user explicitly requested direct-to-default). Push/PR created is NOT done: check `gh pr view 2>/dev/null`; no open PR
  → invoke `wk-pr` immediately; open PR → watch CI same turn. Follow-up branch → fetch, branch from `origin/<default>`,
  never `FETCH_HEAD` (linked worktrees share it). Auto-sync drifted PR title/body/docs on every push or pivot.
- **Adversarial review (HARD RULE):** `wk-adversarial-review` gates merge (not publish), once per published PR, no
  size/docs exemption. Merge & `gh pr merge --auto` require **clear review lineage** (not SHA equality). Verdict:
  **blocked** → fix via `wk-commit`, re-invoke until clear; **suggestions-only** → follow skill's A/B/C prompt.
  **Never defer a security guard** (SSRF, injection, path traversal).
- **CI & review loop:** watch CI (`gh pr checks --watch --fail-fast`); fix loop (targeted fix → local gate →
  `wk-commit` → push → update PR → re-watch), max 3 distinct attempts (state varied axis before attempt 3), then hand
  off. Verify every PR test-plan checkbox before merge. Poll unresolved threads → `wk-pr-resolve` until zero + green CI.
- **Docs & done:** run `wk-docs` on all touched user-facing surfaces (README, ADRs, specs, `docs/`, website/docs
  source, CLI help/man pages, examples, changelog; build site with documented command; "website: N/A" only after
  confirming no site source covers change; never bootstrap in established repo). Capture reusable lessons via `/learn`.
  Confirm before finishing: atomic commits passing alone, happy/sad/edge + Phase 3.5 clean, `wk-adversarial-review`
  clear, CI green on HEAD, checkboxes verified, threads resolved, exact pins, no secrets.
