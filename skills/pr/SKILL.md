---
name: wk-pr
description: >-
  Full GitHub PR authoring lifecycle: draft creation, dynamic base detection,
  fork CI gate, submitted self-review, CI polling, marking ready, stacking and
  splitting, and PR takeover. Use when opening, stacking, splitting, or taking
  over a PR.
argument-hint: '[base-branch | split <pr> | takeover <pr> [--stack]]'
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
env-vars:
  - WK_SKILLS_EMPLOYEE_EMAIL
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# PR

Full GitHub PR lifecycle: dynamic base detection, draft creation, fork CI gate, submitted self-review, CI polling,
marking ready, stacking/splitting, and PR takeover.

## Hard Rules

0. **Route every GitHub read/write through `wk-gh`.** Unconditional — a review waiver skips Rule 2 only. Run `wk-gh`'s
   **canonical outbound footer + pre-emit gate** on every PR body and self-review comment. Pass bodies with `<<'EOF'`
   heredocs; reject empty, truncated, or shorter-than-submitted bodies.
1. **Verify every claim and identifier from source this turn.** Re-read source files before writing behavioral claims;
   quote severity ladders directly; cite upstream sources for external capabilities. Capture `$PR_NUMBER`, SHAs, run
   IDs, and URLs from commands run this turn (`gh pr create` stdout) — never extrapolate numbers or send dependent writes
   in parallel.
2. **Preserve protected PR metadata across every rewrite:** `Closes/Fixes/Resolves/Refs #N`, `Co-authored-by:`,
   `**Build:**`, `<details>` blocks, canonical `wk-gh` footer, and human-ticked test-plan checkboxes.
3. **Adversarial review gates merge, not publish — once per change.** `gh pr create`, pushes, and `gh pr ready` are
   ungated; dispatch `wk-adversarial-review` once after Step 5 marks ready.
   - Finding-response commits and tree-identical rewrites preserve clearance; unmatched scope gets one delta review.
   - Incorporate findings via `wk-commit` without asking; pause only for ambiguous design choices.
   - **Report gates by source:** list repo-enforced blockers (required checks, branch protection, CODEOWNERS — read
     live, never assumed) apart from skill conventions; label the latter "skill convention", never a merge blocker.
4. **Resolve `$BEST_BASE` dynamically before `gh pr create`.** Pass `--base "$BEST_BASE"` always; never hand-type it.
5. **Re-poll GraphQL `reviewThreads` (via `wk-gh`) before every post-push status report.** Green CI + `reviewDecision`
   never prove "only approval left" — bots post inline findings under empty bodies. Wait for each bot's review on
   `headRefOid`; open threads route to `wk-pr-resolve`.
6. **No early return after `gh pr create`.** Run sync → self-review → CI poll → bot feedback → test-plan ticks →
   `gh pr ready`. Valid stops: CI red after 3 fix loops, `blocked` review needing input, or explicit user hold. Side
   actions (chat/docs/tracker) are continue signals, never completion.

## Step 1: Scope & Dynamic Merge-Base

1. Candidates = default branch (`origin/HEAD`) + open PR heads (`gh pr list --state open --json headRefName
   --jq '.[].headRefName'`).
2. Loop with `while IFS= read -r CAND` (never unquoted `for`), fetch each, compute
   `git rev-list --count "origin/$CAND..HEAD"`; closest non-self ancestor → `$BEST_BASE`.
3. `$BEST_BASE != $DEFAULT_BRANCH` → confirm: (A) stack on `$BEST_BASE`, (B) retarget to `$DEFAULT_BRANCH`, (C) cancel.
4. Fetch `origin/$BEST_BASE` and run `git diff "origin/$BEST_BASE...HEAD" --shortstat`. **`>30` lines** → ask about
   splitting (see Stacking & Splitting). Pass `$BEST_BASE` to Step 2 — never re-detect.

## Step 2: Create Draft PR

- **Always `--draft`** unless user explicitly requests ready or a repo bot requires non-draft (`gh pr ready` right after
  create).
