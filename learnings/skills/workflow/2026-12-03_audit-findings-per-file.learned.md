---
skill: wk-workflow
date: 2026-12-03
type: correction
severity: medium
verified-against-source: n/a
---

A migration batch copied a config verbatim and carried over a defect the earlier audit had already flagged for it.

**What happened:** During a config migration, each file was copied and scrubbed only for denylist hits. One file still
pointed its swap, backup and undo dirs at the old system's env var, which disappears at cutover. A verified per-file
audit report had flagged exactly this, but nobody checked that report during the batch.

**Root cause:** The audit's per-file findings were never turned into a checklist that each batch consulted. Copying a
file verbatim felt safe because it "preserves behavior", but it also preserves the defects the audit found.

**Suggested fix:** Before migrating each file, grep the audit or inventory report for its path and resolve every
finding (fix it, or defer with a reason) in the same commit. Add a repo-wide test that no managed file references the
old system's paths or env vars.
