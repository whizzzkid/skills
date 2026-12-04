---
class: principle
---

# Integration is independent of comment count

**Rule** — Step 2 runs fetch, ahead/behind, AND base integration on every run, whatever the comment count. Step 1
reads `mergeable` and `mergeStateStatus` with the PR fields. `$BEHIND > 0`, `mergeable: CONFLICTING`, or
`mergeStateStatus: DIRTY` → integrate before any report (`UNKNOWN` → re-query until GitHub computes it). A
zero-comment run ends at "branch integrated and mergeable", never "nothing to resolve, want me to sync?".

**Why** — The Step 2 HARD RULE named only "fetch + ahead/behind", so an agent read "unconditional" as unconditional
fetch and treated integration as subordinate to the comment workload. With zero unresolved comments it reported
done and offered the base sync as optional, leaving a `CONFLICTING` PR (its stacked parent squash-merged into the
base) unmerged. Neither Step 1 nor Step 2 queried the merge state, so the conflict stayed invisible.

**Where** — `SKILL.md` → Hard Rule 7, Step 1, Step 2 HARD RULE; `references/commands.md` §1 field list.

## Escalation

- Hard Rule 7 ("`$BEHIND > 0` → integrate first") predates the report and was violated → escalated one rung to
  `**Important:**` and widened to cover a conflicting merge state.
- The Step 2 HARD RULE text was under-specified (it named fetch, not integration) → clause added, not a label bump.

## Not changed

- Squash-merged stacked parent → `wk-pr-update` already routes `rebase --onto` (Stage 2/3b); no edit needed.
- Semantic drift the base introduced (version pins bumped on the base that the branch's pinned references must
  follow) → owned by `wk-pr-update`, not folded here. Since folded into `wk-pr-update` Stage 5 (tree-wide grep for
  the old pin); see the
  [`wk-pr-update` reference](../../pr-update/references/2026-12-04_grep-tree-for-base-bumped-pin.md).
