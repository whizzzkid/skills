---
class: principle
skill: wk-plan
date: 2026-12-04
---

# An overlapping open PR is a scope question, asked before design

- **Rule:** When research finds an open PR touching the same tables, schema, or hot path as the requested change, ask
  one `[HUMAN-IN-LOOP]` question before any design fan-out: absorb it (take it over via `wk-pr-takeover`), stack on
  it, or stay independent. A stalled PR (draft, no recent activity) is offered for absorption first.
- **Why:** Research surfaced a stalled draft PR adding a data table that overlapped the requested feature. The design
  pass was framed to stay independent of it; mid-research the user redirected scope to take that PR over, so the
  design stages were rewritten and the run restarted. Research already listed open PRs on the same files, and the
  duplication probe said "stack and extend" for a parallel spec, but no rule turned an overlapping PR into a scope
  decision, and the probe ran at drafting time, after design work had started. The answer changes the data model, so
  it must come before design.
- **Where:** `SKILL.md` → Step 1 item 4; Step 3 duplication probe defers to the Step 1 answer; Step 4 probe checklist.

## Not folded

- **Separate understand-phase readers from design prompts so research is reusable after a scope redirect.** Narrow to
  how one multi-agent design run was scripted; asking the scope question first removes the restart that made reuse
  matter.
