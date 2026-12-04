---
skill: wk-adversarial-review
date: 2026-12-04
type: pattern
severity: low
verified-against-source: n/a
---

For a PR stack, review the cumulative diff once and route each fix back to the layer that introduced the code.

**What happened:** A four-PR stack was reviewed as one cumulative diff against the default branch: one sweep agent,
three lens agents, and a skeptic for each blocker. The single blocker (a privacy claim) was refuted and downgraded to a
suggestion. The suggestions were fixed bottom-up, one commit per layer. Each child absorbed its parent with a merge,
and the one conflict was resolved by keeping both sides.

**Root cause:** The skill describes a single PR. It is silent on stacks: which diff to review, where fixes land, and
how to record lineage for each head. It also assumes `.review-playground/` is ignored by git, but in a repo that does
not ignore it, the folder shows up as untracked.

**Suggested fix:** Add a stack note: review `origin/<default>...<top-of-stack>`, attribute each finding to the lowest
layer whose diff adds the line, fix there, then propagate the fix upward by merging (never by rebasing pushed layers).
Write the clearance record for the top head. When `.review-playground/` is not ignored, add it to
`$(git rev-parse --git-common-dir)/info/exclude` rather than to a committed `.gitignore`.
