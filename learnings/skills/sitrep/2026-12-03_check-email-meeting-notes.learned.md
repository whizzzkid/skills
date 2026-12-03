---
skill: wk-sitrep
date: 2026-12-03
type: gap
severity: medium
verified-against-source: n/a
---

Meeting notes live in the user's mail as automated notes messages, not only in the notes database; always search mail.

**What happened:** The end-of-day gather looked for meeting decisions and action items only in the notes database and found nothing for that day's meetings. The notes-generator messages for those meetings were already in the user's inbox, and the first pass only linked one without reading it. The user had to point this out, and two action items for the user were missed in the snapshot.

**Root cause:** The calendar/notes agent brief named only the notes database as the source for meeting outcomes; the mail agent was told to look for replies, not meeting notes.

**Suggested fix:** In both start and end flows, for every meeting on the day's calendar, search mail for the auto-generated notes message (sender is the meeting-notes bot, subject starts with "Notes:" plus the meeting title) and read its body. Pull decisions and per-person actions from it. Treat "no notes in the notes database" as inconclusive until mail is checked, and never link a notes mail without reading it.
