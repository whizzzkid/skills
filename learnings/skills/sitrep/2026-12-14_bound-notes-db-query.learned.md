---
skill: wk-sitrep
date: 2026-12-14
type: gap
severity: low
verified-against-source: n/a
---

An unbounded meeting-notes database query in the main context dumped about 50 rows with full attendee lists.

**What happened:** The notes-connector subagent had no connector, so the orchestrator replayed the query in main with a single "created on or after the closed day" filter. The result returned the 50-row cap, each row carrying a long attendee array, and flooded the context although only the first three rows fell inside the window.

**Root cause:** The replay recipe says to run blocked or toolless queries narrowly, but gives no bound for the notes-database query; a lower date bound without an upper bound or a title filter matches every later note up to the row cap.

**Suggested fix:** When replaying the notes-database query in main, give both a start and end date (a date range, not a single on-or-after bound) and, where the meetings are known, a title filter; read only the pages for meetings inside the window.
