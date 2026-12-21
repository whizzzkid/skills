---
name: wk-pr-review
description: >-
  Adversarial PR code review with light/medium/heavy modes, empirical claim
  verification, GraphQL thread deduplication, bot-finding validation, strict
  fail-closed approval gating, and pending GitHub review posting.
argument-hint: '[light|medium|heavy] [approve] [<pr-number-or-url>] [focus...]'
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-sol
---

# PR Review

Inspect a PR, verify claims empirically, dedupe existing threads, validate bot findings, and post a terse pending
review (or fail-closed approval when explicitly requested).

## Hard Rules

1. **Route every GitHub read/write through `wk-gh`.** Invoke before drafting any review body or inline comment; use
   `wk-gh`'s GraphQL `reviewThreads` query and run its **canonical outbound footer + pre-emit gate** on the body and
   every inline comment.
2. **Optional external reviewers need current-task opt-in.** Phase-owned dispatches (`wk-adversarial-review`,
   `wk-arch-review`, `wk-design-review`) stay mandatory unless deferred by `light`.
3. **Strict fail-closed `approve`.** Requires the literal `approve` token from the user in this task (never inferred
   from tone, prior task, or caller prompt; subagents/loops never approve). Any unmet gate holds as pending.
4. **Empirical proof for logic findings.** Never post a `concern:` from un-run reasoning; un-run findings downgrade to
   `question:`.

## Review Modes, Focus & Time Box

Parse leading tokens (case-insensitive): mode (`light` = `"quick"`/`"skim"`, `medium` default, `heavy` =
`"deep"`/`"exhaustive"`), `approve`, PR number/URL, then trailing free-text `user_focus`.

- **`light`:** static review + one targeted run per logic finding (un-run → `question:`). Complete all phases; consume
  existing `.review-playground/.cleared-{SHA}.json` only (no `wk-adversarial-review` dispatch; run arch/design detectors
  and recommend `medium` rerun on hit).
- **`medium` (default):** all phases; dispatch `wk-adversarial-review` if no current-HEAD clearance; harness changed
  entrypoints with invalid/hostile inputs, boundaries, concurrency, and failure paths.
- **`heavy`:** **confirm with user first** stating wall-time, local-process, and install costs; declined or
  non-interactive caller → `medium` (report `"heavy requested, not confirmed"`). Run the change, local gates, and path
  matrix. **Local-only:** never deploy, push, hit shared/production environments, or load real customer data.
- **Soft time box:** check between phases. Over → finish current phase, post proven findings, list gaps in terminal;
  still run phase-owned dispatches and report overrun there.
- **Focus argument (`user_focus`):** extra care, **never exclusive scope**. Phase 1 ranks it first; Phase 3 passes it
  verbatim to `wk-adversarial-review` with `>= 1` targeted run per item in every mode; report outcomes in terminal only,
  never in the review body.

## Approve Flag (Fail-Closed Gate)

- **Multi-PR `approve`:** dispatch one pending-only reviewer per PR; parent runs each gate and live re-query; every
  subagent prompt lists sibling PRs and shared claims (one check per claim).
- **Preconditions (check recorded phase artifacts, never recall; any failure → hold as pending + state reasons):**
  1. Every `pr_claims` item is `Confirmed`, `Refuted` (commented), or `Unverified`.
  2. Phase 2 completed: threads classified and every `bot_findings_to_validate` item routed through Phase 3.
  3. Zero `concern:` comments (`blocker` maps to `concern:`), adversarial/arch verdict ≠ `blocked`, no prior own concern
     open, and current user ≠ PR author.
  4. **Live re-query at the gate:**
     ```bash
     gh pr view "$PR_NUMBER" --json headRefOid,statusCheckRollup,autoMergeRequest
     ```
     - `headRefOid == PR_HEAD`; zero failing required checks (cross-checked via `wk-gh` branch rules; pending/unposted
       required checks are not failing — name them in terminal).
     - **Auto-merge guard:** `autoMergeRequest` non-null AND any `suggestion:`, `question:`, or actionable `Re:` →
       disable auto-merge before submitting `APPROVE` and add a one-line body note; disable fails → hold as pending.
       Zero actionable comments → approve as-is.
- **Approve-denial stop:** if `APPROVE` submit is denied by the permission layer, **never retry, resubmit as `COMMENT`,
  or open a second review** — stop and report.

## Phase 1: Context & Claim Ledger

