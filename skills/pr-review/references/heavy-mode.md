---
class: principle
---

# Heavy-mode steps (Review Modes)

Relocated from `SKILL.md` Review Modes to hold the body under its size ceiling. The confirm-before-heavy rule,
the step names, and the **Local only** rule stay inline; this file carries each step's full checklist. Run every step
after the user confirms heavy.

- **Run the change:** launch via the `run` skill or the documented dev server, in the repo's documented container;
  UI diff → drive every changed view with Playwright (snapshot, console errors, broken interactions); CLI/API →
  exercise every claimed behavior end to end.
- **Every local gate:** full test suite, linters, type-checker, coverage of changed lines, mutation testing of
  changed logic, security scanners the repo already configures.
- **Path matrix:** happy/sad/edge row per changed behavior, each PASS/FAIL with the command; unrunnable rows listed
  with the reason.

**Where** — `SKILL.md` → Review Modes → `heavy`.
