---
class: principle
---

# Mutate the call site, not only the unit

- **Rule** — When a change adds or alters a helper and gives it its own spec, also revert the helper's caller to its
  old path and re-run the caller's tests. A still-green caller suite means nothing tests that the caller uses the
  helper; add a caller-level test that fails under that revert.
- **Why** — A session retrospective recorded that mutating only the new specs left the wiring unproven; reverting
  the call site was the mutation that showed whether any test depended on the caller reaching the new code.
- **Where** — `SKILL.md` Rules, after the run-red regression-test bullet; mirrored as a mutant kind in
  `wk-adversarial-review` Step 5.
