---
class: principle
---

# Auto-launch PR reviews — mechanics

Detailed flow for `SKILL.md` § Stage 7 (`start` only). Runs after the live page
is committed. It is an auto-action, not interactive triage — the orchestrator
dispatches read-only-gathering subagents that each drive one review.

## Rule

- **Source the candidate set, never re-query it.** Reuse the Stage 2 GitHub agent's "PRs to review"
  bucket (already `--draft=false --owner="$GITHUB_ORG"`). Re-querying the set risks
  drift from the compiled report; re-checking each candidate's state (below) is not a re-query.
- **Skip settled PRs.** Re-check each candidate's live `state` and `reviewDecision` right before dispatch; merged,
  closed or approved → no review, no worktree. A review there is wasted work.
  - Approved = `reviewDecision: APPROVED`, or an empty decision with any reviewer's `APPROVED` entry in
    `latestReviews` (another reviewer's approval clears the user's request); `REVIEW_REQUIRED` keeps the candidate.
  - Read it fresh in main (`gh pr view <n> --json state,reviewDecision,latestReviews`), never from the gather
    bucket: a gather-time "CI pending" can be a self-merged PR by dispatch, and its draft becomes an orphan on a
    merged PR.
- **Repo allowlist required.** Filter candidates to repos in the project's
  config `review_repos` allowlist before dispatching any subagent — scope to
  repos the user actively works in, not every repo cloned locally.
  - No allowlist configured → review nothing; report the skipped PRs. Never
    fall back to "all cloned repos".
- **Local clone required.** Base clones at `$GITC_ROOT/$EMPLOYER/<repo>`
  (`$GITC_ROOT` default `$HOME/gitc`). The orchestrator checks
  `test -d "$GITC_ROOT/$EMPLOYER/<repo>"` per PR.
  - Skip and report any repo without a local clone. Never implicitly `git clone`
    — cloning an unfamiliar repo is a side effect the user did not request.
  - Probe remote access once per clone (`git -C <clone> ls-remote --heads origin >/dev/null`) before
    dispatch. A shell launched unattended may hold no SSH key; report the skip up front rather than letting
    every worker fail at fetch.
- **Derive concurrency from nested demand, never a fixed count.** Each review
  subagent spawns mandatory nested workers of its own, so a parent occupying the
  last free slot blocks on a child it is required to spawn and the run deadlocks
  until parents are interrupted and the reviews serialized by hand.
  - Budget top-level reviews as
    `floor(runtime_agent_limit / (1 + max_mandatory_nested_fanout))`.
  - Read `max_mandatory_nested_fanout` from the review skill's own contract rather
    than assuming it; unknown → treat as 1, never 0.
  - Budget below 2 → run the reviews serially. Carry the remainder to the next
    `start`; a large queue must never spawn an unbounded fleet.
  - Reserve before launching, never on failure — slot exhaustion mid-fleet cannot
    be recovered without interrupting work already in flight.

## Pending draft only — never submit a live review

- The subagent drives [`/wk-pr-review`](../../pr-review/README.md) Phase 5, which
  posts a **PENDING** (draft) review the user submits from the GitHub UI.
- Never call an endpoint that submits, approves, or requests changes on the
  user's behalf: no `gh pr review --approve/--request-changes/--comment`, no
  `POST /pulls/{n}/reviews` with an `event` field.
- A prose "invoke `/wk-pr-review`" instruction does NOT guarantee the skill's
  exact posting mechanics — an orchestrator can improvise a live submit. Hold
  the subagent to the pending-review contract against its own tool calls, not
  the prose.
- Live reviews are irreversible: per the GitHub API only a still-`PENDING`
  review can be deleted; a submitted approve/request-changes cannot be undone.

## Per-PR subagent

Prepend the gathering-subagent contract (`references/subagent-contract.md`).
Each subagent:

1. `cd "$GITC_ROOT/$EMPLOYER/<repo>"`.
2. Create a detached review worktree at the PR head with plain git, never a user alias:

   ```bash
   git fetch origin "+pull/<n>/head:refs/remotes/origin/pr/<n>"
   sha=$(git rev-parse "refs/remotes/origin/pr/<n>")
   wt_dir="worktrees/review-<n>"
   if test -d "$wt_dir"; then git -C "$wt_dir" checkout --detach "$sha"; else git worktree add --detach "$wt_dir" "$sha"; fi
   ```

   - **Never name a recipe variable after a zsh special** (`path`, `status`, …): subagent shells may be zsh, where
     `path=…` replaces the command search path and `status=…` aborts as read-only. Rules:
     [`wk-workstyle-shell`](../../workstyle-shell/README.md).

   - **Fetch into a per-PR ref, never read `FETCH_HEAD`:** linked worktrees share it, so a parallel subagent's
     fetch can overwrite it between this fetch and the read.
   - **Unattended recipes call primitives, not aliases.** A user's worktree alias can open `$IDE` or run a repo hook
     on the new path and `git pull` the base clone, so one editor window spawns per PR and the user's checkout moves.
     Read an alias's definition before trusting it equals the command it wraps.
   - The `review-<n>` path never collides with the user's own branch worktree; reusing it on a later run only
     re-detaches it (a review worktree holds no work).
3. Invoke [`/wk-pr-review`](../../pr-review/README.md) scoped to that PR, in
   `light` mode — never `medium` or `heavy`. Report the draft's review URL.

## Open the draft

- **Re-check at publish time.** PRs merge while reviews run: re-read each PR's `state`/`reviewDecision`/
  `latestReviews` after its review returns; merged, closed or approved (test above) → do not open or list the draft.
- Subagents never `open` (contract). After a draft is verified `PENDING`, the orchestrator runs
  `open "<review-url>"` once per draft so the user lands on the pending review to submit or discard it.
- Every posted draft, and every older `PENDING` draft on a still-open PR, appears as its own open checkbox in the
  Needs attention now section ([`needs-attention.md`](needs-attention.md)), never in the GitHub Inbox; an unopened,
  unlisted draft is how drafts pile up unnoticed. Drafts on merged or closed PRs are not listed.

## Render

- Render each launched review as a `data-done="true"` ⚙️ Auto-Actions item in
  col2, linking the PR — mirrors Stage 2b/2c auto-action rendering.
- The page is already written when Stage 7 runs: replace the Auto-Actions
  placeholder line in place with the launched items; never append them beside
  it (a surviving placeholder contradicts the items under it).
- Never render the *launch* as a passive `data-done="false"` TODO; the open work is the draft line.
- **Write the drafts back, then re-publish.** Patch each posted draft into Needs attention now group 1, re-run the
  Stage 5 render gate, commit and push a second time — steps in
  [`needs-attention.md` § Stage 7 write-back](needs-attention.md#stage-7-write-back). (Stage 7 runs after Stage 6's
  commit, so without this pass the drafts it creates never reach the page.)