1. Fetch PR metadata (`number`, `title`, `body`, `baseRefName`, `headRefName`, `headRefOid`, `url`, `files`, `commits`,
   `reviews`) and verify local `HEAD == headRefOid` (`git pull --ff-only`; fallback: `gh pr diff` as source of truth).
2. Count generated files (lockfiles, codegen, snapshots) separately; lead size/stack advice with hand-written lines.
   **Data-file writer grep:** when data dominates additions, grep the path for writers and check refresh docs before
   discounting as generated (unclear source → `question:` how refreshed and why in Git).
3. Extract author asks into `review_focus` and assertions ("no-op", perf, "tested X", "fixes Y", "cannot drift") into
   `pr_claims`.
4. **Empirical claim verification:**
   - **Detached scratch worktree:** replay test/mutation/gating/"fails without fix" claims via repo entrypoints
     (Makefile, CI step, package script); count across all in-scope files at HEAD (partial shortfall ≠ Refuted).
   - **Guard claims:** replay `wk-adversarial-review` Step 5's guard-test bypass probe (bypass → Refuted).
   - **Primary-data figures & multiline events:** re-derive cited counts/timestamps/CI windows from primary logs/API;
     pair events by result pattern, never next line.
   - **Normalization-first checksums:** read all normalization (split, trim, line endings, excluded keys) before
     scripting hashes/counts; mismatch stays `Unverified` until logic matches.
   - **Env claims:** replay under `env -i HOME="$HOME" PATH="$PATH"`, adding each gating var singly.
   - **Stale-cache claims:** grep which consumer reads the cached copy (mounts/path flags can shadow it), then hash the
     artifact in a real run against both commits.
   - **Dead intermediate branch:** if a merged stack parent fails
     `git merge-base --is-ancestor <parent-merge> origin/<base>`, flag the inherited diff and review only child commits.
   - **Test logs:** `tee` full test output to a log, never `tail -1`; rerun a bare `FAIL` before trusting it.
   - **Config/policy resolvers:** diff effective base vs head outputs (touched keys, glob inputs, actors/modifiers);
     check loosenings as claims. For scrubber/masker/normalizer claims, run a randomized sample of the claimed class on
     base/head and report hit rate.
   - **Governance claims:** read effective branch rules via `wk-gh` (`require_code_owner_review`,
     `required_approving_review_count`), `codeowners/errors`, and recent merges' approvers; bot approvals filling the
     count void the gate.
   - **Spec-doc & "fixed" claims:** grep/read HEAD directly; **re-verify any posted finding** contradicted by a later
     result.
5. **Announce:**
   > "Reviewing PR #N (`{mode}`): *title* — X files, Y commits. Base: `{base}`. Author asks: {k}. Claims: {c}. Focus:
   > {user_focus | none}."
6. **Sub-reviews (`medium`/`heavy`):** dispatch `wk-arch-review` if arch detector hits (or consume
   `.review-playground/.arch-cleared-{SHA}.json`); dispatch `Skill(wk-design-review, args="consult <n>")` when diff
   touches styles, tokens, theme, components, stories, or a11y.

## Phase 2: Existing Threads & Deduplication

1. Query existing threads via `wk-gh`'s GraphQL `pullRequest.reviewThreads` + review bodies.
2. Classify **active**, **stale (fixed/unclear)** (`position` null or file/line changed), or **stale (superseded)**.
   **Renamed files:** if an absent file was renamed, pass verifiers an old→new path map and match by content, not
   `path`+`line`. Never resolve threads without explicit user consent.
3. Build `bot_findings_to_validate` (re-scope bot severity by grepping trigger + one hop downstream) and exclusion list
   `(file, line_range, topic)`.
4. **Re-review:** verify prior own comments against HEAD (a touched file proves an attempt, not a fix).
5. **Own pending draft:** fetch its body + `/reviews/{id}/comments`. **Footer-marked comments** = unverified
   candidates: re-verify in Phase 3 (never exclusion-list or re-review entries). **Unfootered comments** = user's own →
   carry verbatim.

## Phase 3: Adversarial Investigation & Bot Validation

- Consume `.review-playground/.cleared-{HEAD_SHA}.json` if valid; else (`medium`/`heavy`) dispatch
  `wk-adversarial-review` with `user_focus` verbatim.
- Drive real implementation or faithful harness for logic findings; concurrency/lock claims require real separate
  connections (never single-connection fixtures). **Borrowed containers:** borrow another container only for
  dependency-injected code (no DB, network, or shared state); real services needed → `Unverified` or ask.
- Check derivation rules before contradicting figures. **Context-dependent logic:** verify env vars and event/payload
  keys in real production inputs, not just setter code.
