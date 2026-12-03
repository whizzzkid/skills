---
skill: wk-sitrep
date: 2026-12-03
type: correction
severity: medium
verified-against-source: yes
---

An ad-hoc span-builder used for the Stage 7 write-back was called with positional args in the wrong order, putting item text into the `data-done` attribute.

**What happened:** The post-commit patch (draft write-back and done auto-action line) used a one-off helper whose signature differed from the call sites. The page still parsed, and the geometry/containment/entity checks passed; only an extra attribute-value assertion (`data-done` must be `true` or `false`) exposed it.

**Root cause:** The write-back recipe has no canonical generator for patch-time spans, so a throwaway helper with positional parameters was written; the existing render gate does not assert attribute values.

**Suggested fix:** Have the render gate assert every `.st-cb` `data-done` is exactly `true` or `false`, and have the write-back reuse the Stage 4 generator (keyword args) instead of a second helper.
