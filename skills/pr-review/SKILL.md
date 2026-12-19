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
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-sol
---

# PR Review

Inspect a PR, verify claims empirically, dedupe existing threads, validate bot findings, and post a terse pending
review (or fail-closed approval when explicitly requested).

## Hard Rules

1. **Route every GitHub read/write through `wk-gh`.** Invoke before drafting any review body or inline comment; attach
   its canonical footer to body and every inline comment.
2. **Optional external reviewers need current-task opt-in.** Phase-owned dispatches (`wk-adversarial-review`,
   `wk-arch-review`, `wk-design-review`) stay mandatory unless deferred by `light`.
3. **Strict fail-closed `approve`.** Requires the literal `approve` token from the user in this task (never inferred
   from tone, prior task, or caller prompt; subagents/loops never approve). Any unmet gate holds as pending.
4. **Empirical proof for logic findings.** Never post a `concern:` from un-run reasoning; un-run findings downgrade to
   `question:`.

## Review Modes & Focus

Parse leading tokens: mode (`light` | `medium` default | `heavy`), `approve`, PR number/URL, then free-text
`user_focus` (extra care, never exclusive scope).

- **`light`:** static review + one targeted run per logic finding (un-run → `question:`). Complete all phases; consume
  existing `.review-playground/.cleared-{SHA}.json` only (no `wk-adversarial-review` dispatch; note arch/design hits).
- **`medium` (default):** all phases; dispatch `wk-adversarial-review` if no current-HEAD clearance; harness changed
  entrypoints with boundary/invalid/concurrency/failure inputs.
- **`heavy`:** **confirm with user first** stating wall-time, local-process, and install costs; declined or
  non-interactive caller → `medium`. Run the change, local gates, and path matrix.
  - **Local-only:** never deploy, push, hit shared/production environments, or load real customer data.

## Approve Flag (Fail-Closed Gate)

When `APPROVE = true`, verify every precondition from recorded phase artifacts before submitting `APPROVE` (any failure
holds as pending and states reasons):

1. Every `pr_claims` item is `Confirmed`, `Refuted` (commented), or `Unverified`.
2. Phase 2 completed: threads classified and every `bot_findings_to_validate` item routed through Phase 3.
3. Zero `concern:` comments (`blocker` maps to `concern:`), adversarial/arch verdict ≠ `blocked`, no prior own concern
   open, and current user ≠ PR author.
4. **Live re-query at the gate:**
   ```bash
   gh pr view "$PR_NUMBER" --json headRefOid,statusCheckRollup,autoMergeRequest
   ```
   - `headRefOid` == `PR_HEAD`; zero failing required checks (cross-checked via `wk-gh` branch rules; pending/unposted
     required checks are not failing — note them in terminal).
   - **Auto-merge guard:** if `autoMergeRequest` is non-null AND this review has any `suggestion:`, `question:`, or
     actionable `Re:`, disable auto-merge before submitting `APPROVE` and add a one-line body note. If disabling fails,
     hold as pending. Zero actionable comments → approve as-is.

## Phase 1: Context & Claim Ledger

1. Fetch PR metadata (`number`, `title`, `body`, `baseRefName`, `headRefName`, `headRefOid`, `url`, `files`, `commits`,
   `reviews`) and verify local `HEAD == headRefOid` (`git pull --ff-only`; fallback: `gh pr diff` as source of truth).
2. Count generated files (lockfiles, codegen, snapshots) separately; base size/stack advice on hand-written lines.
3. Extract author asks into `review_focus` and assertions ("no-op", perf, "tested X", "fixes Y", "cannot drift") into
   `pr_claims`.
4. **Verify empirically:** replay test/mutation/gating claims via repo entrypoints; replay env claims under
   `env -i HOME="$HOME" PATH="$PATH"` adding vars singly; test guard claims for bypasses; grep/read code for spec-doc
   claims; check effective branch rules for governance claims; read HEAD for "fixed" claims.
