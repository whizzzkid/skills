---
class: principle
source: learnings/skills/cal/2026-12-14_free-blocks-overlappable.learned.md
date: 2026-12-14
skill: wk-cal
---

**Rule** — Busy = every non-declined event not marked Free. `list_events` omits the Free/Busy (transparency) field,
so read it with one `get_free_busy` on the same calendar: a non-declined event absent from its busy ranges is marked
Free and overlappable. Prep and scorecard blocks book over it at the preferred time and full length. Neither call
answers → record the gap and query again; never report a slot busy without evidence.

**Why** — A scorecard was not created because the only gap before a self-only block was shorter than the 45-min
need, and the block was treated as busy. It was marked Free. Verified against the connector: `list_events` returns
no Free/Busy field, while `get_free_busy` left a Free-marked block out of its busy ranges and kept an unanswered
meeting in them, so free/busy matches the existing RSVP rule and exposes Free status.

**Not a guard relaxation** — The every-non-declined-event-is-busy rule targets RSVP state. Free is the user's own
declaration that the time is available, and the calendar's free/busy view already honors it. The flexible-block
proposal path (consent before booking over a Busy-marked habit block) is unchanged.

**Where** — `SKILL.md` → §Smart Event Creation Step 2 (busy definition, Free/Busy read, single-calendar line), Step
4 verify HARD RULE; `interview-prep-scan.md` → Step 2A, 2B, 2C.
