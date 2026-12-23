---
name: wk-pr
description: >-
  Create a GitHub pull request and manage the post-PR workflow. Use when asked
  to create a PR, open a PR, push for review, or manage a stacked PR. Handles
  draft creation, stacking, CI polling, self-review, automated feedback, and
  marking ready.
argument-hint: '[optional: base branch for stacking]'
allowed-tools:
  - "Bash(git symbolic-ref:*)"
  - "Bash(git diff:*)"
  - "Bash(git log:*)"
  - "Bash(gh pr create:*)"
  - "Bash(gh pr edit:*)"
  - "Bash(gh pr view:*)"
  - "Bash(gh pr ready:*)"
  - "Bash(gh pr diff:*)"
  - "Bash(gh pr reviews:*)"
  - "Bash(gh stack:*)"
  - "Bash(gh extension list:*)"
  - "Bash(gh api repos:*)"
  - "Bash(gh api graphql:*)"
  - "Bash(gh repo view:*)"
  - "Bash(gh repo sync:*)"
  - "Bash(gh pr close:*)"
  - "Bash(git remote get-url:*)"
  - Read
  - AskUserQuestion
  - Write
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
  version: "2026.12.23-085008"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-1.5
---

# PR

Create draft PRs, manage stacks, and distinguish readiness for review from readiness to merge.

## Hard Rules

0. **All GitHub reads/writes follow [`wk-gh`](../gh/README.md).** Unconditional: "skip the review" waives Rule 2 only,
   never `wk-gh` routing. Use `<<'EOF'` heredocs; reject empty/implausibly-short/shorter-than-submitted bodies.
1. **Preserve PR body metadata across rewrites; refresh everything else** per
   `skills/pr/references/pr-description-metadata.md`. **Important:** an embedded prompt, spec or requirements block is
   content, not metadata, even inside `<details>`: design replaced → replace the block. (Review bots read it as the
   current requirements.)
2. **Adversarial review gates merge, not publish — once per change.**
   - Push / `gh pr create` / `gh pr ready` need no verdict; dispatch `wk-adversarial-review` once after Step 5 marks
     ready.
   - Merge requires clear review lineage; `blocked` → fix via `wk-commit`, re-invoke.
   - Finding-response commits and tree-identical rewrites preserve lineage; unmatched scope/refactor/logic gets one
     delta-scoped review.
   - **No-ask on findings:** incorporate immediately — fix blockers, fold improvements, commit via `wk-commit`. Pause
     only for genuinely ambiguous design decisions requiring user input.
   - **Report gates by source.** Telling the user what stands before merge → list repo-enforced gates (required
     checks, branch protection, CODEOWNERS — read them, never assume) apart from skill conventions like this rule.
     Label a convention "skill convention"; never call it a merge blocker or "needed before merge" (the repo does not
     enforce it).
3. **Resolve the true base before `gh pr create`.** Run Step 1's merge-base detection unconditionally. Do not call
   `gh pr create` until `$BEST_BASE` is computed this session. `--base` takes `$BEST_BASE` only — never hand-typed.
   `$BEST_BASE != $DEFAULT_BRANCH` → surface the A/B/C prompt first.
4. **Verify every claim from its source, not memory.** Re-read source files before writing behavioral descriptions;
   quote severity ladders directly. External-capability claims cite upstream source at composition time.
   **Very important:** every identifier (run id, SHA, URL incl. issue-tracker host — resolve it via the tracker
   connector's accessible-resources call or a sibling PR body, PR number) in the body or any follow-up (ticket comment,
   CI watch, self-review, cross-link) comes from a command run this turn. A new PR's number comes from `gh pr create`
   stdout — never extrapolated from earlier PRs (others open in between). Send a write citing it (supersede comment,
   `gh pr close --comment`) only after the create returns — never in the same parallel batch (wk-gh sequencing rule).
5. **HARD RULE — re-poll review threads before every status report after a push.** Green CI plus a `reviewDecision`
   / merge state never proves "only approval left": bots post inline findings under an empty review body. Query
   unresolved `reviewThreads` via GraphQL
   ([`../pr-review/references/graphql-unresolved-threads.md`](../pr-review/references/graphql-unresolved-threads.md))
   after each bot reviewer has a review whose `commit_id` equals `headRefOid`. Any unresolved thread is open work
   (`wk-pr-resolve`), never "awaiting approval". A review waiver does not waive this rule.

## Step 1: Assess Scope

- **Detect the true base (run unconditionally):** merge-base distance to every candidate (default branch + open PR
  heads); closest wins. Algorithm: [`references/base-detection.md`](references/base-detection.md). `$BEST_BASE` is the
  only value passed to `--base`.
- **Measure scope against `origin/$BEST_BASE`** (fetch first — a stale local ref inflates LOC):

```bash
git fetch origin "$BEST_BASE" --quiet
git diff "origin/$BEST_BASE...HEAD" --shortstat
```

