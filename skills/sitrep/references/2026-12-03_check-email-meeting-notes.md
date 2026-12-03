---
class: principle
source: learnings/skills/sitrep/2026-12-03_check-email-meeting-notes.learned.md
date: 2026-12-03
skill: wk-sitrep
---

# Meeting notes come from mail too

- **Rule:** In `start` and `end`, the Gmail agent returns every auto-generated meeting-notes mail in the window
  (notes-bot sender, subject naming the meeting) with its body read: decisions and the user's action items per
  meeting. An empty notes database is inconclusive until that mail is checked; never link a notes mail unread.
- **Why:** The end-of-day gather looked for meeting outcomes only in the notes database and found none. The notes mail
  for those meetings was already in the inbox, and the first pass linked one without reading it. The user had to point
  it out; two of the user's action items were missing from the snapshot. The calendar/notes brief named one source,
  and the mail brief asked only for replies.
- **Classification:** `principle`, `partial` — Stage 2 named only the notes database for meeting outcomes.
- **Where:** `SKILL.md` → `start` Stage 2 (Gmail sub-bullet) and `end` Stage 2 Gmail line;
  [`yesterday-synthesis.md`](yesterday-synthesis.md) → Calendar and meeting notes; README.
