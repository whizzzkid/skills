---
class: principle
---

# Resolve each migrated file's audit findings in its commit

**Rule** — when a batch copies or migrates files that a prior audit or inventory covered, grep that report for each
file's path before moving it and resolve every finding (fix, or defer with a reason) in the same commit. Back the
cutover with a repo-wide negative test: no managed file references the retired system's paths or env vars.

**Why** — a migration copied each file verbatim and scrubbed only denylist hits. One file kept pointing its state
directories at an env var the old system owned, which vanishes at cutover. The audit had flagged exactly that, but its
per-file findings were never turned into a checklist the batch consulted. "Verbatim preserves behavior" also preserves
known defects.

**Where** — `SKILL.md` Phase 2 edit-scope pre-flights list (cue) → `references/edit-scope-preflights.md`
(full rule).

**Not changed** — no new standalone Phase 2 bullet: the body sits at its size ceiling, and the pre-flight list is the
existing home for "enumerate every affected site before editing".
