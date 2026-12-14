---
class: principle
date: 2026-12-14
severity: low
---

# Live capture escalated to HIGHER-PRIORITY (rung 6)

- **Rule:** A refused or 4xx API call that changes the next command is a live
  learning-capture trigger, even when a referenced skill already documents the
  fallback. The `non-obvious` qualifier on the tool-failure trigger is dropped.
- **Why:** A merge flow switched commands after a refused stack retarget and
  captured nothing until the retro, while two self-caught design errors in the
  same session were captured live. The documented fallback made the workaround
  feel routine, so the `non-obvious workaround` clause read as not met.
- **Escalation:** The rule sat at HIGH-PRIORITY (rung 5) since 2026-11-23 and
  was re-violated for this trigger class; raised one rung to HIGHER-PRIORITY.
- **Where:** `SKILL.md` → Mandatory Activation → *HARD RULE — live learning
  capture*.