- **Fork CI gate:** if `gh repo view "$(git remote get-url --push origin)" --json isFork,parent` shows `isFork: true`
  and `parent` is the target:
  1. Enable fork Actions (`gh api -X PUT repos/<fork>/actions/permissions -F enabled=true`) and sync base
     (`gh repo sync <fork> --branch "$BEST_BASE"`).
  2. Open a CI-only PR in the fork: `gh pr create --repo <fork> --base "$BEST_BASE"` (skip Steps 3–5 on it).
  3. Wait for green on its HEAD, fix red first, then open the upstream PR and close the fork PR. All jobs skipped or
     none ran → state "no fork CI signal" in the upstream body; never claim CI passed.
- **Template search order (first match wins):**
  1. `.github/pull_request_template.md` → `.github/PULL_REQUEST_TEMPLATE.md` → `pull_request_template.md` →
     `PULL_REQUEST_TEMPLATE.md`.
  2. If none, check multi-template dirs `.github/PULL_REQUEST_TEMPLATE` / `.github/pull_request_template`; list `.md`
     files and ask user which to use.
  3. Populate every section (no placeholders; use "N/A" if irrelevant). Stacked PR → insert `## Stack` after summary/first
     heading if template lacks one.
  4. **Verification guarantee:** ensure a Testing / Test plan / verification section exists; if absent, append
     `## Testing` with concrete commands run + outcomes (missing section = drift to fix before `gh pr create`).
- **Plan/spec discovery:** `grep -rliE '<branch-phase-or-feature-keyword>' docs/plans docs/specs 2>/dev/null` → link
  matching plan (anchored to phase section) and spec as URLs under `## Meta` (never copy files).
- **Screenshots:** `gh` cannot attach images. Ask user up front for a sanctioned route (drag-drop, committed docs asset,
  approved host) — never improvise an upload; no answer → list local paths in body for user attachment.
- **Sibling PRs in one session:** intersect `git diff --name-only "origin/<base>...<head>"`. Overlap → state merge order
  and conflict files in both bodies; same insertion anchor → offer stacking.
- Titles use conventional commit + emoji per `wk-commit`. Fallback body when no repo template exists:

```bash
PR_URL=$(gh pr create --draft --base "$BEST_BASE" \
  --title "feat(scope): ✨ concise summary" --body "$(cat <<'EOF'
## Summary
- What changed and why

## Test plan
- [ ] Verification step
EOF
)") && PR_NUMBER="${PR_URL##*/}"
```

## Step 3: Post-Creation Lifecycle & Self-Review

