---
class: principle
date: 2026-12-14
---

# Recapture framework objects under deployed settings

- **Rule:** Before trusting a captured framework object as the fixture shape,
  diff the env vars and settings that toggle integrations between the capture
  environment and each deployed environment; any difference → recapture under
  the deployed value.
- **Why:** The session retro that produced the captured-shape rule also named
  deployed env vars as a shape source. A capture from a local stack with an
  integration disabled reproduces the hand-built-fixture failure one level up.
- **Status:** `partial` — the 2026-12-11 fold covered capture and the real
  framework path, not the deployed-config diff.
- **Where:** `SKILL.md` → Rules → *Build fixtures for framework-produced
  objects from the real framework*.
