---
class: principle
skill: wk-sitrep
date: 2026-12-03
---

# Post-commit patches reuse the Stage 4 generator; the render gate checks attribute values

- **Rule (generator):** Every span written after the first render — Stage 7 write-back, done auto-action lines, any
  in-place patch — comes from the same Stage 4 generator with named fields, never a second ad-hoc helper.
- **Rule (gate):** Stage 5 asserts every `.st-cb` `data-done` is exactly `true` or `false`, beside the geometry,
  containment, checkbox and entity clauses.
- **Why:** A throwaway patch helper with positional parameters, called in a different order than it was defined,
  wrote item text into `data-done`. The page still parsed and every structural clause passed; only an attribute-value
  assertion caught it. A second generator is a second copy of the markup contract that drifts silently.
- **Where:** `SKILL.md` Stage 4 "Generate spans" bullet and Stage 5 "Checkboxes" clause;
  [`needs-attention.md`](needs-attention.md) § Stage 7 write-back step 2.
