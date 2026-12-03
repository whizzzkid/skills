---
class: principle
source: learnings/skills/sitrep/2026-12-03_recheck-pr-before-review.learned.md
date: 2026-12-03
skill: wk-sitrep
---

# Re-read PR state in main before an auto-review, never from the gather

- **Rule:** Stage 7 reads each candidate's `state`/`reviewDecision` fresh in main (`gh pr view <n> --json
  state,reviewDecision`) right before dispatch and again before writing its draft back. Merged, closed or approved →
  no review, no listed draft. At `end`, a ticked review launch whose draft sits on a merged or closed PR is an orphan
  → mismatch note, never a clean completion.
- **Why:** The gather saw a review-requested PR as "CI pending". Hours later the author self-merged it, and the auto-
  review still ran from the gather snapshot: a pending draft landed on the merged PR, was listed under Needs attention
  now, and its launch was ticked done. Only the next end-of-day gather caught it.
- **Escalation:** re-violation of the 2026-10-29 skip-settled rule (baseline prose, installed before this report) →
  one rung up to `**Important:**`, plus the concrete main-context read that the prose left implicit.
- **Where:** `SKILL.md` Stage 7 and `end` Stage 3 ticked-span cross-check; [`auto-review.md`](auto-review.md) → Skip
  settled PRs; README.