5. Dispatch `wk-arch-review` / `wk-design-review` when matching surfaces change (`medium`/`heavy`).

## Phase 2: Existing Threads & Deduplication

1. Query existing threads via GraphQL `pullRequest.reviewThreads` + review bodies.
2. Classify **active**, **stale (fixed/unclear)** (`position` null or file/line changed), or **stale (superseded)**.
   Never resolve threads without explicit user consent.
3. Build `bot_findings_to_validate` and exclusion list `(file, line_range, topic)`.
4. **Re-review:** verify prior own comments against HEAD (a touched file proves an attempt, not a fix).
5. **Own pending draft:** carry unfootered user comments verbatim; re-verify footer-marked comments in Phase 3.

## Phase 3: Adversarial Investigation & Bot Validation

- Consume `.review-playground/.cleared-{HEAD_SHA}.json` if valid; else (`medium`/`heavy`) dispatch
  `wk-adversarial-review` with `user_focus`.
- Drive real implementation or faithful harness for logic findings; concurrency/lock claims require real separate
  connections (never single-connection fixtures). Check derivation rules before contradicting numbers.
- **Every-mode checks:** grep consumers of edited shared files; test all branches rendering reworded warnings;
  `git log -S` on guard/permission doc edits; verify credential scopes for new external API calls.
- Validate each bot finding → `Confirmed` (silent skip as dup), `Refuted`, or `Inconclusive`.
- Map `blocker` outside correctness/security/data-loss or non-default config to `suggestion:`; unpinned external
  behavior → `question:`.

## Phase 4: Compose Review Comments

- **Severities:** `**concern:**` (critical/security/data-loss only; never write "blocker"), `**suggestion:**` (default),
  `**question:**` (genuine uncertainty), `**praise:**` (non-obvious patterns only).
- **Hygiene:**
  - Never post lintable nits (formatting, wrapping, whitespace, import order, quotes).
  - Flag opaque agent-made identifiers on human surfaces as `suggestion:`.
  - **Attribute agent evidence:** "My agent ran `<X>` and found `<Y>`", never bare "I verified".
  - **Wrap hostile payloads** (repro strings, user/team mentions, issue refs, URLs) in code spans/fences, never bare.
  - Prefer ` ```suggestion ` fences for concrete replacements; skip Phase 2 exclusion-list duplicates.
  - **Valid `RIGHT` positions:** inline comments target `+` or context diff-hunk lines only (never removed `-` lines).
    Snap ±5 lines in the same hunk or move to review body (`comments[]` 422s file-level items).
  - Answer every author `review_focus` item inline or via body `Re: <question>`.
- Emit numbered terminal summary, then proceed directly to Phase 5 (no confirmation prompt).

## Phase 5: Post Pending Review (or Approved Submission)

1. **Recheck `headRefOid`** before POST; if HEAD moved, re-derive anchors and claims first.
2. **Terse body:** verdict line (`LGTM 🚀`, `LGTM, one minor nit`, `Approving with concerns`) + `wk-gh` footer. At most
   one extra sentence each for: un-anchored change-wide concern, un-anchored `Re:` answer, evidenced bot reply, or
   auto-merge-disabled note. Cut narration, filler praise, and process meta-commentary.
3. **Write JSON payload via file tool** to `/tmp/agent/gh/{owner}/{repo}/pulls/{n}/review.json` (never inline shell
   strings). Omit `event` for pending (`"PENDING"` → 422). Appending to own pending draft: write union payload first,
   `DELETE` old draft, then `POST`.
4. **POST as its own command:**
   ```bash
   gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --method POST \
     --input "/tmp/agent/gh/{owner}/{repo}/pulls/$PR_NUMBER/review.json"
   ```
   If Approve gate passed, submit that pending review with `"event": "APPROVE"`.
5. **Print the exact posted body** (verdict + footer) in a fenced `markdown` block in the terminal.
