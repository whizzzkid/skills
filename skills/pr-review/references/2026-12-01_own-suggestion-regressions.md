---
class: principle
---

# Re-review your own applied suggestions as new code

- **Rule** — On re-review, mark every prior suggestion the author applied verbatim and review its text as unreviewed
  change: grep every consumer of the text it changed (citations, cross-references, fixtures, test or corpus
  assertions) for fit, and judge whether the replacement is stronger than what it replaced. A regression traced to
  the reviewer's wording is owned in the comment, never framed as the author's mistake.
- **Why** — A suggestion is verified when written, but only against the issue it fixes, never against every place
  that consumes the changed text. On a late re-review pass, several new findings came straight from wording the
  reviewer had proposed the round before: a retitled section that no longer fit the items citing it, a replacement
  example as weak as the one it replaced, and a dedupe rule that dropped an escalation. Presenting those as author
  mistakes misattributes them.
- **Where** — `SKILL.md` Phase 2 "Re-review" bullet; [`re-review-follow-up.md`](re-review-follow-up.md) "Verify each
  fixed reply" ("Your applied suggestions are new code").

## Not folded

- **One commit changes a rule and text that depends on it → diff the two** — `already-covered`:
  [`re-review-follow-up.md`](re-review-follow-up.md) "Fix-induced contradictions" and `SKILL.md` Phase 2 "Re-review"
  ("dependents for fix-made contradictions"), installed before the report. The report shows the cross-check ran and
  caught the narrowed dependent text, so the rule fired; no escalation.
