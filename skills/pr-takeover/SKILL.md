---
name: wk-pr-takeover
description: >-
  Take over a PR currently being worked on by someone else. Two modes: overwrite
  (default, checks out existing branch and continues as primary author) and stack
  (creates a new branch on top, leaving the original untouched). Runs the full
  wk-workflow. Use when asked to "take over", "continue", "pick up", "inherit",
  or "finish someone else's PR".
argument-hint: '<pr-number-or-url> [--stack]'
allowed-tools:
  - "Bash(git:*)"
  - "Bash(gh pr:*)"
  - "Bash(gh api:*)"
  - "Bash(gh repo:*)"
  - "Bash(npx skills:*)"
  - Read
  - Write
  - Edit
  - AskUserQuestion
  - Skill
model: sonnet
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: pull-request
env-vars:
  - WK_SKILLS_EMPLOYEE_EMAIL
metadata:
  author: whizzzkid
  version: "2026.12.23-082849"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-1.5
---

# PR Takeover

Take over an in-flight PR — understand existing work, join as co-author, drive to
completion via `wk-workflow`.

## Hard Rules

0. **Never self-approve.** Both authors are PR authors post-takeover → request peer review.
1. **Co-authorship on every commit** via `Co-Authored-By` trailers.
2. **Scope explosion → stack.** Takeover changes >30% of original diff → auto-switch to stack mode.
3. **Full `wk-workflow` always runs.** No phase skipping.
4. **PR description reflects combined work.** Preserve metadata per `skills/pr/references/pr-description-metadata.md`.
5. **Re-sign inherited commits before any work.** Step 3's signature gate runs before Step 4. (A required-signatures
   rule surfaces only at merge; re-signing then rewrites history under finished work and breaks every SHA cited since.)

## Step 1: Parse Arguments

`wk-pr-takeover <pr-number-or-url> [--stack]`

- `--stack` → stack mode; else overwrite mode.
- No argument → infer from current branch: `gh pr view --json number --jq .number 2>/dev/null`. Found → confirm; not found → ask.

## Step 2: Fetch PR Context

`gh pr view "$PR_NUMBER" --json number,title,body,headRefName,baseRefName,author,state,isDraft,reviews,comments`
plus `gh api` for review/timeline comments, `gh pr diff "$PR_NUMBER" | head -500`.
Summarize: goal, code written, review feedback, unresolved threads.

## Step 3: Check Out the Branch

### Revive precheck — closed PR with deleted base

`state: CLOSED` + `git ls-remote --heads origin "$BASE_BRANCH"` empty → no in-place revive. Recovery: rebase onto default branch, open new PR, cross-link.

### Overwrite Mode (default)

`gh pr checkout "$PR_NUMBER"` → verify clean + up to date. Conflicts → `wk-pr-update`.

### Stack Mode

```bash
HEAD_BRANCH=$(gh pr view "$PR_NUMBER" --json headRefName -q .headRefName)
git fetch origin "$HEAD_BRANCH"
git checkout -b "${HEAD_BRANCH}-takeover" "origin/$HEAD_BRANCH"
```

Stacked on draft → surface options: (A) stack anyway, (B) retarget to default (auto-mode default), (C) cancel.

### Signature gate — before any work

**HARD RULE — validate every inherited commit's signature right after checkout; re-sign before Step 4.** Check the whole
range, never the head alone (a range-scoped signing rule is not answered by a point sample):

```bash
gh api "repos/{owner}/{repo}/pulls/$PR_NUMBER/commits" --paginate \
  --jq '.[] | select(.commit.verification.verified | not) | .sha'
```

- Empty → continue.
- Overwrite mode, any SHA listed → re-sign, then verify:
  1. `git rebase --force-rebase --gpg-sign "origin/$BASE_BRANCH"` — re-signs every non-merge commit, keeps authors,
     drops merge-from-base commits. `--force-rebase` is required: onto an unmoved base the rebase is a silent no-op;
     a changed HEAD SHA is the only proof it ran.
  2. Confirm a `gpgsig` header per commit (`git cat-file commit <sha>`); a local `%G?` of `N` is a false alarm when
     `gpg.ssh.allowedSignersFile` is unset.
  3. `git push --force-with-lease="<head-branch>:<old-sha>"`, then re-run the API query → must be empty.
