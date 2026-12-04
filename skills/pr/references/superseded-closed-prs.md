---
class: principle
---

# Superseded & closed PRs

**Rule** — Put `Closes #N` (own line, `## Meta`) in a PR that supersedes PR `#N`. The keyword auto-closes
referenced PRs as well as issues, but only when the superseding PR merges into the repo's default branch;
other base → close the original after merge (`gh pr close`). A bare "supersedes #N" mention only links. A PR
auto-closed by a squash-merged + deleted base cannot be reopened or retargeted (`gh pr reopen` and
`gh pr edit --base` both fail) — create a fresh superseding PR (rebase mechanics: `wk-pr-takeover` Step 3).

**Why** — without a closing keyword the superseded PR silently stays open; assuming a squash-merged +
deleted-base PR can be revived wastes a reopen attempt and blocks the follow-up.

**Evidence (2026-12-03)** — an earlier version of this rule said the keyword never closes a PR. Field check
reversed it: every PR named by `Closes #N` in a merged combined dependency PR carries a `ClosedEvent` whose
`closer` is that merged PullRequest, with the merger as actor, seconds after the merge. A manual `gh pr close`
leaves `closer` null, so the event is the keyword's. Probe:
`gh api graphql` → `pullRequest.timelineItems(itemTypes:[CLOSED_EVENT]){... on ClosedEvent{closer{__typename}}}`.
The merged PR's `closingIssuesReferences` stays empty even then: it indexes issues only, so it is no evidence
either way for a PR target (re-probed 2026-12-04).

**Where** — Step 2, PR body composition, whenever a PR supersedes or references another PR for closure.