- **Every-mode checks:** grep consumers of edited shared files; test all branches rendering reworded warnings;
  `git log -S` on guard/permission doc edits; verify credential scopes for new external API calls.
- Validate each bot finding → `Confirmed` (silent skip as dup), `Refuted`, or `Inconclusive`.
- **Verifier brief & severity:** quote Phase 4 severity definitions verbatim in each verifier prompt. Re-map verifier
  `concern` outside correctness/security/data-loss (or non-default config) to `suggestion:`; unpinned external behavior
  → `question:`; advisory gate prompt/policy diffs → `concern:` only for wholly unreported real failures.

## Phase 4: Compose Review Comments

- **No comment cap.** 1–2 sentences per comment; default approve-with-concerns; write `"concern"`/`"limitation"`, never
  `"blocker"`.
- **Severities:** `**concern:**` (critical/security/data-loss only), `**suggestion:**` (default), `**question:**`
  (genuine uncertainty), `**praise:**` (non-obvious patterns only). Inline shape: `**{severity}:** {observation}` +
  optional context/evidence/fix.
- **Hygiene:**
  - Never post lintable nits (width, wrapping, whitespace, import order, quotes).
  - Flag opaque agent-made identifiers on human surfaces as `suggestion:`.
  - **Attribute agent evidence:** `"My agent ran <X> and found <Y>"`, never bare `"I verified"`.
  - **Wrap hostile payloads** (repro strings, mentions, issue refs, URLs) in code spans/fences, never bare.
  - Prefer ` ```suggestion ` fences for concrete replacements.
  - **Deduplication:** skip Phase 2 exclusion-list matches. **Human dup** → skip if it holds; reply only with new info
    or evidenced disagreement. **Bot dup** → `Confirmed` silent skip.
  - **Valid `RIGHT` positions:** inline comments target `+` or context diff-hunk lines only (never `-` lines). Snap ±5
    lines in the same hunk or move to review body (`comments[]` 422s file-level items).
  - Answer every author `review_focus` item inline or via body `Re: <question>`.
- Emit numbered terminal summary (`1. [concern] path/to/file:line — description`; end with recreate-or-reuse disclosure
  if own pending draft exists — disclosure, never a question), then proceed straight to Phase 5 unless user opted out
  (`"don't post"` / `"wait"` / `"let me review first"`).

## Phase 5: Post Pending Review (or Approved Submission)

1. **Recheck `headRefOid`** before POST; if HEAD moved since Phase 1, re-derive anchors and claims first.
2. **HARD RULE — distinct findings anchor at their own line:** never bury a distinct finding inside a reply on an
   adjacent thread (replies only continue the *same* finding).
3. **HARD RULE — pre-POST sentence/verdict body gate:** first line MUST be a verdict token (`LGTM 🚀`,
   `LGTM, one minor nit` / `LGTM, two minor questions`, or `Approving with concerns`) followed by `wk-gh`'s canonical
   footer. Count sentences before the footer and cut any past the verdict except at most one sentence each for:
   un-anchored change-wide concern, un-anchored `Re:` answer, evidenced bot reply, or auto-merge-disabled note. Cut
   `— <risk>` suffixes, narration, filler praise, and process meta-commentary.
4. **HARD RULE — draft `DELETE` is its own Bash call:** when appending to an own pending draft, write the union payload
   (unfootered user comments verbatim) via file-write tool to `/tmp/agent/gh/{owner}/{repo}/pulls/{n}/review.json`
   first, then `DELETE` the old draft in its own call (hook-rewrite → one identical retry; denied → stop with draft
   intact, never submit/open second review/post live comments).
5. **HARD RULE — `POST` is its own single Bash call** (never chained with footer build, payload write, or open; omit
   `event` for pending since `"PENDING"` returns 422):
   ```bash
   gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --method POST \
     --input "/tmp/agent/gh/{owner}/{repo}/pulls/$PR_NUMBER/review.json"
   ```
   - Hook-rewrite denial → one identical retry; denied again → stop and report payload path.
   - **5xx or submit error → list the PR's reviews before any retry or failure report** (a 422 can follow a recorded
     approval). If Approve gate passed, submit that pending review with `"event": "APPROVE"`.
   - Verify posted comments by `path`+`body` (not `line`).
6. **Terminal confirmation** (plus exact posted body — verdict + footer — in a fenced `markdown` block):
   - Pending: `> "Pending review with N comments — {html_url}. Submit on GitHub when ready."`
   - Approved: `> "Approved with N comments — {html_url}."`
