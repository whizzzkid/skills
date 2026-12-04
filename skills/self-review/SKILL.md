---
name: wk-self-review
description: >-
  Post inline self-review comments on your own PR to document design decisions,
  non-obvious choices, and critical context for human reviewers. Use when a PR
  is ready for self-review or when wk-pr invokes this skill before its CI poll.
allowed-tools:
  - "Bash(gh pr view:*)"
  - "Bash(gh pr diff:*)"
  - "Bash(gh api repos:*)"
  - Read
  - Grep
  - Glob
  - AskUserQuestion
  - Write
  - Skill
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
metadata:
  author: whizzzkid
  version: "2026.12.04-224623"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-pro
    meta: llama-4-maverick
    kimi: k2
    qwen: qwen3-235b
    cursor: composer-2
---

# Self-Review

Post inline review comments on your own PR — document design decisions,
non-obvious logic, critical context for human reviewers. Not a bug hunt.

## HARD RULES

- **HARD RULE:** All GitHub reads/writes follow [`wk-gh`](../gh/README.md).
- **HARD RULE: self-review posts as one submitted `COMMENT` review — never left pending.** Create via
  `/pulls/{n}/reviews` with `"event": "COMMENT"`. Never use `gh api .../pulls/{n}/comments` (scatters notes as
  separate comments, no single review). Holds for single notes too. (A pending draft is invisible to reviewers and
  leaves the user a submit chore.)
- **HARD RULE — never fabricate a quantitative claim** — cite a verifiable source or state
  "conservative"; drop unsourced numbers.

## Step 0: Route through `wk-gh`

`Skill(wk-gh)` before any `gh` command. Precondition for Step 1 — skipping violates
the GitHub-routing HARD RULE (no org scoping, no footer).

## Step 0.5: Pre-flight POST permission

**Important:** run before Step 1 in every mode — auto mode included, never optional (the classifier denies at
Step 4, after the payload is built). Check `gh api repos/.*/pulls/.*/reviews` in settings; no match → warn early.
**HARD RULE: author the payload with the Write tool** to `/tmp/agent/gh/{owner}/{repo}/pulls/{n}/self-review.json` — never inline
prose in bash. Blocked → hand user the one-liner. See
[permission-preflight](references/permission-preflight.md).

## Step 1: Gather Context

```bash
gh pr view --json number,title,url,baseRefName,headRefName
gh pr diff
```

Read every changed file in full.

## Step 2: Identify Comment-Worthy Changes

- **Comment on:** non-obvious decisions, security paths, behavioral changes,
  rejected alternatives, performance implications, tradeoffs.
- **Skip:** formatting, renames, boilerplate, anything obvious at a glance.
- **Markdown preview:** `.md` file + >50 added lines → inline comment with rendered
  preview link. Reject backtick-wrapped URLs before POST.
- **Arch-level change:** read `wk-arch-review` recorded verdict
  (`.review-playground/.arch-cleared-{SHA}.json`); fold findings into self-review
  notes. No record → note for the gate; skip silently when no trigger.

## Steps 2.5–2.7: Pre-post audits

See [pre-post-audit](references/pre-post-audit.md):
- **2.5** Dedupe against existing self-review threads.
- **2.6** Scan sibling code paths for same flaw class.
- **2.7** Verify code-comment claims against implementation; fix stale ones.

## Step 3: Present Comments

Numbered summary: `1. path:line — rationale`. **HARD RULE — never ask "want me to
post this?".** Opt-out only before the summary ("don't post"/"wait"); then proceed directly to Step 4. The POST publishes at once,
so the opt-out is the only checkpoint — finish Steps 2.5–3.5 first.

## Step 3.5: Validate hunk positions

**HARD RULE:** Before POSTing, verify each comment's `line` falls inside a `@@` hunk
range (else `422 "Line could not be resolved"`). Out-of-hunk → snap to nearest or
move it to the review body — `comments[]` rejects file-level / anchorless items (422; see `wk-gh`
Step 3). `Read` line numbers ≠ hunk lines.

```bash
BASE=$(gh pr view --json baseRefName --jq .baseRefName)
git diff "origin/$BASE...HEAD" -- "$FILE" | grep -E '^@@' | sed -E 's/.*\+([0-9]+),?([0-9]*).*/\1 \2/'
```

## Step 4: Post Comments

Post immediately after Step 3 — no approval prompt.

- Finish all commit-producing actions before posting; re-fetch `headRefOid` before
  writing the payload.
- **Existing pending review blocks the POST** (GitHub allows one per user per PR) → clear it per *Updating* step 0
  first. Treat 422 `one pending review` as that recovery trigger, not a retry.
- Verify `position` == `original_position` after posting; mismatch → preserve the body,
  `DELETE /pulls/comments/{id}`, re-post that note.

```bash
gh api repos/{owner}/{repo}/pulls/{number}/reviews \
  --method POST \
  --input /tmp/agent/gh/{owner}/{repo}/pulls/{number}/self-review.json
```

Payload via Write tool only (Step 0.5 HARD RULE — never a heredoc). **Payload edits and the POST are sequential:**
make the last Edit/Write in one turn, POST in the next — never in one parallel batch (the POST may read the unedited
file).

Payload carries `"event": "COMMENT"`. Omitting `event` leaves a pending draft (forbidden by the HARD RULE);
`"event": "PENDING"` is invalid (422). `commit_id` = HEAD SHA.

## Updating an Existing Self-Review

New commits on a PR with existing self-review:

0. **List your reviews first** (`GET /pulls/{n}/reviews`, filter to your login) and branch on `state`:
   - `PENDING` self-review (left by an earlier run) → preserve bodies (Write tool), DELETE it, fold still-valid
     notes into the new `COMMENT` payload. Pending draft holding the user's own non-self-review notes → stop and ask
     (submitting it publishes their draft).
   - Submitted (`COMMENTED` etc.) → its comments are already public; never re-post them. Post a new `COMMENT` review
     with only new or changed notes; reply on stale threads instead of duplicating them.
1. Resolve stale comments via `gh api`.
2. HEAD rewritten → compare each posted comment's `position` vs `original_position` (never `line` — null on
   outdated or pending comments); drift → preserve the body (Write tool), `DELETE /pulls/comments/{id}`, re-post it
   in the new review against new HEAD.
3. Add new comments for critical changes in the new commits.

---

## Post-Completion

Invoke `wk-learn self-review`.
