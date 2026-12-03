---
skill: wk-sitrep
date: 2026-12-03
type: gap
severity: medium
verified-against-source: n/a
---

Auto-review dispatched against a PR that had already merged, leaving an orphan pending draft.

**What happened:** The start run's gather saw a review-requested PR as "CI pending". By the time the auto-review step ran hours later, the author had already self-merged it. A light review was launched anyway and a pending draft was posted on the merged PR, then listed under "Needs attention now" and ticked as a done auto-action. The end-of-day gather found the mismatch.

**Root cause:** The live-state re-check before dispatch relied on the gather-time snapshot instead of a fresh read of each PR's merge state right before launching.

**Suggested fix:** In the auto-review stage, re-read each PR's `state`/`merged` in the main context immediately before dispatch, and again before writing the draft into Needs attention. Merged or closed means no review and no listed draft. In the end flow, treat a ticked auto-action whose draft sits on a merged PR as a mismatch note, never a clean completion.
