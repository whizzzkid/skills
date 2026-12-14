---
class: principle
skill: wk-sitrep
date: 2026-12-14
---

# A main-context replay is narrow only when every query is bounded on both ends

- **Rule:** Every query the orchestrator replays in main — a `blocked_calls` entry or a whole `tool_unavailable`
  domain — carries a closed date range (start and end, never a lone on-or-after bound), plus a title or subject filter
  when the target items are known, and reads only the rows inside the window.
- **Why:** A notes-connector agent came back toolless, so main replayed its notes-database query with a single
  "created on or after the closed day" filter. A lower bound alone matches every later row up to the connector's cap:
  50 rows, each with a full attendee array, flooded the main context although only three fell in the window.
- **Classification:** `principle`, `partial` — the installed "narrow and field-limited" clause (shipped 2026-12-10)
  covered only `blocked_calls` replays and never defined narrow for a date filter, so this is a missing rule, not a
  failed one; no escalation.
- **Where:** `SKILL.md` → `start` Stage 2 Block handling; `references/subagent-contract.md` → Orchestrator: dispatch
  (Narrow = bounded on both ends).
