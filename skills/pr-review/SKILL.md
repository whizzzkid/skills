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
  version: "2026.12.31-221843"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# PR Review

Authenticated `gh` + GitHub remote → context → [`wk-adversarial-review`](../adversarial-review/README.md)
→ pending review with encouraging, critical inline comments.

**HARD RULE:** Follow [`wk-gh`](../gh/README.md) for all GitHub I/O. Invoke via Skill before drafting;
footer on body and every inline comment.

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
- **Phase 5 approve gate:** require recorded proof (claim ledger, Phase 2 outcomes); never rely on recall.
  Missing proof → fail closed (irreversible).
  - Smaller PR preference = focus, not an open question; assess size in Phase 1. Ambiguous intent → ask once first.
    Unmet approval condition or open size/necessity question → pending. Other questions, suggestions and praise pass.
  - Every `pr_claims` item Confirmed/Refuted/Unverified; comment on each Refuted item.
  - Phase 2 complete: classify threads; route all `bot_findings_to_validate` through Phase 3.
  - No current `concern:` (incl. Phase 3 `blocker`), open prior own concern or `blocked` adversarial/arch verdict.
  - User ≠ author (self-approval → 422).
  - **No failing required check.** Re-query live (Phase 1 pending can turn green/red):
    `gh pr view --json headRefOid,statusCheckRollup` (`headRefOid` must equal `PR_HEAD`) + branch required-status
    list per [`wk-gh`](../gh/README.md); apply its rollup union. Name pending/absent required checks in
    terminal; neither fails.
