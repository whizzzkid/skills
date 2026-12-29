---
name: wk-pr-review
description: >-
  Thorough, critical code review of a GitHub pull request. Use when asked to
  review a PR, review code changes, help review this PR, create review comments,
  or investigate a pull request. Reads existing review comments, resolves stale
  threads, delegates deep investigation to wk-adversarial-review, and creates
  pending review comments via GitHub API. Modes: light (diff + claims),
  medium (default; harness + arch/functional review), heavy (runs the
  change and every local gate; confirms first). Optional `approve` token
  submits approval only when all gates pass, including size and necessity; else pending.
  Trailing free text = user focus investigated with extra depth.
argument-hint: '[light|medium|heavy] [approve] [PR number or URL] [focus...]'
allowed-tools:
  - "Bash(gh pr view:*)"
  - "Bash(gh pr diff:*)"
  - "Bash(gh pr checkout:*)"
  - "Bash(gh api repos:*)"
  - "Bash(gh api graphql:*)"
  - "Bash(git rev-parse:*)"
  - "Bash(git pull:*)"
  - "Bash(grep:*)"
  - Read
  - Write
  - Grep
  - Glob
  - Agent
  - Skill
  - AskUserQuestion
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: "2026.12.29-225001"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# PR Review

Use authenticated `gh` + a GitHub remote. Gather context → [`wk-adversarial-review`](../adversarial-review/README.md)
→ encouraging but critical inline comments in a pending review.

**HARD RULE:** All GitHub reads/writes follow [`wk-gh`](../gh/README.md). Invoke it (Skill tool) before drafting any
review body or comment; footer goes on the body and every inline comment.

**HARD RULE — optional reviewers require current-task opt-in.** Never launch an optional local/external model reviewer
unless the user requests it in this task; existing CI output is evidence, not authorization. Phase-owned dispatches
(`wk-adversarial-review`, `wk-arch-review`, `wk-design-review`) stay mandatory except where `light` defers them.

## Review Modes

Optional: mode (case-insensitive) → `approve` → PR number/URL → focus.

- **`light`** ("quick"/"skim"; few minutes): objective static diff, description and `pr_claims` validation.
  **Important:** shorten but complete Phases 1, 2, 4, 5. Phase 3: existing clearance only; no adversarial dispatch.
  Run arch/design detectors; hit → recommend `medium` in terminal instead of dispatch.
  - One targeted Phase 3 command/test/snippet per logic finding; unrun → `question:`, never `concern:`.
- **`medium`** (default; 10–15 min): all phases.
  Harness: probe each changed behavior (invalid/hostile inputs, boundaries,
  ordering/concurrency, dependency failure, backward compatibility); trace each changed entrypoint caller → callee.
- **`heavy`** ("deep"/"exhaustive"; unbounded): **HARD RULE — confirm before heavy.** Before any heavy-only step,
  `AskUserQuestion` with wall time, local processes and dependency installs. Declined → `medium`; non-interactive
  (subagent, loop) → `medium`, report "heavy requested, not confirmed". Confirmed → add all
  [heavy steps](references/heavy-mode.md): run the change, every local gate, path matrix.
  - **Local only:** never deploy, push, hit shared/production environments or load real customer data (verify only).
