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
  submits an approval when no concern or blocker remains; else pending.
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
  version: "2026.12.11-175722"
  model:
    openai: gpt-5.6-sol
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# PR Review

Gather context → delegate to [`wk-adversarial-review`](../adversarial-review/README.md) → post encouraging but critical
inline comments as a pending GitHub review. Needs authenticated `gh` + a GitHub remote.

**HARD RULE:** All GitHub reads/writes follow [`wk-gh`](../gh/README.md). Invoke it (Skill tool) before drafting any
review body or comment; footer goes on the body and every inline comment.

**HARD RULE — optional reviewers require current-task opt-in.** Never launch an optional local/external model reviewer
unless the user requests it in this task; existing CI output is evidence, not authorization. Phase-owned dispatches
remain mandatory: `wk-adversarial-review`, `wk-arch-review`, `wk-design-review` — except where `light` mode defers
them below.

## Review Modes

Args parse positionally, all optional: mode → `approve` → PR number/URL → focus (the rest). Mode tokens `light` |
`medium` | `heavy` (case-insensitive); none → `medium`. "quick"/"skim" → `light`; "deep"/"exhaustive" → `heavy` (still
confirms).

- **`light`** (diff, description, `pr_claims` validated; objective static review; a few minutes): **Important:** Phases
  1, 2, 4, 5 in full — the time box shortens phases, never skips one; Phase 3 consumes an existing clearance record only
  — never dispatches `wk-adversarial-review`. Arch/design detectors still run; a hit is not dispatched → tell the user
  in the terminal to re-run at `medium`.
  - Logic-bearing finding → prove it with one targeted run (single command, test, or snippet); unrun → post as
    `question:`, never `concern:` (the Phase 3 proof rule still binds, scaled down).
- **`medium`** (10–15 min): every phase as written. The adversarial harness attacks each changed behavior on multiple
  axes — invalid/hostile input, boundaries, ordering/concurrency, dependency failure, backward compatibility. Functional
  review traces each changed entrypoint caller → callee.
- **`heavy`** (unbounded): **HARD RULE — confirm before heavy.** `AskUserQuestion` with the cost (wall time, local
  processes, dependency installs) before any heavy-only step; declined → `medium`. Non-interactive caller (dispatched
  subagent, loop) → run `medium`, report "heavy requested, not confirmed". Then add every step in
  [`references/heavy-mode.md`](references/heavy-mode.md): run the change, every local gate, path matrix.
  - **Local only:** never deploy, push, hit shared/production environments, or load real customer data (a run is
    verification, not a release).
- **Time box:** soft, checked at phase boundaries. Over budget → finish the current phase, post what is proven, list
  uncovered items in the terminal; never silently truncate.
  - **Important:** the time box never drops a phase-owned dispatch — over budget → dispatch, report the overrun in the
    terminal (a disclosed skip is still a skip).

## Approve Flag

`approve` token (case-insensitive) → `APPROVE = true`; absent → pending review only; the word inside focus text is
never the flag.