- **HARD RULE — auto-merge makes approval the merge trigger.** Include `autoMergeRequest` in that query.
  Non-null + any `suggestion:`/`question:`/author-actionable `Re:` → disable before submit and add
  [body note](references/posting-pending-review.md#submit-as-approval-approve-flag-only)
  (final approval can merge in minutes, before comments are read). Disable fails → pending
  ("auto-merge on and could not be disabled"). Nothing actionable → approve as-is (merge intended).
  Report state + action in terminal.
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
- **Claims:** extract `pr_claims` from description + commit messages (behavior, no-op, perf, tests, fixes).
  Every mode: mark each Confirmed/Refuted/Unverified; comment on Refuted.
  - "Mirrors X" → diff against X; check its PR threads for deferred safeguards. Test numeric claims against
    X's live output (authorized read-only, within mode limits) and an exact same-window baseline or mark Unverified.
  - Event unreported/unhandled → list in-scope sibling emitters/handlers; compare events and coverage across inputs
    beyond changed-field readers. Note partial overlap and gaps.
  - Empirical (mutations, test counts, gating, "fails without fix") → replay in detached scratch worktree;
    reading never confirms. `light`: one targeted run/claim or Unverified. Use repo entrypoint (Makefile, CI,
    package script); ignore wrong-runner failures. Count tests in all scoped head files; partial deficit ≠ Refuted.
  - Each new/changed negative fixture → feed a forbidden result through real matcher and scoring gate.
    Trust score only on rejection for that violation; unrun → Unverified.
  - Guard claims ("cannot drift", "forces a bump", "no update flag") → replay the guard-test bypass probe in
    [`wk-adversarial-review`](../adversarial-review/README.md) Step 5 (every mode); a bypass → Refuted.
  - Add each disclosed "not checked" property to `pr_claims`. List artifacts per cited CI run; inspect relevant
    measures for correct revision and conditions. Missing/mismatched → Unverified.
  - Check comments' causal claims against linked PRs' verbatim errors (same symptom ≠ same cause).
  - Recompute all figures (counts, timestamps, CI windows, env-specific failures) from CI API/logs or other primary
    data; rerun author's experiment. Pair by result pattern, not next line (multiline payloads).
  - Repo tool unavailable → read all normalization (split, trim, line endings, excluded keys) before scripting
    hash/checksum/count. Mismatch → Unverified, never Refuted until logic matches.
  - Env-dependent ("local", "CI-only") → replay under `env -i HOME="$HOME" PATH="$PATH"`; add gating vars singly
    to explain each difference (inherited env can mimic CI).
  - Stale content (image/cache) → grep which consumer reads cached X (mount/path flag may shadow it); hash X in real run
    artifact against both commits (embedded ≠ read).
  - Related PR "pending"/"lands first" → check merge state. Merged → revisit follow-ups; merged stack parent fails
    `git merge-base --is-ancestor <parent-merge> origin/<base>` → dead intermediate branch; flag inherited diff,
    review child commits only.
  - Diff each commit's files against final PR; review surviving merged-child changes. Before approval flag
    omissions/stale behavior in title, description or queued squash message (if set).
  - Named sibling/stack interaction → `git merge-tree --write-tree` on pinned heads. Only on success export tree
    to repo-safe scratch outside system temp; run applicable codegen, build and affected tests within mode limits.
    Clean merge alone → compatibility Unverified; isolate path failures from regressions.
  - Atomic stack readiness → fetch and pin current default and all layer heads. Run that merge probe against
    default: top first (conflict → not ready), then bottom-up per layer. Test integrated top as above.
    Stale inputs or skipped tests → Unverified.
    - Rehearse migrations on disposable local default-branch schema with synthetic existing rows.
      Verify each runs; if schema load pre-marks pending versions, clear only those stack markers
      after confirming changes absent. Never alter shared migration history.
  - Governance (who can change/must review) → read effective branch rules per [`wk-gh`](../gh/README.md)
    (`pull_request`: `require_code_owner_review`, `required_approving_review_count`), `codeowners/errors` and recent
    merges' approvers. Bots filling count void gate; CODEOWNERS syntax alone never proves it.
  - Tee full test output to log, never `tail -1`; rerun bare FAIL before trusting.
  - "Fixed"/"addressed" → read cited file at PR head; file lists never prove fixes (base merges add base changes).
- **Config/frontmatter/policy data:** grep readers per touched key; trust consumer, not name. Any mode/path
  ignoring it refutes blanket claims; prove via existing pinning test (external mode setting → `question:`).
  - In-repo resolver → diff effective base/head outputs, not rows, across touched keys, each rule's glob inputs
    and all actors/modifiers. Check loosenings as claims (new rules may activate global modifiers).
  - Pattern transforms (scrub/mask/normalize) → random sample of claimed class on base/head; report hit rate
    (partial matches make one picked value inconclusive).
  - LLM prompt/policy probes (when authorized) → read production model ID from runner config. Replay identical
    inputs on base/head with that model and production-equivalent source access (changed files and callers).
    State gaps beside each rate; model or context mismatch → production claims Unverified.
    - Multi-stage → map changed rules to enforcing stages; read downstream allowed/forbidden rejection reasons.
      Compare affected and peer drops/inputs on the same random local run sample. Split accuracy at prior merge;
      require labeled outcomes, not drop rates. Empty/missing → Unverified.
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

- Null `position`, file changed since `updated_at` or line differs → **stale (fixed)** / **stale (unclear)**;
  else **active**. Missing file named in body → **stale (superseded)** unless renamed: give verifiers old→new
  paths; match content, not `path`+`line`.
- **HARD RULE:** Never resolve threads without explicit user consent. Present list, confirm, match by
  `path`+`line`+`body`, resolve via GraphQL mutation.
- Queue active bot comments in `bot_findings_to_validate` → Phase 3; re-scope severity via grep of trigger + one hop
  downstream. Build exclusion list `(file, line_range, topic)` to prevent duplicates.
- **Re-review:** prior own comments first; edits prove attempts only.
  Run all [per-finding checks](references/re-review-follow-up.md).
- **Own pending draft** (`state: PENDING`, interrupted or user-written) → fetch body and `/reviews/{id}/comments` now.
  Re-verify footer-marked candidates in Phase 3; never exclusion-list or re-review (author hasn't seen them).
  Preserve user's unfootered comments verbatim. Re-anchor, disclose in Phase 4,
  [recreate or reuse in Phase 5](references/posting-pending-review.md#append-to-existing-pending-review).

## Phase 3: Adversarial investigation

Per [mode](#review-modes), consume `.review-playground/.cleared-{HEAD_SHA}.json` if present; else
(`medium`/`heavy`) dispatch `Skill(wk-adversarial-review)`. Prioritize `review_focus`; include Phase 1 `wk-arch-review`
findings. Mark exclusion hits `[COVERED]`. Map `blocker` → Phase 4 `concern`; keep `suggestion`/`question`.
Agent verdicts trump static reasoning; drop/revise refuted candidates.

**HARD RULE — logic-bearing findings need empirical proof.** Include `wk-arch-review` findings. Drive real code
or faithful harness with adversarial inputs; record PASS/FAIL before Phase 4. Never draft from unrun reasoning.

- No container → borrow only for injected dependencies (no DB/network/shared state); real services →
  Unverified or ask. [Procedure](references/concurrency-lock-harness.md#borrowed-container-probes).
- Locks/concurrency → real separate connections; compare to mutant (one connection/snapshot as in
  transactional fixtures can't model races/deadlocks). [Harness](references/concurrency-lock-harness.md).

**HARD RULE — check derivation before contradicting a figure.** Grep artifact for derivation; read full comment
block before replacing a timing constant. Refuted but derivation unstated → clarity suggestion, not drop.
Failing line outside diff → environmental.

**Context-dependent logic:** check each env var or event/payload key in real production inputs (CI job env,
logged payload), not just setters (always empty on one trigger → dead branch).

**Every-mode checks:**

- **Shared files:** `command grep -rl` each path; resolve added/edited numbered/named rule, step or section refs
  in every consumer (same number can mean different rules per includer, invisible in diff).
- **Reworded/relaxed headline, warning or severity** → test all branches showing it or its finding (incomplete
  coverage, muted, collapsed, error). Default-only misses stale branches; one refutes claim.
- **Guard/permission docs:** `git log -S '<phrase>' -- <file>` on old and new wording. Restored deliberate base
  deletion → hidden stale-branch regression; verify control at source.
- **New external API calls:** compare minted scope (workflow `permissions:`, app-token step, service-account role)
  to documented endpoint need. Missing → `question:` naming scope (fake specs pass despite universal production
  403 errors; fail-closed silently denies).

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
- **Never post lintable nits** (width, wrap, whitespace, import order, quote style), configured or not.
  Important missing lint rule → one change-wide body suggestion to add it. Never apply personal authoring rules.
- Body: `**{severity}:** {observation}` + optional context/evidence/fix.
- Requested follow-up tickets → search for relevant epic via [`wk-jira`](../jira/README.md) before filing;
  cite confirmed key inline only if safe.
- Opaque agent-made IDs in human-facing output/docs/prompts (code-like IDs, batch/round numbers, "rule N" without repo
  list) → always flag with `suggestion:` for readable name/legend.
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

**HARD RULE:** After Phase 4 auto-create pending unless user pauses ("don't post"/"wait"/"let me review first").
Omit `event` (422 on `"PENDING"`). User submits in GitHub UI; never submit/approve/request changes except
[Approve Flag](#approve-flag) pass → submit pending as `APPROVE` only, never `COMMENT`/`REQUEST_CHANGES`.

- After long probes, refresh `headRefOid` and `autoMergeRequest` before building the payload.
  Head moved → re-derive per posting steps below. Use live merge state; still run all submit checks.
- Follow [posting steps](references/posting-pending-review.md): recheck head before each POST, append via
  delete+recreate, follow up live. **Head moved since Phase 1 → never post stale payload**; re-derive in five steps.
- **HARD RULE — draft DELETE is destructive and can be denied.** First save union payload to disk (unfootered comments
  verbatim). DELETE alone in Bash. Denied (hook rewrite → one identical retry first) → stop, draft intact;
  never bypass via submit, second review or live comments.
  [Hand-off + post-DELETE POST denial](references/posting-pending-review.md#append-to-existing-pending-review).
- **HARD RULE — POST alone in Bash**, never chain footer build/gate, payload write or `open`.
  Write tool only, never inline `jq -n '…'` or single-quoted shell strings (body apostrophes break quoting).
  `a hook changed this call's input` → retry identical POST once ([`wk-env`](../env/README.md) Step 3.6);
  denied again → stop, report payload path, ask user to re-authorize or post.
  5xx or submit error → list PR reviews before retry or failure report (422 can follow recorded approval).
- **HARD RULE — distinct findings anchor on their own line**, never in adjacent replies. Reply only on the same finding.

**HARD RULE — body = verdict line + `wk-gh` footer, with or without concerns.** Keep substance inline.

- Lead with `LGTM 🚀` (clean), `LGTM, one minor nit` / `LGTM, two minor questions`, or `Approving with concerns`.
- Exclude `— <risk>` suffix, thread pointers, praise/"the rest looks right", process notes (depth, checks),
  bot/duplicate-thread bookkeeping, repeated inline findings and diff narration.
- Allow one extra sentence each only for: unanchored change-wide concern; `Re:` to unanchored author
  `review_focus`; [evidenced bot reply](references/bot-finding-validation.md);
  [auto-merge-disabled note](#approve-flag).
- **HARD RULE — pre-POST body gate:** count pre-footer sentences; cut extras outside those four. Require first line =
  verdict token above (no lead-in, narration, praise adjective or finding first). Text-only draft (no API): verdict line
  then inline-comment list.

**HARD RULE — open URL on every create/recreate**, parsed response or not; parse failure → re-query `html_url`, never
drop the open. `open` denied → print `html_url` in the summary; never retry. Trust `path`+`body`, not
`line` for verification.

> "Pending review with N comments — {html_url}. Submit on GitHub when ready."

Approved → > "Approved with N comments — {html_url}."

**After every create, recreate or approval, echo exact posted body (verdict + footer) in a fenced `markdown`
block in terminal** (user can paste it back if GitHub drops the root comment at submit).

## Post-Completion

**Important:** Invoke `wk-learn pr-review` on every run, approved or pending.
