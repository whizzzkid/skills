---
skill: wk-workflow
date: 2026-12-23
type: correction
severity: medium
verified-against-source: n/a
---

Long foreground test runs with no visible output were interrupted by the user twice.

**What happened:** One run was stopped after more than a minute and another after more than three. Output was piped
through a filter that prints only at the end, so a working run looked stuck. The first run had also started fix work
while the user's go-ahead was still pending.

**Root cause:** Slow gates were chained in one foreground call, with no message saying what was running or for how long.

**Suggested fix:**
- Run any gate expected to take over a minute in the background, one gate per task, and say what is running.
- Write output to a log that can be read during the run.
- When the user has set an approval as a precondition, stop at it and say what is awaited before starting later steps.
