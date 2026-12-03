---
skill: wk-plan
date: 2026-12-03
type: correction
severity: low
verified-against-source: n/a
---

A one-time migration step should be a runbook, not a new command.

**What happened:** The user asked for help retiring old dotfiles setups on a second machine. The agent planned to extend
a CLI subcommand to automate it, with tests and docs. The user redirected: it is a one-time task, so simple manual
steps are enough.

**Root cause:** The simplest-viable scope gate wasn't applied to "help me do X on another machine". Automation was
picked because a sibling command already existed, not because the task repeats.

**Suggested fix:** In the scope gate, ask how often a task will run. A task that runs once or twice, on machines the
user controls, gets copy-paste steps with safety checks (back up, verify, then delete), not new code. Automate only when
it repeats, runs unattended, or the manual steps are error-prone enough that a test is worth it.