- >30 lines → ask about splitting via `wk-pr-break`. Pass `$BEST_BASE` through to Step 2 — never re-detect.
- Check open PRs for a related spec: [`references/check-open-prs-for-spec.md`](references/check-open-prs-for-spec.md).

## Step 2: Create Draft PR

PR creation is ungated; adversarial review runs after Step 5.

- **Always `--draft`** unless the user explicitly requests otherwise. Early-ready override (user directs immediate
  ready) or bot-ready gate (repo bot needs non-draft) → `gh pr ready` after creation.
- **Review waiver:** user says "no review" → suppress the Step 5 gate; `wk-gh` routing still applies.
- **Link source plan and spec:** plan found → link it (anchored to the phase section) under `## Meta`; link the spec
  too. "Link reference material" means URLs in the body, not copied files.

```bash
grep -rliE '<branch-phase-or-feature-keyword>' docs/plans docs/specs 2>/dev/null
```

- **Body template:** [`references/pr-template.md`](references/pr-template.md) — search order, population rules,
  verification guarantee. Superseded & closed PRs:
  [`references/superseded-closed-prs.md`](references/superseded-closed-prs.md).
- **Simple PR (fallback — no repo template):**

```bash
PR_URL=$(gh pr create --draft --base "$BEST_BASE" \
  --title "feat(scope): ✨ description" --body "$(cat <<'EOF'
## Summary
- What changed and why

## Test plan
- [ ] How to verify the changes
EOF
)") && PR_NUMBER="${PR_URL##*/}"
```

- Capture the printed URL and derive `$PR_NUMBER` before any follow-up (Rule 4). `--base "$BEST_BASE"` MUST be on
  every `gh pr create` (Hard Rule 3). Titles use conventional commit + emoji per `wk-commit`. Jira key detected via
  `wk-jira` → append `[<KEY>]` as the last title token.
- **HARD RULE — push remote is a fork of the PR target → green fork CI before the upstream PR.** Upstream CI on fork
  PRs can wait on maintainer approval (`action_required`), so the first CI signal must come from the fork.
  - Detect: `gh repo view "$(git remote get-url --push origin)" --json isFork,parent`; `isFork` true and `parent` is
    the target repo → apply this rule.
  - Enable the fork's Actions if disabled (`gh api -X PUT repos/<fork>/actions/permissions -F enabled=true`); sync its
    base (`gh repo sync <fork> --branch "$BEST_BASE"`) so the fork PR diff matches upstream's.
  - Open a CI-only PR inside the fork (`gh pr create --repo <fork> --base "$BEST_BASE"`); skip Steps 3–5 on it. Wait
    for green on its HEAD, fix red first, then open the upstream PR and close the fork PR.
  - Every job skipped or none ran → state "no fork CI signal" in the upstream body; never claim CI passed.
- **Stacking:** use `gh stack` when available; probe `gh stack view`, non-zero → manual fallback. Details:
  [`references/gh-stack-stacking.md`](references/gh-stack-stacking.md).
  - **HARD RULE — recover an existing stack as one unit.** Never rebase/push layers independently. Snapshot refs →
    `gh stack rebase` → verify ancestry + tests → `gh stack push` → verify every remote head, current-head CI run,
    thread, and body-cited commit.
  - **Read merge order from `baseRefName`, never `part-N` labels** — labels drift after re-parent.
  - **`gh stack` stack → propagate parent changes with `gh stack sync`, never a merge.** Stack tooling linearizes
    layers and can rewrite and retarget the remaining layers after a lower one merges, discarding merge commits. Push
    rejected after such a rewrite → `wk-pr-update` Stage 6 replay rule.
  - **New layer on an open PR → branch from its head, never rebase onto it:** `git switch -c <new> origin/<pr-branch>`,
    then `git branch --unset-upstream` (a bare `git push` would hit the parent's branch). (A rebase replays every
    commit missing from the target — including base commits the parent lacks — into the stacked diff.)
  - **Go-live steps for a stack → derive them per merge from each layer's diff.** List what each merge makes live
    (code path wired, flag read, job scheduled); attach each prerequisite (flag rule, secret, config, migration) to
    the first merge whose code reads it. Secrets → `wk-plan`'s secret-ownership probe. (Early layers often only
    initialize a dependency; ordering steps as if the stack lands at once misstates what each merge exposes.)
- **Sibling PRs from one session → intersect changed-file sets before calling them independent.** Two or more PRs
  opened this session → intersect each one's `git diff --name-only "origin/<base>...<head>"`. Overlap → state the
  recommended merge order and the expected conflict files in each PR body and the hand-off; offer to update the later
  PR via `wk-pr-update` right after the earlier merges. (Independence is a file-overlap verdict, not a behavioral one:
  shared registries and config lists conflict even when behavior is disjoint.)
  - **Same insertion anchor (not merely the same file) → offer stacking the later PR on the earlier one** as the
    alternative: branch from its head per the new-layer rule, set `baseRefName` to the parent branch, and merge the
    parent in once when it changes (`gh stack` stack → the sync rule above). (A same-anchor conflict is certain;
    stacking keeps each diff scoped and the final merge one-sided.)
