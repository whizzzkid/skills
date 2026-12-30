---
skill: wk-adversarial-review
date: 2026-12-30
type: surprise
severity: medium
verified-against-source: yes
---

A second-opinion review tool can be on `PATH` and still be unable to run.

**What happened:** The presence probe found `codex`; `codex review --base <ref>` exited 1 with `model_not_found`
because the configured model was not available to the signed-in account.

**Root cause:** The sweep treats presence on `PATH` as availability and does not say what to record when the run fails.

**Suggested fix:** On a tool-side failure, record the second opinion as not run (with the error) in the verdict record
and the hand-off; never count it as a clean run.
