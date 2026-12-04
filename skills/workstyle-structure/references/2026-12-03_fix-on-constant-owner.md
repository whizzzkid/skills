---
class: principle
---

# Fix a shared constant on the side that owns it

- **Rule** — When a value already exists as a constant on one side (another language, service, or config), fix it
  there or read it from there; never mirror it as a second constant in another language.
- **Why** — A session retrospective recorded that narrowing a cross-language fix to the side that already owned the
  source-of-truth constant beat mirroring it; a mirrored constant drifts with no test to catch it.
- **Where** — `SKILL.md` Rules → Structure → Avoid duplication, as a sub-bullet after the coincidental-similarity
  note.