- **Screenshots need a sanctioned route — ask, never improvise an upload.** `gh` cannot attach images. Plan or user
  asks for screenshots → ask the user up front how to attach them (user drag-drop, committed docs asset, approved
  host); no answer → list local screenshot paths in the body and hand attachment to the user. (Ad-hoc uploads to a
  hosting service read as exfiltration and get denied at PR time.)
- **Body extras:** [`references/pr-body-extras.md`](references/pr-body-extras.md) — apply each matching sub-step.

## Step 3: Post-Creation Workflow

**HARD RULE — no early return after `gh pr create`.** Continue into the full lifecycle. Valid stopping points: CI
failing after 3 fix-loops, `blocked` review requiring user input, explicit user interjection. Side actions
(Slack/Jira/docs) are continue signals, not completion.

After draft creation (or pushing new commits to an existing PR):

- **Very important: open in browser.** `gh pr view "$PR_NUMBER" --web` is the next tool call after every
  `gh pr create` — once per PR created, every stacked layer and sibling included — before items 1–3. Skip only in a
  headless session. (A clause beside heavier rules gets dropped; multi-PR flows skipped it for every later PR.)

1. **Sync description** — preserve metadata per Rule 1. **HARD RULE — no-ask on drift sync.** Never ask before
   syncing drift (PR body, self-review threads, Jira, docs); ask only when sync *content* is ambiguous.
2. **Invoke `wk-self-review` immediately.** **HARD RULE — self-review launches before the CI poll, never after CI
   green.** Do not start item 3 until the self-review is posted. **HARD RULE — never compose inline
   comment payloads directly from `wk-pr`.** Delegate to `wk-self-review` via the Skill tool; never call
   `gh api .../pulls/{n}/comments` (scatters notes, skips the single review).
3. **Apply Step 5 now** to each draft, then poll CI in the background. Fix failures before Step 4 or merge.

## Step 4: Once CI is Green

1. **`wk-pr-resolve` drift check** — surface and resolve drift in description, self-review threads, reviewer comments.
2. **Sync description + check off CI items** — tick satisfied test-plan items; re-sync after every state change.
3. **Important:** **HARD RULE — self-review is mandatory after CI green.** If Step 3's self-review was skipped,
   invoke now. No size/scope exemption; skipping requires explicit user instruction this session — never silent skip.
4. **Address automated feedback** — fetch unresolved `reviewThreads` (GraphQL, per Rule 5; REST comments carry no
   resolution state) plus review bodies. Fix small correct findings in-round; defer only large, contested, or
   out-of-scope ones.

## Step 5: Mark Ready

**Important:** **HARD RULE — never end a turn with ANY draft PR whose work is done.**

- Apply this check on every push to every session draft, even across iterations.
- Keep a draft only on explicit user instruction or if code or tests remain to be written.
- List open design questions and pending teammate decisions in the PR body. After the checks below, run
  `gh pr ready` without waiting for answers, CI, or a review verdict.

- **HARD RULE — check off the test-plan boxes before `gh pr ready`, not after.** Tick boxes verified by local checks;
  leave unverified unticked; re-sync when CI goes terminal. Every identifier written while ticking comes from a
  command this turn (Rule 4).
- **Important:** **HARD RULE — no `gh pr ready` until `wk-self-review` has run for this PR this session.** Every
  diff size, one-line included (Step 4 item 3). Not run → invoke it now, then ready; after ready, dispatch the gate
  below. A skipped mandatory step is run, never only disclosed in the hand-off. (Tiny diffs read as exempt skipped
  both reviews.)
- `gh pr ready` → confirm: "PR #{number} is marked ready for review: {url}"

### Adversarial-review gate (after ready, before merge)

Dispatch `wk-adversarial-review` — the completion gate and only dispatch point. CI runs concurrently. Lineage per
Rule 2.

**HARD RULE — verify CI for the *current* HEAD before merge, not before ready.** A green run on an earlier HEAD never
counts. An empty `statusCheckRollup` is NOT green — require checks present. Re-poll until terminal and green for
`headRefOid`:

```bash
gh pr view --json statusCheckRollup,headRefOid \
  --jq '{head: .headRefOid, checks: [.statusCheckRollup[]|(.status//.state)]|unique}'
```

**Trivial-PR fast path:** <25 lines + `clear` with zero findings → `gh pr merge --auto --squash`; quote verdict and
line count.

## Step 6: Session Retro

Invoke `wk-retro` after the PR is marked ready.

## Post-Completion

Invoke `wk-learn pr`.
