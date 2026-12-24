---
skill: wk-pr-merge
date: 2026-12-24
type: gap
severity: medium
verified-against-source: yes
---

Read the auto-merge state before saying a PR will wait for a decision

**What happened:** The agent told the user it would not merge until they chose, but auto-squash was already enabled on
the PR. It merged seconds after the bot approved, before the dependency audit had finished.

**Root cause:** The status query left out `autoMergeRequest`, so the armed merge was invisible. The PR timeline showed
an `AutoSquashEnabledEvent` afterwards.

**Suggested fix:** Add `autoMergeRequest` to the Step 1 query and to every pre-merge status report. If it is set while
a gate is still open, tell the user at once and offer to disable it. For an unexplained merge, query the auto-merge
timeline events before naming who merged it.