- **HARD RULE — approval needs the literal token from the user in this task.** Never infer it from tone ("looks
  fine", "ship it"), a prior task, or a dispatching caller's prompt; dispatched subagents and loops never approve
  (approval is irreversible and speaks for the user).
- **Approve gate — all must hold at Phase 5, else hold as pending:** every `pr_claims` item marked
  Confirmed/Refuted/Unverified and each Refuted one commented; Phase 2 completed (threads classified, every
  `bot_findings_to_validate` item routed through Phase 3); zero `concern:` comments in this review (`blocker` maps
  there in Phase 3); adversarial/arch verdict not `blocked`; no prior own concern still open (Phase 2 re-review); no
  failing required check (live re-query below); current user is not the PR author (GitHub 422s self-approval).
  `suggestion:`/`question:`/`praise:` never block.
  - Check each precondition against its recorded artifact (claim ledger, Phase 2 queue outcomes), never recall — a
    skipped phase leaves none, so the gate fails closed (approval cannot be withdrawn once submitted).
  - **Required checks are live state — re-query at the gate, never reuse Phase 1 data** (pending then can be green
    or red now). In the same step as the head recheck, read `gh pr view --json headRefOid,statusCheckRollup`
    (`headRefOid` must equal `PR_HEAD`) and the branch's required-status list per [`wk-gh`](../gh/README.md); judge
    entries by its rollup union rules. Required check pending or not yet posted → not failing; name it in the terminal.
- **HARD RULE — auto-merge makes approval the merge trigger.** That live query also reads `autoMergeRequest`:
  non-null + any `suggestion:`/`question:`/author-actionable `Re:` → `gh pr merge <n> --disable-auto` (own Bash call)
  before submitting, plus one body sentence that auto-merge was disabled so comments land first; disable fails →
  pending ("auto-merge on and could not be disabled"). No actionable comment → approve as-is (merging is intended).
  Report auto-merge state + action in the terminal. (Approval as the last missing requirement merges in minutes, before
  the author reads a comment.)
- Gate fails → post pending as usual; tell the terminal "approve requested; held as pending: {reasons}".
- **Approve submit denied by the permission layer** → never retry, resubmit as `COMMENT`, or open a second review;
  report and preflight per [`references/permission-denials.md`](references/permission-denials.md).

## Focus Argument

`user_focus` = free text after the last recognized token (quotes optional); empty → none. **Extra care, not
exclusive scope** — never suppresses other findings. Phase 1 ranks it first; Phase 3 passes it verbatim to
`wk-adversarial-review`, ≥1 targeted run per item in every mode; outcomes go to the terminal, never the body. Steps:
[`references/focus-argument.md`](references/focus-argument.md).

## Phase 1: Context

On a PR branch: `gh pr view --json number,title,body,baseRefName,headRefName,url,files,commits,reviews`. On main/no PR:
ask for number/URL, then `gh pr checkout`.

- **Verify local HEAD:** `git rev-parse HEAD` vs `headRefOid`. Mismatch → `git pull --ff-only`; pull fails → use
  `gh pr diff` as source of truth; note desync in summary.
- **Collect:** title, body, linked issues, full diff, changed files, commits, base, size. Recommend a stack when large
  or mixing concerns; count generated files (codegen, lockfiles, snapshots, `linguist-generated`) separately and lead
  the size note and stack call with hand-written lines (generated bulk inflates size, not review surface).
- **Review focus:** parse the description for explicit asks → `review_focus` list of `{topic, files, question,
  severity-hint}`; drop boilerplate. Prioritize them in Phase 3; answer every ask in Phase 4 (unanswered = gap).
- **Claims:** parse description + commit messages for assertions (behavior, "no-op", perf, "tested X", "fixes Y") →
  `pr_claims`; every mode marks each Confirmed / Refuted / Unverified. Refuted → comment.
  - Empirical claims (mutation results, test counts, gating, "fails without the fix") → replay in a detached scratch
    worktree; reading alone never confirms them. `light` caps at one targeted run per claim, else Unverified.
    Take the runner from the repo's test entrypoint (Makefile, CI step, package script); a wrong-runner failure is
    not that run. Check counts at the head commit over every test file in the claimed scope (a partial run's
    shortfall is not Refuted).
  - Guard claims ("cannot drift", "forces a bump", "no update flag") → replay the guard-test bypass probe in
    [`wk-adversarial-review`](../adversarial-review/README.md) Step 5 (every mode); a bypass → Refuted.
  - Cited figures (counts, timestamps, CI windows, "fails in env X not Y") → re-derive from primary data (CI API,
    logs), rerun the author's experiment; most figures checking out never confirms the rest. Pair log events
    by matching the result line's pattern, never the next physical line (payloads span lines).
  - Repo tool cannot run, so a hash/checksum/count is recomputed by a script → first read the tool's every
    normalization step (split, trim, line endings, excluded keys); a mismatch stays Unverified, never Refuted, until
    the script matches the tool's logic.
  - Env-dependent claims ("fails locally", "CI-only") → replay under `env -i HOME="$HOME" PATH="$PATH"`, then add
    each gating var singly to attribute every difference (an inherited shell env makes a "local" replay CI-like).
  - Stale-content claims ("a reused image/cache ran old X") → grep which consumer reads the cached copy (a mount or
    path flag can shadow it), then hash X in a real run's artifact against both commits (embedded is not read).
  - Related PRs called pending or "lands first" → check merge state; merged → re-check the follow-up steps it
    predicted. Merged stack parent not an ancestor (`git merge-base --is-ancestor <parent-merge> origin/<base>`) → it
    landed on a dead intermediate branch and the child's diff carries its changes — scope to the child's own commits
    and flag it.
  - Governance claims ("only X can change Y", "needs X's review") → read the effective branch rules per
    [`wk-gh`](../gh/README.md) (`pull_request` rule: `require_code_owner_review`, `required_approving_review_count`),
    `codeowners/errors`, and recent merges' approvers; bot approvals filling the count void the gate. CODEOWNERS
    syntax alone never confirms one.
  - Tee full test output to a log, never `tail -1`; rerun a bare FAIL before treating it as real.
  - "Fixed"/"addressed" claims → read the cited file at the PR head; a compare range spanning a base merge carries
    base changes, so a changed-file list never proves a fix.
- **Config/frontmatter/policy data → judge by its consumer, never the key's name.** Grep each touched key's readers:
  a mode or path that skips it refutes an unqualified claim; prove with an existing pinning test (mode set outside the
  repo → `question:`). In-repo resolver → diff effective outputs base vs head, not rows: every touched key, inputs
  from each rule's globs, each actor/modifier; a loosened output is a claim to check (a new rule can activate global
  modifiers).
  - Claim about a pattern-based transform's effect on a value class (scrubber, masker, normalizer) → drive a
    randomized sample of that class through base and head; report the hit rate, never one hand-picked value (shape
    matching acts on some values only, so one sample proves neither way).
