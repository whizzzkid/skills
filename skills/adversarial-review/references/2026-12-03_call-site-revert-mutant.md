---
class: principle
---

# Revert the call site as a mutant

- **Rule** — Among Step 5's mutations, revert each new call site to its old path. A green run under that mutant means
  the new tests exercise the helper but not the wiring that makes production reach it.
- **Why** — A session retrospective found unit-level mutants (flipped conditionals, hardcoded returns) all killed
  while a call-site revert survived, so the change's tests never proved the caller used the new code.
- **Where** — `SKILL.md` Step 5, the mutation-test bullet. Authoring-side counterpart: `wk-workstyle-testing`.