- **Soft time box:** check between phases. Over → finish current phase, post proven findings, list gaps in terminal.
  **Important:** still run phase-owned dispatches and report overrun there (disclosing a skip doesn't count).

## Approve Flag

`approve` (case-insensitive) → `APPROVE = true`; absent or only in focus → pending only.

- **HARD RULE — approval needs the literal token from the user in this task.** Never infer it from tone ("looks
  fine", "ship it"), a prior task, or a dispatching caller's prompt; dispatched subagents and loops never approve
  (approval is irreversible and speaks for the user). Multi-PR `approve` → one pending-only reviewer per PR; the
  parent runs each gate and live re-query; every prompt lists sibling PRs and shared claims (one check per claim).
- **Approve gate — all must hold at Phase 5, else hold as pending:** every `pr_claims` item marked
  Confirmed/Refuted/Unverified, each Refuted one commented; Phase 2 completed (threads classified, every
  `bot_findings_to_validate` item routed through Phase 3); zero `concern:` comments in this review (`blocker` maps
  there in Phase 3); adversarial/arch verdict not `blocked`; no prior own concern still open (Phase 2 re-review); no
  failing required check (live re-query below); current user is not the PR author (GitHub 422s self-approval).
  No open size or necessity question (Phase 1); other questions, suggestions and praise do not block.
  - Check each precondition against its recorded artifact (claim ledger, Phase 2 queue outcomes), never recall — a
    skipped phase leaves none, so the gate fails closed (approval cannot be withdrawn once submitted).
  - **Required checks are live state — re-query at the gate, never reuse Phase 1 data** (pending then can be green
    or red now). With the head recheck, read `gh pr view --json headRefOid,statusCheckRollup` (`headRefOid` must equal
    `PR_HEAD`) and the branch's required-status list per [`wk-gh`](../gh/README.md); judge entries by its rollup union
    rules. Required check pending or not yet posted → not failing; name it in the terminal.
- **HARD RULE — auto-merge makes approval the merge trigger.** That live query also reads `autoMergeRequest`:
  non-null + any `suggestion:`/`question:`/author-actionable `Re:` → disable it before submitting and add the body
  note so comments land first ([mechanics](references/posting-pending-review.md#submit-as-approval-approve-flag-only));
  disable fails → pending ("auto-merge on and could not be disabled"). No actionable comment → approve as-is (merging
  is intended). Report auto-merge state + action in the terminal. (Approval as the last missing requirement merges in
  minutes, before the author reads a comment.)
- Gate fails → post pending as usual; tell the terminal "approve requested; held as pending: {reasons}".
- **Approve submit denied by the permission layer** → never retry, resubmit as `COMMENT`, or open a second review;
  report and preflight per [denial handling](references/permission-denials.md).

## Focus Argument

`user_focus`: optional free text after last recognized token (quotes optional). **Extra care, not exclusive scope.**
Never suppress other findings.
Phase 1 ranks it first; Phase 3 passes verbatim to `wk-adversarial-review`; ≥1 targeted run/item in every mode.
Report outcomes in terminal only. [Focus steps](references/focus-argument.md).

## Phase 1: Context

On a PR branch: `gh pr view --json number,title,body,baseRefName,headRefName,url,files,commits,reviews`. On main/no PR:
ask for number/URL, then `gh pr checkout`.

- **Verify local HEAD:** `git rev-parse HEAD` vs `headRefOid`. Mismatch → `git pull --ff-only`; pull fails → use
  `gh pr diff` as source of truth; note desync in summary.
- **Collect:** title, body, linked issues, full diff, files, commits, base, size. Separate generated counts
  (codegen, lockfiles, snapshots, `linguist-generated` inflate size, not review surface). Lead size and stack advice
  with hand-written lines; recommend stacking large/mixed diffs.
  - Data dominates additions → grep path for writers too; check refresh docs before counting as generated.
    Unclear → `question:` how refreshed and why in Git.
- Before line review, summarize original ticket/thread in one sentence. Missing intent → ask, never infer from PR.
  Estimate minimum viable hand-written diff; several times larger → lead with size question.
  For each new module suggest reusing results over recomputing where feasible.
- **Review focus:** description's explicit asks → `review_focus` list of `{topic, files, question, severity-hint}`;
  drop boilerplate.
- **Claims:** parse description + commit messages for assertions (behavior, "no-op", perf, "tested X", "fixes Y") →
  `pr_claims`; every mode marks each Confirmed / Refuted / Unverified. Refuted → comment.
  - Event unreported/unhandled → list in-scope sibling emitters/handlers. Compare events and coverage across
    inputs beyond changed-field readers; note partial overlap and remaining gaps.
  - Empirical (mutations, test counts, gating, "fails without fix") → replay in detached scratch worktree;
    reading never confirms. `light`: one targeted run/claim or Unverified. Use repo entrypoint (Makefile, CI step,
    package script); ignore wrong-runner failures. Count tests in all scoped files at head; partial deficit ≠ Refuted.
  - For each new or changed negative fixture, pass a deliberately forbidden result through the real matcher
    and scoring gate. Require rejection for that violation before trusting the score; unrun → Unverified.
  - Guard claims ("cannot drift", "forces a bump", "no update flag") → replay the guard-test bypass probe in
    [`wk-adversarial-review`](../adversarial-review/README.md) Step 5 (every mode); a bypass → Refuted.
  - Treat each disclosed "not checked" property as a `pr_claims` item. List each cited CI run's artifacts;
    inspect relevant measurements for the right revision and conditions. Missing or mismatched → Unverified.
  - Check comments' proposed causes against verbatim errors in linked PRs; matching symptoms alone don't prove cause.
  - Recompute all figures (counts, timestamps, CI windows, env-specific failures) from primary data (CI API, logs);
    rerun author's experiment. Pair by result pattern, not next line (multiline payloads).
  - Repo tool unavailable → before scripting hash/checksum/count read all normalization (split, trim, line endings,
    excluded keys); mismatch stays Unverified, never Refuted, until logic matches.
  - Env-dependent claims ("fails locally", "CI-only") → replay under `env -i HOME="$HOME" PATH="$PATH"`, then add
    each gating var singly to attribute every difference (an inherited shell env makes a "local" replay CI-like).
  - Stale-content claims ("a reused image/cache ran old X") → grep which consumer reads the cached copy (a mount or
    path flag can shadow it), then hash X in a real run's artifact against both commits (embedded is not read).
  - Related PR "pending"/"lands first" → check merge state; if merged, revisit follow-ups. Merged stack parent
    fails `git merge-base --is-ancestor <parent-merge> origin/<base>` → dead intermediate branch; flag inherited diff,
    review only child's commits.
  - Check each PR commit's files against the final diff. Review surviving changes from merged children too;
    flag omissions or stale behavior in the title, description or queued squash message (if set) before approval.
  - Named sibling/stack interaction → run `git merge-tree --write-tree` on both pinned heads. Only on success,
    export the tree to a repo-safe scratch path outside system temp. Run applicable codegen, build and affected
    tests within mode limits. Clean merge alone → compatibility Unverified; isolate path failures from regressions.
  - Governance claims ("only X can change Y", "needs X's review") → read the effective branch rules per
    [`wk-gh`](../gh/README.md) (`pull_request` rule: `require_code_owner_review`, `required_approving_review_count`),
    `codeowners/errors`, and recent merges' approvers; bot approvals filling the count void the gate. CODEOWNERS
    syntax alone never confirms one.
  - Tee full test output to log, never `tail -1`; rerun bare FAIL before trusting.
  - "Fixed"/"addressed" → read cited file at PR head; file lists never prove fixes (base merges add base changes).
- **Config/frontmatter/policy data:** grep each touched key's readers; judge by consumer, never key name. Any mode/path
  ignoring it refutes unconditional claims; prove via existing pinning test (external mode setting → `question:`).
  - In-repo resolver → diff effective base/head outputs, not rows: each touched key, each rule's glob inputs, every
    actor/modifier. Check loosenings as claims (new rules can activate global modifiers).
  - Pattern transform claim (scrubber, masker, normalizer) → run randomized sample of claimed class on base/head;
    report hit rate. (Partial shape matches make one hand-picked value inconclusive either way.)
  - Multi-stage LLM prompt or policy diff → map each changed rule to its enforcing stage. Read downstream instructions
    for allowed and forbidden rejection reasons.
    Compare drops/inputs for the affected check and peers on the same random sample of local run artifacts.
    Split accuracy claims at the prior change's merge time; require labeled outcomes, not drop rates. Missing evidence
    or empty sample → Unverified.
- Announce: > "Reviewing PR #N (`{mode}`): *title* — X files, Y commits. Base: `{base}`. Author asks: {k}. Claims:
  {c}. Focus: {user_focus | none}."
- **Architecture:** run the [`wk-arch-review`](../arch-review/README.md) detector over `gh pr diff <n> --name-only`.
  Clearance at `.review-playground/.arch-cleared-{SHA}.json` → consume; else `Skill(wk-arch-review, args="<path |
  PR>")`. Fold findings into Phase 3/4.
- **HARD RULE — spec-doc claims about existing code are Unverified.** Named structs/fields, "reuses X", "~N-line port" →
  grep/read to confirm; batch to one subagent. Re-verify a posted finding once a later result contradicts it.
- **Design:** diff touches styles/tokens/theme/components/stories/a11y → `Skill(wk-design-review, args="consult <n>")`
  before Phase 3.

## Phase 2: Existing review comments

Fetch [threads](references/graphql-unresolved-threads.md).

- **Stale** (`position` null, file changed since `updated_at`, or line content differs) → **stale (fixed)** /
  **stale (unclear)**; otherwise **active**. Absent file named in body → **stale (superseded)** unless renamed:
  give verifiers old→new path map; match by content, not `path`+`line`.
- **HARD RULE:** Never resolve threads without explicit user consent. Present list, confirm, match by
  `path`+`line`+`body`, resolve via GraphQL mutation.
- **Queues:** `bot_findings_to_validate` (active bot comments → Phase 3) and exclusion list `(file, line_range,
  topic)` → prevents dupes. Re-scope bot severity: grep trigger + one hop downstream.
- **Re-review:** follow up prior own comments before new issues. Edits prove attempts only; run all
  [per-finding checks](references/re-review-follow-up.md).
- **Own pending draft** (current user's `state: PENDING`, interrupted run or user draft) → fetch body and
  `/reviews/{id}/comments` now. Re-verify footer-marked candidates in Phase 3; never exclusion-list or re-review
  (author hasn't seen them). Keep user's unfootered comments verbatim. Re-anchor, disclose in Phase 4,
  [recreate or reuse in Phase 5](references/posting-pending-review.md#append-to-existing-pending-review).

## Phase 3: Adversarial investigation

Per [mode](#review-modes), consume `.review-playground/.cleared-{HEAD_SHA}.json` if present; else
(`medium`/`heavy`) dispatch `Skill(wk-adversarial-review)`. Prioritize `review_focus`; include Phase 1 `wk-arch-review`
findings. Mark exclusion hits `[COVERED]`. Map `blocker` → Phase 4 `concern`; keep `suggestion`/`question`.
Agent verdicts trump static reasoning; drop/revise refuted candidates.

**HARD RULE — logic-bearing findings need empirical proof.** Executable logic (incl. `wk-arch-review` findings) → drive
the real implementation or a faithful harness with adversarial inputs; record PASS/FAIL before Phase 4. Never compose
comments from un-run reasoning.

- **No container of your own → borrow one only for dependency-injected code** (no DB, network, or shared state); needs
  real services → Unverified, or ask. Copy/match/scope/cleanup steps:
  [harness](references/concurrency-lock-harness.md#borrowed-container-probes).
- **Concurrency/lock findings need real separate connections** — a single-connection spec (transactional fixtures,
  one snapshot) never faithfully harnesses a deadlock or race claim; compare against a mutant. Winner/losers and
  stale-snapshot recipes: [harness](references/concurrency-lock-harness.md).

**HARD RULE — check derivation before contradicting a figure.** Grep the artifact for its derivation rule; read a timing
constant's whole comment block before replacing it. Refuted but derivation unstated → clarity suggestion, not drop.
Failing line not in diff → environmental.

**Context-dependent logic** → check each env var or event/payload key in real production inputs (CI job env, logged
payload), not just setter code. (Always empty on one trigger path → dead branch.)

**Every-mode checks:**

- **Shared files:** `command grep -rl` each path; resolve added/edited numbered or named references (rule, step,
  section) in every consumer. (Same number can mean different rules per includer, invisible in diff.)
- **Reworded/relaxed headline, warning or severity** ("doesn't block") → test each branch rendering it or its finding
  (incomplete coverage, muted, collapsed, error). One stale branch refutes it; default-only reviews miss these.
- **Guard/permission doc edits:** run `git log -S '<phrase>' -- <file>` on old and new wording. Restoring a deliberate
  base deletion → stale-branch regression disguised as routine edit; verify claimed control at source.
- **New external API calls:** compare credential scope at mint (workflow `permissions:`, app-token step, service-account
  role) to documented endpoint requirement. Missing → `question:` naming scope. (Fake HTTP specs pass despite universal
  production 403 errors; fail-closed handling silently denies.)

**Bot findings:** validate each with the same engine → `Confirmed` / `Refuted` / `Inconclusive`; never skip.

**Verifier severity is provisional** (refuters inflate minor issues, blocking approval):

- Quote Phase 4 definitions verbatim in every verifier prompt. Before approval gate downgrade every verifier
  `concern` outside correctness/security/data-loss to `suggestion`.
- Require each verifier's `blocker` preconditions. Assume shipped defaults if unstated; non-default config
  (even typo) → `suggestion` (custom-only data loss isn't critical as shipped); unpinned external behavior → `question`.
- Advisory gate prompt/policy diff → brief: `concern` only for wholly unreported real failures.

## Phase 4: Review comments

Group ≥3 symptoms per cause into one design comment at source; keep highest severity and evidence.

No cap. Inline: bugs, suggestions, genuine intent/behavior questions; no narration, generic praise or bot agreements.
Default approve-with-concerns. Use 1–2 sentences; say "concern"/"limitation", never "blocker" to authors.

- Severity: **`concern:`** critical/security/data-loss (sparingly); **`suggestion:`** style/naming/refactoring
  (default); **`question:`** genuine uncertainty; **`praise:`** non-obvious patterns (generic → omit).
- **Never post a lintable nit** (width, wrapping, whitespace, import order, quote style), configured or not; a missing
  lint rule that matters → one change-wide body suggestion to add it. Never review by your own authoring rules.
- Body: `**{severity}:** {observation}` + optional context/evidence/fix.
- Requested follow-up tickets → search via [`wk-jira`](../jira/README.md) for the relevant epic before filing;
  cite confirmed key inline only if safe.
- Always flag opaque agent-made identifiers in human-facing output, docs or prompts (code-like IDs, batch/round numbers,
  "rule N" without a repo list) → `suggestion:` for a readable name or legend.
- **HARD RULE — attribute agent evidence:** "My agent ran `<X>` and found `<Y>`", never bare "I verified" — in inline
  comments and body. Bare first-person only for the human's own posture.
- Concrete diff-line replacements → prefer ` ```suggestion ` fences;
  [whitespace, ranges, out-of-diff rules](references/suggestion-fences.md).
- Wrap hostile payloads (repros, inputs) in code spans/fences in both drafts (agent and user);
  bare `@<team>`, `#<n>` or URL pings or links on post.
- **HARD RULE — no duplicates** (same file/line range + same concern). Check the Phase 2 exclusion list. Human dup →
  skip if it holds; reply only with new info or evidenced disagreement. Bot dup → Phase 3 outcome per
  [bot validation](references/bot-finding-validation.md); Confirmed → silent skip.
- **HARD RULE — valid positions.** Every comment targets a diff line. `+` and context = valid `RIGHT`; removed = not.
  ±5 same hunk → move; else review body (`comments[]` takes no file-level items — 422).
- Answer every author `review_focus` item inline or in body `Re: <question>` (unanswered = gap); mark
  `answered: inline | body | open`. `source: user` items → terminal only ([Focus Argument](#focus-argument)).

Show numbered summary (`1. [concern] src/auth.ts:42 — description`). End with Phase 2 draft recreate-or-reuse
disclosure if applicable. Never ask to post; proceed directly to Phase 5 this turn.

## Phase 5: Post review

**HARD RULE:** Auto-create pending review after Phase 4 unless user said "don't post"/"wait"/"let me review first". User
submits from GitHub UI; never call submit/approve/request-changes — sole exception: [Approve Flag](#approve-flag) gate
passes → submit that pending review as `APPROVE`, never `COMMENT`/`REQUEST_CHANGES`. Omit `event` from the create
POST (422 on `"PENDING"`).

Recheck the head before each POST, append by delete+recreate, post follow-ups live:
[posting steps](references/posting-pending-review.md). **Head moved since Phase 1 → never post
the stale payload**; run its five-step re-derive at the new head.

**HARD RULE — the draft DELETE is a destructive write a permission layer may deny.** Write the union payload (every
unfootered comment verbatim) to disk first; DELETE as its own Bash call. Denied (hook-rewrite → one identical retry
first) → stop with the draft intact; never route around it (submit, second review, live comments). Hand-off and
post-DELETE POST denial: [ordered steps](references/posting-pending-review.md#append-to-existing-pending-review).

**HARD RULE — the POST is its own single Bash call**, never chained with footer build, payload write, footer gate, or
`open`. Payload via the Write tool, never inline `jq -n '…'` or any single-quoted shell string (an apostrophe in a body
ends the quote). Denied with `a hook changed this call's input` → retry the identical POST once
([`wk-env`](../env/README.md) Step 3.6); denied again → stop, report the payload path, ask the user to re-authorize or
post it. 5xx or a submit error → list the PR's reviews before any retry or failure report (a 422 can follow a
recorded approval).

**HARD RULE — distinct findings anchor at their own line** — never buried in a reply on an adjacent thread. Replies
only continue the *same* finding.

**HARD RULE — the body is the verdict line plus the `wk-gh` footer, with or without concerns.** Verdict: `LGTM 🚀`
(clean), `LGTM, one minor nit` / `LGTM, two minor questions`, or `Approving with concerns`. Inline comments carry the
substance.

- Never in the body: `— <risk>` suffix, thread pointers, praise/"the rest looks right", process meta-commentary
  (review depth, what was checked), bot/duplicate-thread bookkeeping, restated inline findings, diff narration.
- One extra sentence each, only for: a change-wide concern with no inline anchor; a `Re:` answer to an un-anchored
  author `review_focus` item; an evidenced bot reply per [bot validation](references/bot-finding-validation.md);
  the auto-merge-disabled note per [Approve Flag](#approve-flag).
- **HARD RULE — pre-POST body gate:** count sentences before the footer; cut any past the verdict that is not one of
  those four. First line must be a verdict token above — no lead-in, narration, praise-adjective opener, or finding
  first. Text-only draft (no API) keeps the shape: verdict line, then findings as an inline-comment list.

**HARD RULE — open URL on every create/recreate**, parsed response or not; parse failure → re-query `html_url`, never
drop the open. `open` denied → print `html_url` in the summary; never retry. Trust `path`+`body`, not
`line` for verification.

> "Pending review with N comments — {html_url}. Submit on GitHub when ready."

Approved → > "Approved with N comments — {html_url}."

**Always print the exact posted body — verdict line plus footer — in a fenced `markdown` block in the terminal** after
every create, recreate, or approve. (GitHub's pending-review UI may drop the root comment at submit; the user pastes
it back by hand.)

## Post-Completion

**Important:** Invoke `wk-learn pr-review` on every run, approved or pending.
