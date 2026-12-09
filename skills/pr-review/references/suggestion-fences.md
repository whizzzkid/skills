---
class: principle
---

# Suggestion fences (Phase 4)

Relocated from `SKILL.md` Phase 4 to hold the body under its size ceiling. The "prefer suggestion fences for concrete
diff-line replacements" rule stays inline; this file carries the fence mechanics.

- Exact whitespace (verify with `cat -A`).
- One fence = one contiguous range; split non-adjacent fixes.
- Fence lines replace exactly `start_line..line` — a context line goes inside the range or out of the fence (else it
  duplicates).
- Lines outside diff → anchor a nearby diff line, plain example, note manual apply.