1. **Sync description** on drift without asking (preserve Rule 2 metadata; ask only when content is ambiguous).
2. **Submitted `COMMENT` self-review before CI poll** (mandatory for every diff size, one-line included; single review
   via `/pulls/{n}/reviews` with `"event": "COMMENT"` — never left pending, never scattered via `/pulls/{n}/comments`):
   - **Scope:** explain non-obvious decisions, security paths, behavioral changes, tradeoffs, and rejected alternatives.
     Skip formatting, renames, and boilerplate.
   - **Quantitative claims:** cite a verifiable source or state `"conservative"`; drop unsourced numbers.
   - **Markdown preview:** `.md` file with `>50` added lines → inline comment with rendered preview link (reject
     backtick-wrapped URLs before POST).
   - **Arch verdict:** read `.review-playground/.arch-cleared-{SHA}.json` and fold findings into notes (no record → note
     for gate; skip silently if no arch trigger).
   - **Pre-post audits:** dedupe against existing self-review threads, scan sibling paths for the same flaw class, and
     fix stale code comments.
   - **Present summary:** emit numbered summary (`1. path:line — rationale`). **HARD RULE — never ask "want me to post
     this?"** Opt-out applies only if user said "don't post"/"wait" before the summary; otherwise proceed straight to
     POST.
   - **Validate diff-hunk lines before POST** (`Read` lines ≠ hunk lines; out-of-hunk → snap to nearest commentable line
     or move to review body; anchorless `comments[]` returns 422):
     ```bash
     BASE=$(gh pr view --json baseRefName --jq .baseRefName)
     git diff "origin/$BASE...HEAD" -- "$FILE" | grep -E '^@@' | sed -E 's/.*\+([0-9]+),?([0-9]*).*/\1 \2/'
     ```
   - **Finish all commit-producing actions and re-fetch `headRefOid`** before writing the payload. Run `wk-gh`'s
     canonical footer + pre-emit gate on body and every comment.
   - **Sequential write-then-POST (never parallel batch):** write JSON payload via file-write tool to
     `/tmp/agent/gh/{owner}/{repo}/pulls/{n}/self-review.json` (`commit_id` = live `headRefOid`, `"event": "COMMENT"`,
     `body`, `comments[]`) in one turn, then POST in the next turn:
     ```bash
     gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --method POST \
       --input "/tmp/agent/gh/{owner}/{repo}/pulls/$PR_NUMBER/self-review.json"
     ```
   - **422 `one pending review`:** treat as recovery trigger (clear per Updating step 0), never a blind retry.
   - **Verify `position == original_position`** after POST (never check `line`, which is null on outdated/pending
     comments); mismatch → preserve body via Write tool, `DELETE /pulls/comments/{id}`, re-post against HEAD.
   - **Updating existing self-review:**
     0. List own reviews (`GET /pulls/{n}/reviews`). `PENDING` self-review → preserve bodies via Write tool, `DELETE`
        it, fold still-valid notes into new `COMMENT` payload (if pending draft holds user's own notes, stop and ask).
        Submitted (`COMMENTED`) → never re-post; reply on stale threads and post a new `COMMENT` review only for new
        commits.
     1. Resolve stale threads; re-check `position == original_position` if HEAD was rewritten.
3. **Poll CI** in background; fix red CI before marking ready.

## Step 4: Green CI & Automated Feedback

1. Run `wk-pr-resolve` drift check across description, self-review threads, and reviewer/bot comments.
2. Fetch unresolved GraphQL `reviewThreads` (per `wk-gh`) + review bodies; fix small correct bot findings in-round,
   defer only large, contested, or out-of-scope items.
3. Re-sync description, tick verified CI items, and confirm self-review ran this session (if skipped, run now).

## Step 5: Mark Ready & Pre-Merge Gate

- **HARD RULE — never end a turn with ANY finished draft PR.** Every push carries an implicit `gh pr ready` commitment
  covering every draft opened this session (iteration rounds don't reset it); valid exits: user hold-as-draft or
  genuinely unfinished work.
- **Tick verified test-plan boxes before `gh pr ready`** (cite only current-turn SHAs/runs); run Step 3 self-review
  first if not yet run this session.
- Run `gh pr ready "$PR_NUMBER"` → report `PR #{number} is marked ready for review: {url}`.
- Dispatch `wk-adversarial-review` once after ready (unless waived this session).
- **Pre-merge CI check:** verify non-empty terminal green `statusCheckRollup` for *current* `headRefOid`:
  ```bash
  gh pr view "$PR_NUMBER" --json statusCheckRollup,headRefOid \
    --jq '{head: .headRefOid, checks: [.statusCheckRollup[] | (.status // .state)] | unique}'
  ```
- **Trivial-PR fast path:** `<25` hand-written lines + `clear` with zero findings → offer `gh pr merge --auto --squash`,
  quoting the verdict and exact line count.

## Stacking & Splitting

- **Five split invariants (any violation → rework plan, never ship):**
  1. *Functional equivalence:* merged children reproduce parent diff exactly.
  2. *Isolation:* each child builds, lints, and passes its own tests on its own branch.
  3. *Stack-order coherence:* each child reads self-contained with no forward refs.
  4. *Description completeness:* names blocker, what it blocks, and deferred work.
  5. *Reviewer digestibility:* cut by coherent review units, not raw LOC.
- **Stage 0 (before splitting):** require clean tree; draft original (`gh pr ready --undo "$PR_NUMBER"`; abort if
  auto-merge refuses); append split notice:
  ```markdown
  > ⚠️ Returned to draft for split. A stack of ~{N} child PRs will replace this one.
  > Original diff preserved here as source of truth until the stack lands.
  ```
  **Never re-promote the original PR to ready** until all children land.
- **Stage 1 (3-surface scope signals):** fetch inline comments, review bodies, and issue comments. Quote "Can this be
  split?" / "Too large" asks; route "Out of scope" / "Should be a follow-up" to the last child or deferred work; turn
  "Blocking concern" / "Don't merge until" into child exit conditions.
- **Seams & ordering:** cap at **≤5 children** ordered by data-dependency (data providers before enforcement gates).
  Temporary scaffold needed for isolation → document it in the child's description and tag the future child that removes
  it.
- **HARD RULE — ordinals track the base graph:** derive merge order strictly from `baseRefName`, never `part-N` labels.
  Re-parenting invalidates `part-N/M` ordinals → renumber labels or drop them and state `base: <branch>` in the same
  step.
- **Approval & execution:** present plan with `(a) yes, build the stack` / `(b) edit` / `(c) save plan to file and
  stop`. **Auto-mode default:** `(c)` — write plan to `docs/plans/pr-break-{pr-num}.md` and stop. On approval, cut
  `-part-N` branches; **child CI failure suggesting a bad seam → pause and ask before patching**.
- **New stack layer:** branch from parent head (`git switch -c <new> "origin/<parent>"` + `git branch --unset-upstream`,
  never rebase onto it). Derive go-live steps per merge from each layer's diff.
- **`gh stack` probe & recovery:**
  - Probe once: `gh extension list | grep -q 'github/gh-stack' && gh stack view >/dev/null 2>&1` (non-zero → manual
    fallback with `[<feature>-part-N/M]` title suffix and `## Stack` section). Propagate parent changes via
    `gh stack sync`, never merge.
  - **Recover existing stack as one unit:** `gh stack checkout <top-pr-url>` → confirm clean tree → snapshot
    `gh stack view --json` + `git for-each-ref --format='%(refname:short) %(objectname)' refs/heads` →
    `gh stack rebase` layer-by-layer (`--abort` and verify snapshot if unsafe) → verify ancestry + full tests →
    `gh stack push` (non-atomic; re-run on rejection until every remote head matches) → verify `headRefOid`, green CI,
    threads, and body SHAs.

## PR Takeover

Inherited PR (`overwrite` default, or `--stack` → `${HEAD_BRANCH}-takeover`):

1. **No self-approval:** both authors are PR authors post-takeover → request peer review; self-review is `COMMENT` only.
2. **Closed PR with deleted base:** rebase onto default branch and open replacement PR with `Closes #<original>` on its
   own line under `## Meta`. **Default-branch caveat:** `Closes #<original>` auto-closes PRs only on merge into the
   default branch; other base → close original after merge (`wk-pr-merge`). Stacked PRs get no closing line.
3. **Draft-base stack prompt (`--stack` on draft):** offer `(A)` stack anyway, `(B)` retarget to default (auto-mode
   default), `(C)` cancel.
4. **Signature gate (before any work):**
   ```bash
   gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/commits" --paginate \
     --jq '.[] | select(.commit.verification.verified | not) | .sha'
   ```
   - Overwrite + unverified SHAs: `git rebase --force-rebase --gpg-sign "origin/$BASE_BRANCH"` (`--force-rebase` is
     required so unmoved base isn't a no-op; changed HEAD SHA proves it ran) → confirm `gpgsig` header via
     `git cat-file commit <sha>` (local `%G?` of `N` is a false alarm when `gpg.ssh.allowedSignersFile` is unset) →
     `git push --force-with-lease="<head-branch>:<old-sha>"` → re-query API until empty.
   - Stack + unverified SHAs: do not rewrite parent; record unsigned SHAs as a merge blocker in handoff.
5. **Co-authorship:** discover authors via
   `git log --format="%an <%ae>" "$(git merge-base HEAD "origin/$BASE")..HEAD" | sort -u`. Add `Co-Authored-By` on every
   commit via `wk-commit`: user = `$WK_SKILLS_EMPLOYEE_EMAIL` (unset → stop); original author =
   `<id>+<login>@users.noreply.github.com` (never guess `<login>@<domain>`).
6. **Orient & audit:** read touched files, run baseline tests (prose/config diff → gate-preservation audit; dependency
   bump → major-version audit over every lockfile incl. transitive; linter bump enabling new rules → autocorrect +
   review each unsafe correction and touched fixture/corpus file). Triage inherited CI by job logs (canceled ≠ flake).
   **Scope `>30%` of original diff** in overwrite mode → auto-switch to stack mode.
7. **Merge-directive front-loading:** when the directive ends in merge, right after baseline validation dispatch
   `wk-adversarial-review` and inspect `reviews` — if all approvers are bots, surface `wk-pr-merge`'s bot-only choice
   now; failing pre-push/CI gates are in-scope work.
8. Run `wk-workflow` + self-review, update PR body, and post handoff comment via `wk-gh` + `wk-tone`.
