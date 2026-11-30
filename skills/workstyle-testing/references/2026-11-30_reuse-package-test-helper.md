---
class: principle
---

- **Rule** — Before adding a fixture, temp-dir, or other input-building test helper, grep the sibling test files for a
  helper that builds the same kind of input; reuse or extend it, never fork a parallel one. A helper doc comment that
  says "not X" is a constraint the new code must honor.
- **Why** — Fixing a cleanup race, an agent wrote a new temp-dir helper on the OS default temp location. The package
  already had a helper that deliberately avoided it: on CI that location resolves to a path the code under test
  refuses. The fix was green locally, where the default temp location differs, and a review bot caught it after push.
  The constraint lived only in the existing helper's doc comment.
- **Where** — `SKILL.md` Rules: "Reuse the package's test helper before writing one".
- **Escalation** — The general form already existed as `wk-workstyle-structure`'s HARD RULE item 2 (reuse an existing
  helper the way callers do), installed before this report. This repeat is a re-violation, so that item moved one rung
  (baseline → `**Important:**`) and now names test helpers explicitly. Classified `partial`: the test-package search
  step and the doc-comment constraint clause were missing from both skills.
