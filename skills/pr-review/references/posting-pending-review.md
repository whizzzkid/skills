# Posting the pending review

## Recheck reviewed head

Before each POST, fetch `headRefOid` vs Phase 1 `PR_HEAD`. Match → post with `commit_id` = `PR_HEAD`. Mismatch →
do not post the built payload; re-derive it at the new head (`NEW`):

1. Fetch `NEW`; `git diff <PR_HEAD> <NEW>`. `PR_HEAD` not an ancestor of `NEW` (force-push/rebase) → map it to its
   rebased equivalent first per `wk-adversarial-review`'s `references/clearance-lineage.md`; a raw two-dot diff
   across a rebase spans every base-branch change.
2. Each finding whose hunk the delta touches: fixed → drop; changed → re-run its probe (logic) or re-read (static),
   then revise or drop. Untouched findings survive as-is.
3. New code in the delta → review at the current mode's depth, or list it as unreviewed in the terminal.
4. Re-anchor **every** comment from `git show <NEW>:file` — a delta hunk shifts the lines of every untouched finding below it.
5. Set `PR_HEAD` = `NEW`, rebuild the full payload with `commit_id` = `NEW`, and recheck again before POST.

Never post the old payload at the old `commit_id`: it publishes findings the author already fixed, anchored to lines
the author no longer sees. Omitting `commit_id` instead attaches stale evidence to the newer head silently.

## Create pending review

Write payload with **Write tool** (never heredoc, per `wk-self-review` Step 0.5):

```json
{
  "commit_id": "<PR_HEAD>",
  "body": "<verdict ending with canonical footer>",
  "comments": [
    { "path": "src/file.ts", "line": 42, "side": "RIGHT",
      "body": "**suggestion:** Extract into a helper." }
  ]
}
```

```bash
gh api repos/{owner}/{repo}/pulls/{n}/reviews --method POST --input <file>
```

Omit `event` entirely (422 on `"PENDING"`).

Run that POST as its own Bash call — no chained footer gate, payload build, or `open`. A compound call that fails
classifier review takes every chained step down with it; an isolated POST is cheap to retry once and simple for the
user to re-authorize. Hook input-rewrite denial → [`wk-env`](../../env/README.md) Step 3.6 (one retry, then hand off).

**5xx, timeout, or unparseable response → the review may exist.** A create POST can return HTTP 502 and still create
the review. Before any retry, list the acting user's reviews (`GET /pulls/{n}/reviews`, `state == PENDING`); found →
verify its comments and continue from it (append path if anything is missing); absent → retry once. A blind retry
422s (`one pending review`) or doubles the review. Mechanics: `wk-gh` `references/pending-review-mechanics.md`.

## Submit as approval (`approve` flag only)

Only after the SKILL.md Approve gate passes and the pending review exists. Recheck `headRefOid` == `PR_HEAD` first;
moved → stay pending. Read `statusCheckRollup` in that same query and re-check it against the branch's required-status
list; a required check that turned red since the gate ran → stay pending. Read `autoMergeRequest` in that query too:
non-null with any actionable comment in the review → `gh pr merge <n> --disable-auto` as its own Bash call, re-query
once to confirm `autoMergeRequest` is null, and include the auto-merge-disabled sentence in the body below; disable denied or
still non-null → stay pending. Write
`{"event": "APPROVE", "body": "<same verdict + footer>"}` with the Write tool, then, as its own Bash call:

```bash
gh api repos/{owner}/{repo}/pulls/{n}/reviews/{review_id}/events --method POST --input <file>
```

Response `state` must be `APPROVED`; anything else → report the pending review as-is. 422 or any other error → first
list `/pulls/{n}/reviews`: this review `APPROVED` → report approved (the endpoint can 422 after recording it); else
stay pending. Never retry as `COMMENT`. Submitting is irreversible — inline comments publish with it.

Permission-layer denial of the `events` POST (not a hook rewrite) → no retry; leave the pending review in place and
hand the user its `html_url`, the payload path, and the one-line `gh api … --input <file>`. Preflight in auto mode:
check `$HOME/.claude/settings.json` and existing project settings files (list direct entries in `.claude` matching
`settings*.json`; never expand a shell glob). Skip absent files. Run
`command grep -E 'gh api repos/.*/pulls/.*/reviews' "$file"` per file. Exit 0 → verify an allow entry; 1 → no match;
`>1` or failed listing → report an incomplete check. No confirmed allow → warn in Phase 4 that approval may be refused.

## Append to existing pending review

GitHub allows no append — delete review, recreate with full comment set. Pending comments return `line: null`; rebuild
from scratch.
A draft found in Phase 2 recreates the same way: re-verified candidates plus the user's unfootered comments verbatim.
Re-anchor each footer-marked candidate from the current-head blob (its `line` is null); a second create POST 422s, so
the union always goes through this delete+recreate path or the no-delta shortcut below.

**Phase 4 summary disclosure** (relocated from `SKILL.md` Phase 4; the "a disclosure, never a question" rule stays
inline): the summary ends "Posting deletes and recreates your pending draft ({k} of your comments carried verbatim)",
or on the no-delta path "Reusing your pending draft unchanged".

**No-delta shortcut:** draft `commit_id` == `PR_HEAD` and the re-verified comment set (path + body, no adds, drops, or
edits) equals the intended payload → skip the DELETE and recreate. Approve gate passes → submit the existing draft
via the `events` endpoint in "Submit as approval" (body replaced there); else leave it pending, updating only a drifted body with
`PUT /pulls/{n}/reviews/{id}`. Any delta → the full order below. (A no-op delete+recreate only adds a deniable
destructive write.)

Order is load-bearing — the DELETE is the only destructive step, and permission layers may classify it as an
external destructive write and deny it:

1. Write the full union payload with the Write tool; confirm every unfootered comment from the draft is in it.
2. `DELETE /pulls/{n}/reviews/{id}` as its own Bash call.
3. Denied → stop. The draft still exists, so nothing is lost: report the review ID and payload path, ask the user
   once to authorize the DELETE or to delete/post it themselves. Hook-rewrite denial gets one identical retry first
   ([`wk-env`](../../env/README.md) Step 3.6). Never route around the denial by submitting the draft, opening a
   second review, or posting the findings as live comments.
4. DELETE landed → POST the recreate as its own call. POST denied → the payload file is now the only copy of the
   user's comments; say so explicitly when handing off the path.

## Follow-up after posted review

Live inline comment (`POST /pulls/{n}/comments`) or thread reply (`/comments/{id}/replies`). Never a second pending
review for one finding.
