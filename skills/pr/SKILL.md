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
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# PR

Full GitHub PR lifecycle: dynamic base detection, draft creation, fork CI gate, submitted self-review, CI polling,
marking ready, stacking/splitting, and PR takeover.

## Hard Rules

0. **Route every GitHub read/write through `wk-gh`.** Unconditional — a review waiver skips Rule 2 only. Pass bodies
   with `<<'EOF'` heredocs; reject empty, truncated, or shorter-than-submitted bodies.
1. **Verify every SHA, run ID, URL, and PR number from a command run this turn.** Capture `$PR_NUMBER` from
   `gh pr create` stdout before any follow-up write — never extrapolate numbers or send dependent writes in parallel.
2. **Adversarial review gates merge, not publish — once per change.** `gh pr create`, pushes, and `gh pr ready` are
   ungated; dispatch `wk-adversarial-review` once after Step 5 marks ready.
   - Finding-response commits and tree-identical rewrites preserve clearance; unmatched scope gets one delta review.
   - Incorporate findings via `wk-commit` without asking; pause only for ambiguous design choices.
   - Report repo-enforced gates (required checks, branch protection, CODEOWNERS) separately from skill conventions.
3. **Resolve `$BEST_BASE` dynamically before `gh pr create`.** Pass `--base "$BEST_BASE"` always; never hand-type it.
4. **Re-poll GraphQL `reviewThreads` before every post-push status report.** Green CI + `reviewDecision` never prove
   "only approval left" — bots post inline findings under empty bodies. Wait for each bot's review on `headRefOid`;
   open threads route to `wk-pr-resolve`.
5. **No early return after `gh pr create`.** Run sync → self-review → CI poll → bot feedback → test-plan ticks →
   `gh pr ready`. Valid stops: CI red after 3 fix loops, `blocked` review needing input, or explicit user hold.

## Step 1: Scope & Dynamic Merge-Base

1. Candidates = default branch (`origin/HEAD`) + open PR heads (`gh pr list --state open --json headRefName
   --jq '.[].headRefName'`).
2. Loop with `while IFS= read -r CAND` (never unquoted `for`), fetch each, compute
   `git rev-list --count "origin/$CAND..HEAD"`; closest non-self ancestor → `$BEST_BASE`.
3. `$BEST_BASE != $DEFAULT_BRANCH` → confirm: (A) stack on `$BEST_BASE`, (B) retarget to `$DEFAULT_BRANCH`, (C) cancel.
4. Fetch `origin/$BEST_BASE` and run `git diff "origin/$BEST_BASE...HEAD" --shortstat`. Large/mixed diff → offer
   splitting (see Stacking & Splitting).

## Step 2: Create Draft PR

- **Always `--draft`** unless user explicitly requests ready or a repo bot requires non-draft.
- **Fork CI gate:** if `gh repo view "$(git remote get-url --push origin)" --json isFork,parent` shows `isFork: true`
  and `parent` is the target, enable fork Actions (`gh api -X PUT repos/<fork>/actions/permissions -F enabled=true`),
  sync base (`gh repo sync <fork> --branch "$BEST_BASE"`), open a CI-only PR in `<fork>`, wait for green on its HEAD,
  fix red first, then open upstream PR and close fork PR. All jobs skipped/none ran → note "no fork CI signal".
- **Template & metadata:** prefer `.github/pull_request_template.md`, populate every section, preserve metadata across
  edits, link matching `docs/plans` or `docs/specs` under `## Meta`. Titles use conventional commit + emoji per
  `wk-commit`.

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

- **Sibling PRs in one session:** intersect `git diff --name-only "origin/<base>...<head>"`. Overlap → state merge order
  and conflict files in both bodies; same insertion anchor → offer stacking.

## Step 3: Post-Creation Lifecycle & Self-Review

