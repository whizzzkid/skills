---
skill: wk-pr-resolve
date: 2026-12-04
type: correction
severity: high
verified-against-source: n/a
---

A zero-comment run short-circuited base integration and left a CONFLICTING PR unmerged.

**What happened:** Step 2 fetched and computed `BEHIND > 0`, but the agent found no unresolved comments, reported
"nothing to resolve", and offered the base sync as an optional follow-up. The PR was `mergeable: CONFLICTING` because
its stacked parent had been squash-merged into the base. The user had to point out that the skill resolves conflicts.

**Root cause:** Step 2 says "unconditional", but the agent read that as unconditional *fetch*. It treated integration
as subordinate to the comment workload. Steps 1 and 2 also never query `mergeable` / `mergeStateStatus`, so the
conflict stayed invisible until the user flagged it.

**Suggested fix:**
- In Step 1, add `mergeable,mergeStateStatus` to the `gh pr view` fields.
- In Step 2, state explicitly that integration, not just fetch, is independent of comment count.
  `BEHIND > 0` or `CONFLICTING`/`DIRTY` → delegate to `wk-pr-update` and resolve before any report.
- A zero-comment run's terminal state is "branch integrated and mergeable", never "nothing to do, want me to sync?".
- Also note: if the stacked parent was squash-merged, `wk-pr-update` takes the `rebase --onto <parent-tip>` path.
  After that, re-check semantic drift the base introduced (e.g. version pins bumped on base that the branch's
  pinned references must follow), not only textual conflicts.
