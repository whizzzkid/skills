---
class: principle
---

# Sample a pattern-based transform before judging its effect claim

**Rule** — a PR claim that a default path masks, scrubs, or normalizes a class of values is judged by driving a
randomized sample of that class through the base and head transform and reporting the hit rate, never by one
hand-picked value.

**Why** — pattern-based transforms act on value shape, so only part of a value class matches. One sample that passes
unchanged (or gets mangled) characterizes neither the claim nor its impact; the sampled rate separates "leaks" from
"partially mangles" (a data-quality effect, not an exposure).

**Where** — `SKILL.md` → Phase 1 → Config/frontmatter/policy data bullet (sub-bullet).