- Announce: > "Reviewing PR #N (`{mode}`): *title* — X files, Y commits. Base: `{base}`. Author asks: {k}. Claims:
  {c}. Focus: {user_focus | none}."
- **Architecture:** run the [`wk-arch-review`](../arch-review/README.md) detector over `gh pr diff <n> --name-only`.
  Clearance at `.review-playground/.arch-cleared-{SHA}.json` → consume; else `Skill(wk-arch-review, args="<path |
  PR>")`. Fold findings into Phase 3/4.
- **HARD RULE — spec-doc claims about existing code are Unverified.** Named structs/fields, "reuses X", "~N-line port" →
  grep/read to confirm; batch to one subagent. Re-verify a posted finding the moment a later result
  contradicts it.
- **Design:** diff touches styles/tokens/theme/components/stories/a11y → `Skill(wk-design-review, args="consult <n>")`
  before Phase 3.

## Phase 2: Existing review comments

Fetch, classify stale threads, build the exclusion list via
[`references/graphql-unresolved-threads.md`](references/graphql-unresolved-threads.md).

- **Stale when:** `position` null; file changed after `updated_at`; line content mismatches. Categorize **stale
  (fixed)** / **stale (unclear)** / **active**; bodies naming absent files → **stale (superseded)** — unless renamed:
  hand verifiers the old→new path map; match threads by content, not `path`+`line`.
- **HARD RULE:** Never resolve threads without explicit user consent. Present list, confirm, match by
  `path`+`line`+`body`, resolve via GraphQL mutation.
- **Queues:** `bot_findings_to_validate` (active bot comments → Phase 3) and exclusion list `(file, line_range,
  topic)` → prevents dupes. Re-scope bot severity: grep trigger + one hop downstream.
- **Re-review:** prior own comments → close the loop before new issues per
  [references/re-review-follow-up.md](references/re-review-follow-up.md); a modified file proves an attempt, not a fix —
  run its per-finding checks (pattern-wide grep, fix-made contradictions, your applied suggestions as new code).
