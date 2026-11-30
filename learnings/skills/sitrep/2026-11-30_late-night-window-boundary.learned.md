---
skill: wk-sitrep
date: 2026-11-30
type: gap
severity: medium
verified-against-source: n/a
---

Work done late on the last workday lands after local midnight, so a bounded window files it under the gap day, not the closed day.

**What happened:** A merge-and-ticket-transition batch ran a few minutes after midnight in the sitrep timezone but still on the previous evening on the clock the ticket system stamps in. The closed-day window excluded it and the weekend window held it, so the closed day's evidence looked nearly empty while its page still listed those merges as pending.

**Root cause:** The shared-gather rule assigns evidence strictly by half-open windows in one timezone and has no instruction for a batch that straddles the boundary or for gap-day evidence that is really the last working day's work.

**Suggested fix:** When a gap-day window holds user-authored evidence within a few hours of the boundary, include it in the closed day's snapshot and the standup's Yesterday under an explicit "late, after midnight" label, and state the timestamps and the reclassification in Meta and in the snapshot's corrections line.