- Stack mode, any SHA listed → never rewrite the original branch; record the unsigned SHAs in the Step 10 handoff as a
  merge blocker for the original author.

## Step 4: Orient to Existing Work

Read the original request. Compare the full inherited diff (additions + deletions, not the preview) with the
estimated smallest design meeting that request. Record keep, shrink or replace and why. If intent is unclear, ask.
For shrink or replace, show both sizes and get the user's decision before Step 6.

Read all touched files. Identify: patterns, incomplete sections (TODO/FIXME),
test coverage. Run test suite as baseline per [test-runner examples](references/test-runner-examples.md).
Prose/config diff → gate-preservation audit instead.

- **HARD RULE — triage inherited CI by log; a canceled check is unexplained, never presumed infra.** Read the log of
  every non-green job, canceled included, before calling it a flake (a fail-closed gate that cancels its own build
  renders as a flake on the checks summary). Buildkite → `wk-buildkite` "Investigating failures"; GitHub Actions →
  `wk-gh` superseded-run rule.
- Dependency-bump PR → run `wk-renovate` Step 4's major-version audit over every lockfile (transitive majors
  included). Linter bump enabling new rules → autocorrect, then review each unsafe correction and every touched
  fixture or corpus file individually.

## Step 5: Establish Co-Authorship

`git log --format="%an <%ae>" $(git merge-base HEAD origin/$BASE)..HEAD | sort -u`
Sole author is user → skip. Otherwise: `export WK_CO_AUTHOR="$ORIGINAL_AUTHOR"`.

## Step 6: Plan Remaining Work

Plan unresolved feedback, incomplete code, missing tests and pre-existing failures against the agreed design.
Apply Hard Rule 2 to takeover churn, including deletions (net shrinkage can still replace most of a PR).

- **Directive ends in merge → front-load `wk-pr-merge`'s gates before any review.** Right after Step 4's local
  validation: dispatch `wk-adversarial-review` (the inherited diff is the finished change, so this is its one
  completion-gate run; a `light` PR review never dispatches it), and list approvers from `reviews` — every approver a
  bot → raise `wk-pr-merge`'s bot-only choice now. (Otherwise the merge gate finds no clearance record and stops
  mid-flow.)
- **Directive ends in merge → a failing pre-push or CI gate is in-scope work.** Fix it per `wk-commit`'s hook rule,
  then push. "Predates the PR" sets a separate-commit boundary, never a handoff.

## Step 7: Run `wk-workflow`

`Skill("wk-workflow")` — Plan from existing work, implement with `$WK_CO_AUTHOR`,
test both original + new code, adversarial review covers full diff, self-review
posts comments only (never approve), retro with `wk-learn pr-takeover`.

## Step 8: Update or Create PR

**Overwrite:** `gh pr edit` with combined description + takeover note; `git push origin HEAD`.

**Stack:** `gh pr create --draft --base "$HEAD_BRANCH"` with stacked-on reference;
update original PR to note continuation.

- **New PR replaces the original** (revive recovery, fresh superseding PR) → `Closes #<original>` on its own line
  under `## Meta`. A "supersedes #N" mention only links. **Important:** the keyword closes PRs too (field-verified;
  answer from this line, never memory, per `wk-gh`), but only on merge into the default branch; other base → close
  the original after merge (`wk-pr-merge`). A stacked PR builds on the original,
  so it gets no closing line.

## Step 9: Self-Review

`Skill("wk-self-review")` — post comments only, never approve.

## Step 10: Handoff Summary

`Skill("wk-gh")` + `Skill("wk-tone")` in this turn, then post the PR comment: mode, pre-existing failures, work
completed, deferred items, stacked PR reference. Every PR write in Steps 8–10 routes through `wk-gh` (terse body,
canonical comment footer — never the PR-description attribution line). `Co-Authored-By` email per wk-commit's HARD RULE: user =
`$WK_SKILLS_EMPLOYEE_EMAIL` (unset → STOP); original author = `<id>+<login>@users.noreply.github.com` (never guess `<login>@<domain>`).

---

## Post-Completion

Invoke `wk-learn pr-takeover`.