- **Own pending draft** (current user's `state: PENDING` review — an interrupted run or the user's own draft) → fetch
  its body + `/reviews/{id}/comments` now. Footer-marked comments are unverified candidates: re-verify in Phase 3;
  never exclusion-list or re-review entries (the author never saw them). Unfootered comments are the user's → carry
  verbatim. Re-anchor + Phase 5 recreate (a second create 422s) or no-delta reuse:
  [posting-pending-review](references/posting-pending-review.md#append-to-existing-pending-review).

## Phase 3: Adversarial investigation

Scope per [Review Modes](#review-modes). Clearance at `.review-playground/.cleared-{HEAD_SHA}.json` → consume; else
(`medium`/`heavy`) dispatch `Skill(wk-adversarial-review)`. Prioritize `review_focus`; fold Phase 1 `wk-arch-review`
findings; mark exclusion-list overlaps `[COVERED]`; map `blocker` → Phase 4 `concern` (`suggestion`/`question` pass
through). Agent verdicts override static reasoning — drop/revise candidates the results refute.

**HARD RULE — logic-bearing findings need empirical proof.** Executable logic (incl. `wk-arch-review` findings) → drive
the real implementation or a faithful harness with adversarial inputs; record PASS/FAIL before Phase 4. Never compose
comments from un-run reasoning.

- **No container of your own → borrow one only for dependency-injected code** (no DB, network, or shared state); needs
  real services → Unverified, or ask. Copy/match/scope/cleanup steps:
  [`references/concurrency-lock-harness.md`](references/concurrency-lock-harness.md#borrowed-container-probes).

- **Concurrency/lock findings need real separate connections.** A single-connection spec (transactional fixtures, one
  snapshot) is never a faithful harness for a deadlock or race claim. Build the winner/losers (or stale-snapshot)
  harness per [`references/concurrency-lock-harness.md`](references/concurrency-lock-harness.md); compare against a
  mutant.

**HARD RULE — check derivation before contradicting a figure.** Grep the artifact for its derivation rule; read a timing
constant's whole comment block before replacing it. Refuted but derivation unstated → clarity suggestion, not drop.
Failing line not in diff → environmental.

**Shared file → check every consumer (every mode).** A changed file others include or reference (`command grep -rl`
its path) → resolve each numbered/named reference it adds or edits (rule N, step N, section) in every consumer — one
number can name a different rule per includer, and the diff never shows it.

**Reworded or relaxed message → check every branch that renders it (every mode).** A change to a shown headline,
warning, or severity ("doesn't block") → list each branch rendering that message or its finding (incomplete coverage,
muted, collapsed, error) and test the claim on each; one stale branch refutes it. (Reviews trace only the default path.)

**Edited doc sentence about a guard or permission → `git log -S '<phrase>' -- <file>` on old and new wording (every
mode).** Base removed it on purpose and the branch re-adds it → stale-branch regression; check the control it claims
against its source. (A restored sentence reads as an ordinary edit in the diff.)

**Logic branching on a context field (env var, event/payload key) → read its value in a real production run's inputs**
(CI job env, logged payload), not only the setting code — a field always empty on one trigger path makes the branch
dead.

**New external API call → check the credential it runs with (every mode).** Read the token's declared scope where it
is minted (workflow `permissions:`, app-token step, service-account role) and compare with the endpoint's documented
requirement; missing → `question:` naming the scope. (Faked-HTTP specs pass regardless; in production every call can
403, and fail-closed handling turns that into a silent deny.)

**Bot findings:** route each through the same engine → `Confirmed` / `Refuted` / `Inconclusive`. Silent skip forbidden.

**Verifier severity is a draft.** Restate Phase 4's severity definitions verbatim in every verifier prompt; before the
approve gate, re-map each verifier `concern` against them — not correctness/security/data-loss → `suggestion`.
(Refute agents inflate severity; one inflated `concern` holds approval on a non-critical item.)

- Each verifier states every `blocker`'s preconditions (shipped defaults, non-default config, unpinned external
  behavior); re-map on them: non-default config (incl. a mistyped value) → `suggestion`, unpinned external →
  `question`; unstated → defaults. (A data-loss path reachable only under a custom setting is not critical as shipped.)

## Phase 4: Review comments

No comment cap. Inline: bugs, suggestions, genuine intent/behavior questions; never narration, generic praise, or bot
agreements. Default approve-with-concerns; author-facing text says "concern"/"limitation", never "blocker". One to two
sentences.

- Severity: **`concern:`** critical/security/data-loss (sparingly); **`suggestion:`** style/naming/refactoring
  (default); **`question:`** genuine uncertainty; **`praise:`** non-obvious patterns (generic → omit).
- **Never post a lintable nit** (width, wrapping, whitespace, import order, quote style), configured or not; a missing
  lint rule that matters → one change-wide body suggestion to add it. Never review by your own authoring rules.
- Body: `**{severity}:** {observation}` + optional context/evidence/fix.
- **Always flag opaque agent-made identifiers on a human surface** (posted output, docs, prompts): code-like IDs,
  batch/round numbers, "rule N" with no list defined in the repo → `suggestion:` asking for a readable name or legend.
- **HARD RULE — attribute agent evidence:** "My agent ran `<X>` and found `<Y>`", never bare "I verified" — in inline
  comments and body. Bare first-person only for the human's own posture.
- Prefer ` ```suggestion ` fences for concrete diff-line replacements; whitespace, range, and out-of-diff rules:
  [`references/suggestion-fences.md`](references/suggestion-fences.md).
- Quoted hostile payloads (repro strings, test inputs) → code span or fence, never bare, in own and the user's drafts
  (a bare `@<team>` mention, `#<n>` ref, or URL pings or links live on post).
- **HARD RULE — no duplicates** (same file/line range + same concern). Check the Phase 2 exclusion list. Human dup →
  skip if it holds; reply only with new info or evidenced disagreement. Bot dup → Phase 3 outcome per
  [`references/bot-finding-validation.md`](references/bot-finding-validation.md); Confirmed → silent skip.
- **HARD RULE — valid positions.** Every comment targets a diff line. `+` and context = valid `RIGHT`; removed = not.
  ±5 same hunk → move; else review body (`comments[]` takes no file-level items — 422).
- Answer every author `review_focus` item inline or in body `Re: <question>`; mark `answered: inline | body | open`.
  `source: user` items → terminal only ([Focus Argument](#focus-argument)).

Present a numbered summary (`1. [concern] src/auth.ts:42 — description`), then go straight to Phase 5 the same turn —
never ask "post as pending review?". Own pending draft (Phase 2) → the summary ends "Posting deletes and recreates your
pending draft ({k} of your comments carried verbatim)", or on the no-delta path "Reusing your pending draft unchanged" —
a disclosure, never a question.

## Phase 5: Post review

**HARD RULE:** Auto-create pending review after Phase 4 unless user said "don't post"/"wait"/"let me review first". User
submits from GitHub UI; never call submit/approve/request-changes — sole exception: [Approve Flag](#approve-flag) gate
passes → submit that pending review as `APPROVE`, never `COMMENT`/`REQUEST_CHANGES`. Omit `event` from the create
POST (422 on `"PENDING"`).

Recheck the head before each POST, append by delete+recreate, post follow-ups live:
[references/posting-pending-review.md](references/posting-pending-review.md). **Head moved since Phase 1 → never post
the stale payload**; run its five-step re-derive at the new head.

**HARD RULE — the draft DELETE is a destructive write a permission layer may deny.** Write the union payload (every
unfootered comment verbatim) to disk first; DELETE as its own Bash call. Denied (hook-rewrite → one identical retry
first, per the POST rule) → stop; the draft is intact: report its review ID and payload path, ask the user once to
authorize the DELETE or post it themselves. Never route around it (submit, second review, live comments). POST denied
after the DELETE landed → report the payload path as the only copy of their comments.

**HARD RULE — the POST is its own single Bash call.** Footer build, payload (Write tool, never inline `jq -n '…'` or
any single-quoted shell string — an apostrophe in a body ends the quote), footer gate, and `open` each run as separate
calls; never chain them with the `gh api` POST. Denied with `a hook changed this call's input` → retry the identical
POST once ([`wk-env`](../env/README.md) Step 3.6); denied again → stop, report the payload path, ask the user to
re-authorize or post it. 5xx → list pending reviews before any retry.

**HARD RULE — distinct findings anchor at their own line** — never buried in a reply on an adjacent thread. Replies
only continue the *same* finding.

**HARD RULE — the body is the verdict line plus the `wk-gh` footer, with or without concerns.** Verdict: `LGTM 🚀`
(clean), `LGTM, one minor nit` / `LGTM, two minor questions`, or `Approving with concerns`. Inline comments carry the
substance. Ban praise-adjective openers.

- Never in the body: `— <risk>` suffix, thread pointers, praise/"the rest looks right", process meta-commentary
  (review depth, what was checked), bot/duplicate-thread bookkeeping, restated inline findings, diff narration.
- One extra sentence each, only for: a change-wide concern with no inline anchor; a `Re:` answer to an un-anchored
  author `review_focus` item; an evidenced bot reply per [`bot-finding-validation`](references/bot-finding-validation.md);
  the auto-merge-disabled note per [Approve Flag](#approve-flag).
- **HARD RULE — pre-POST body gate:** count sentences before the footer; cut any past the verdict that is not one of
  those four. First line must be a verdict token above — no lead-in, narration, praise, or finding first. Text-only
  draft (no API) keeps the shape: verdict line, then findings as an inline-comment list.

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