1. **Sync description** on drift without asking (ask only if content is ambiguous).
2. **Submitted `COMMENT` self-review before CI poll** (mandatory for every diff size):
   - Explain non-obvious decisions, security paths, behavioral changes, tradeoffs, and rejected alternatives. Skip
     formatting, renames, boilerplate, and unsourced quantitative claims.
   - Dedupe against existing self-review threads, scan sibling paths for the same flaw class, and fix stale comments.
   - **Validate hunk lines:** verify every `line` lies inside a `@@` hunk in `git diff "origin/$BASE...HEAD" -- "$FILE"`
     (`Read` lines ≠ hunk lines). Out-of-hunk → snap to nearest commentable line or move to review body (anchorless
     `comments[]` returns 422).
   - **Write JSON payload via file tool** to `/tmp/agent/gh/{owner}/{repo}/pulls/{n}/self-review.json` (`commit_id` =
     live `headRefOid`, `"event": "COMMENT"`, `body`, `comments[]`), then POST sequentially:
     ```bash
     gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/reviews" --method POST \
       --input "/tmp/agent/gh/{owner}/{repo}/pulls/$PR_NUMBER/self-review.json"
     ```
     Never leave pending (omitting `event`) or scatter via `/pulls/{n}/comments`.
   - **Verify `position == original_position`** after POST; mismatch → preserve body, `DELETE /pulls/comments/{id}`,
     re-post against HEAD.
   - **Updating:** list own reviews (`GET /pulls/{n}/reviews`). Delete old `PENDING` self-review after folding valid
     notes (ask if pending draft holds user's own notes). Never re-post submitted comments; reply on stale threads and
     post a new `COMMENT` review only for new commits.
3. **Poll CI** in background; fix red CI before marking ready.

## Step 4: Green CI & Automated Feedback

1. Run `wk-pr-resolve` drift check across description, self-review threads, and reviewer/bot comments.
2. Fetch unresolved GraphQL `reviewThreads` + review bodies; fix valid small bot findings in-round, defer only large or
   contested items.
3. Re-sync description and confirm self-review ran this session.

## Step 5: Mark Ready & Pre-Merge Gate

- **Never end a turn with a finished draft PR** unless user said hold-as-draft.
- **Tick verified test-plan boxes before `gh pr ready`** (cite only current-turn SHAs/runs); run Step 3 self-review
  first if skipped.
- Run `gh pr ready "$PR_NUMBER"` → report `PR #{number} is marked ready for review: {url}`.
- Dispatch `wk-adversarial-review` once after ready (unless waived this session).
- **Pre-merge CI check:** verify non-empty terminal green `statusCheckRollup` for *current* `headRefOid`:
  ```bash
  gh pr view "$PR_NUMBER" --json statusCheckRollup,headRefOid \
    --jq '{head: .headRefOid, checks: [.statusCheckRollup[] | (.status // .state)] | unique}'
  ```
- **Trivial-PR fast path:** `<25` hand-written lines + `clear` with zero findings → offer `gh pr merge --auto --squash`.

## Stacking & Splitting

- **Five split invariants (any violation → rework plan, never ship):**
  1. *Functional equivalence:* merged children reproduce parent diff exactly.
  2. *Isolation:* each child builds, lints, and passes tests on its own branch.
  3. *Stack-order coherence:* each child reads self-contained with no forward refs.
  4. *Description completeness:* names blocker, what it blocks, and deferred work.
  5. *Reviewer digestibility:* cut by coherent review units, not raw LOC.
- **Before splitting:** draft original (`gh pr ready --undo "$PR_NUMBER"`; abort if auto-merge refuses), append split
  notice, cap at **≤5 children** ordered by data-dependency (data providers before gates), and require explicit user
  approval before cutting `-part-N` branches.
- **Stack operations:** derive merge order strictly from `baseRefName` (never `part-N` labels). Branch new layers from
  parent head (`git switch -c <new> "origin/<parent>"` + `git branch --unset-upstream`, never rebase onto it). Recover
  existing `gh stack` stacks as one unit (`gh stack rebase` → verify → `gh stack push`; propagate parent changes with
  `gh stack sync`, never merge). Derive go-live steps per merge from each layer's diff.

## PR Takeover

Inherited PR (`overwrite` default, or `--stack` → `${HEAD_BRANCH}-takeover`):

1. **No self-approval:** both authors are PR authors post-takeover → request peer review; self-review is `COMMENT` only.
2. **Closed PR with deleted base:** rebase onto default branch and open replacement PR with `Closes #<original>` under
   `## Meta`.
3. **Signature gate before any work:**
   ```bash
   gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/commits" --paginate \
     --jq '.[] | select(.commit.verification.verified | not) | .sha'
   ```
   - Overwrite + unverified SHAs → `git rebase --force-rebase --gpg-sign "origin/$BASE_BRANCH"`, verify `gpgsig` via
     `git cat-file commit <sha>`, `git push --force-with-lease`, re-query until empty.
   - Stack + unverified SHAs → do not rewrite parent; record unsigned SHAs as a merge blocker in handoff.
4. **Co-authorship:** `Co-Authored-By` on every commit via `wk-commit` (user: `$WK_SKILLS_EMPLOYEE_EMAIL`; original
   author: `<id>+<login>` noreply GitHub email, never guessed).
5. **Scope >30% of original diff** in overwrite mode → auto-switch to stack mode.
6. Read touched files, run baseline tests, triage inherited CI by job logs (canceled ≠ flake), run `wk-workflow` +
   self-review, update PR body, and post handoff via `wk-gh` + `wk-tone`.
