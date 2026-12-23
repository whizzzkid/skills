---
skill: wk-workflow
date: 2026-12-23
type: correction
severity: medium
verified-against-source: n/a
---

The agent stopped to ask about a fix that the user's instruction and the workflow already covered.

**What happened:** With an active instruction to resolve PR comments, the agent diagnosed a stale description and a
wrong sentence, then asked for permission instead of fixing them. The user replied that it should have been fixed.

**Root cause:** Editing inherited description text was treated as a decision for the user, although the sync rule
already requires it and the edit is recoverable.

**Suggested fix:**
- Under an active "resolve comments" instruction, make in-scope corrections, push, and report them. Ask only when the
  fix changes the design, grows the PR well past its size, or cannot be undone.
- Report that a review gate's input changed, so the user can object.
