---
skill: wk-gh
date: 2026-12-04
type: surprise
severity: medium
verified-against-source: no
---

`gh run watch --exit-status` can exit non-zero for a run that is still in progress.

**What happened:** Seconds after a push, `gh run watch "$id" --exit-status` (stderr discarded) returned 1. The run was still in progress, no job had failed and `--log-failed` was empty. Watching the same run id again returned 0 once the run finished green.

**Root cause:** (unverified — inferred from symptom) A transient API or startup error during the watch, made invisible by the discarded stderr.

**Suggested fix:** When `gh run watch` exits non-zero, check `gh run view <id> --json status,conclusion` before treating it as a CI failure. Re-watch the run if its status is not `completed`. Look up the run by the pushed SHA (`--commit <sha>`) so the id belongs to the right run.
