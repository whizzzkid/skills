# wk-pr

> Create and manage GitHub pull requests — draft creation, stacking, CI polling, self-review, and marking
> ready — with adversarial review gating merge.

**Version:** `2026.12.23-085008`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr [base-branch]` |
| Model-invocable | Automatic on: "create a PR", "open a PR", "push for review", "stack this PR", or "mark PR ready" |

## How It Works

```mermaid
flowchart TD
    A[Start] --> B[Step 1: Detect true base branch]
    B --> C[Measure scope vs resolved base]
    C --> D{> 30 LOC?}
    D -->|yes| E[Offer wk-pr-break split]
    D -->|no| I[Step 2: Resolve repo PR template]
    E --> I
    I --> J[Detect Jira key → append to title]
    J --> F{Push remote is a fork of target?}
    F -->|yes| FC[CI-only PR inside fork → wait green]
    F -->|no| K[gh pr create --draft --base BEST_BASE]
    FC --> K
    K --> W[Step 3: gh pr view --web — once per PR]
    W --> L[Update PR description]
    L --> P["Step 3: wk-self-review"]
    P --> D1{"User hold or code or tests left to write?"}
    D1 -->|yes| M
    D1 -->|no| S["Step 5: Record questions, sync test boxes, gh pr ready"]
    S --> R[Step 5: wk-adversarial-review — the one dispatch, pre-merge]
    S -.->|CI runs concurrently| M["Poll CI and fix failures"]
    M -->|green| Q["Step 4: Sync checks and address feedback"]
    R --> G{Verdict?}
    G -->|blocked| H[Fix blockers via wk-commit → re-invoke]
    H --> R
    G -->|clear| T[Step 6: wk-retro]
    click E href "https://github.com/whizzzkid/skills/blob/main/skills/pr-break/README.md" _blank
    click H href "https://github.com/whizzzkid/skills/blob/main/skills/commit/README.md" _blank
    click P href "https://github.com/whizzzkid/skills/blob/main/skills/self-review/README.md" _blank
    click R href "https://github.com/whizzzkid/skills/blob/main/skills/adversarial-review/README.md" _blank
    click T href "https://github.com/whizzzkid/skills/blob/main/skills/retro/README.md" _blank
```

## Noteworthy

- **Tracker URLs are sourced identifiers** — the issue-tracker host in a PR body is resolved from a command (the
  connector's accessible-resources call or a sibling PR body), never typed from memory.
- **A new PR's number is read, then cited** — it comes from `gh pr create` stdout, and a supersede or close comment
  citing it is sent only after the create returns, never in the same parallel batch.
- **A new stack layer branches from the parent PR head** — `git switch -c` from the parent branch, never a rebase
  onto it, so base commits the parent lacks stay out of the stacked diff.
- **A stack's go-live steps are derived per merge** — each layer's diff decides what that merge makes live, and each
  prerequisite (flag rule, secret, config) attaches to the first merge whose code reads it.
- **Merge gates are reported by source** — repo-enforced gates (required checks, branch protection, CODEOWNERS) are
  listed apart from skill conventions; a convention is labelled as one, never called a merge blocker.
- **HARD RULE — always draft first:** PRs are always created with `--draft`. Never create a non-draft PR
  unless the user explicitly requests it.
- **Ready before CI finishes:** record open questions and pending decisions in the description. Only a user hold or
  unwritten code or tests justify staying in draft.
- **Adversarial review gates the merge, not the publish:** `gh pr create`, pushes, and `gh pr ready` are
  ungated — publishing is reversible. The review is dispatched exactly once, after the PR is marked ready, so CI runs alongside
  it. Finding-response commits and tree-identical rewrites preserve clearance;
  only unmatched new work gets a delta-scoped review. Clear lineage is required
  before merge or `--auto` enablement. No size exemption.
- **Self-review gates `gh pr ready`:** no PR is marked ready until [`wk-self-review`](../self-review/README.md) has
  run for it this session, whatever the diff size; a skipped mandatory step is run on discovery, never only confessed
  in the hand-off.
- **Review threads are re-polled after every push:** green CI and a merge state of "review required" never mean only
  approval is left. Before any status report the skill queries unresolved `reviewThreads` (GraphQL) once each bot
  reviewer has reviewed the current head, and treats any open thread as work.
- **Fresh CI per push before merge:** Every push that lands new commits starts a new CI run. The skill verifies
  the run for the *current* HEAD SHA has completed and is green before merging — a prior green run against
  older commits never satisfies the gate.
- **Base detection is non-trivial:** The skill computes the closest merge-base across all open PR branches, not
  just `main`. Silent mis-basing causes wrong CI targets and inflated diffs; the detected `$BEST_BASE` is used
  for both `--base` and scope measurement. `gh pr create` is gated on the loop having actually run — never on
  the assumption that a branch "obviously" targets the default. The loop iterates candidates with
  `while IFS= read -r`: an unquoted `for CAND in $CANDIDATES` does not word-split under zsh, which drops every
  candidate and leaves the `999999` sentinel looking like a genuine detection failure.
- **Fork CI runs before the upstream PR:** When the push remote is a fork of the target, upstream CI on fork PRs can
  wait on maintainer approval (`action_required`). The skill first opens a CI-only PR inside the fork, waits for green
  on its HEAD, then opens the upstream PR — so the maintainer never receives a change with no CI signal.
- **Stacking delegates to `gh stack`:** For a stack of dependent PRs the skill prefers the `github/gh-stack`
  extension (when installed and the repo is enabled for the stacks preview), delegating branch creation, base
  chaining, linked submission, and cascading conflict recovery. Existing stacks
  are snapshotted, rebased, validated, and pushed as one unit; independent layer
  rebases are forbidden. Parent changes propagate through `gh stack sync`, never a merge: the tool linearizes
  layers, and a lower-layer merge can rewrite and retarget the remaining ones.
- **Sibling PRs get an overlap check:** when one session opens two or more PRs, their changed-file sets are
  intersected before any are called independent. Overlap puts the recommended merge order and expected conflict files
  in each PR body and the hand-off, with an offer to update the later PR once the earlier merges. Overlap at the same
  insertion anchor adds the alternative of stacking the later PR on the earlier one.
- **Screenshots are never improvised uploads:** when screenshots are requested the skill asks for an approved
  attachment route up front, or lists local paths in the body and hands attachment to the user.
- **Source plan is linked:** Step 2 pre-flights `docs/plans/` for the implementation plan the work derives
  from and links it (anchored to the phase) under `## Meta` — a vision/spec link is not a substitute.
- **PR template detection:** Repo `.github/pull_request_template.md` takes precedence over the hardcoded
  fallback template. Every section must be populated — no placeholders left behind.
- **Markdown bodies use quoted heredocs:** preserve backticks literally, then verify expected markers and body length
  both before the write and in the server-returned PR body.
- **Jira key suffix is auto-injected:** The title gets `[BOARD-NUM]` appended from the branch name or latest
  commit if a key is found, preventing [`wk-jira`](../jira/README.md) from needing to patch a keyless title post-creation.
- **PR description metadata is preserved, content is refreshed:** Before any description rewrite, metadata lines (build
  links, co-author trailers, issue-closing annotations) and human input are kept; everything else, including prompts or
  specs inside `<details>`, must match the current design. The one list, shared by every skill that writes a
  description, is `skills/pr/references/pr-description-metadata.md`.
