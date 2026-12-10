---
class: principle
skill: wk-sitrep
date: 2026-12-10
---

# A blocked call is a query gap to replay, not the end of a domain

- **Rule:** A gathering agent whose call is rejected by a hook, gateway, or rate limit records `{tool, query, error}`
  in `blocked_calls` and runs every remaining query in its brief. The orchestrator re-runs each blocked query in main,
  narrow and field-limited, before compiling; a still-failing call (e.g. 429) leaves its items tagged
  "not reverified" with the connector named in Meta. Briefs bound every listing (field-limited, capped), so one
  rejected call loses little.
- **Why:** In a rollover run, several gathering agents had a few calls rejected by a fail-closed tool-gateway hook
  ("Failed to contact ... API") and stopped early, leaving a query gap. Neither `tool_unavailable` (the tools existed)
  nor truncation (the return was well-formed) described it, so no installed rule caught it. One narrow replay in main
  filled the gap in under a minute.
- **Already covered:** The report's other gap — an agent reporting a connector as not registered while main had it
  deferred — is the existing PROBE TOOLS FIRST + exact-name brief + `tool_unavailable` → replay-in-main rule. It fired
  correctly in the same run (main replay recovered the domain), so no escalation. Labelling a still-failing call
  "not reverified" is the installed gap-label rule, applied here to the replay outcome.
- **Unverified:** Root cause (gateway hook failing closed under parallel load) is inferred from the symptom; the rule
  holds regardless of cause.
- **Where:** `SKILL.md` → `start` Stage 2 Block handling; `references/subagent-contract.md` → contract block
  (BLOCKED CALL clause) and Orchestrator: dispatch (bound queries; replay blocked calls).
