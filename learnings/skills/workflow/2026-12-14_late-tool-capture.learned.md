---
skill: wk-workflow
date: 2026-12-14
type: gap
severity: low
verified-against-source: n/a
---

A tool failure that needed a workaround was first captured at retro time, not live.

**What happened:** A merge flow hit a refused API call on a stacked PR and switched to a different stack command. The
workaround worked, but no learning was written until the session retro. Two other self-caught design errors in the same
session were captured live.

**Root cause:** The live-capture trigger fired for design corrections, but not for an API refusal that was solved
inside a skill's edge-case path.

**Suggested fix:** Treat any refused or 4xx API response that leads to a changed command as a live-capture trigger,
even when a referenced skill already covers the fallback.
