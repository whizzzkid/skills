---
class: principle
skill: wk-plan
date: 2026-12-03
---

# A one-off task gets a runbook, not new code

- **Rule:** Before planning a new command, script, or tests, establish how often the task runs. A task run once or
  twice, on machines the user controls, gets copy-paste steps with safety checks (back up → verify → delete). Plan
  automation only when the task repeats, runs unattended, or its manual steps are error-prone enough to warrant a test.
- **Why:** Asked to help retire an old setup on a second machine, the agent planned to extend an existing CLI
  subcommand with tests and docs; the user redirected to manual steps. Automation was chosen because a sibling command
  already existed, not because the task repeats. The simplest-viable gate listed unrequested mechanism, generality,
  and hardening, but no category made task frequency an explicit question, so "help me do X once" passed through as
  a feature.
- **Where:** `SKILL.md` → Step 2.5 (Simplest-Viable Scope Gate), frequency probe; Step 4 probe checklist.
