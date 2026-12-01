---
skill: wk-pr-review
date: 2026-12-01
type: pattern
severity: medium
verified-against-source: n/a
---

On a late re-review, the reviewer's own earlier suggestions are a frequent source of the newly introduced problems.

**What happened:** On the fourth pass of a prompt/rules PR, three of the new findings came straight from wording the
reviewer had proposed in the previous round: a retitled section that no longer fit the cards citing it, an eval keyword
the reviewer offered as an example that was as weak as the one it replaced, and a dedupe rule that dropped an escalation
nobody had considered. The author had applied each suggestion verbatim. Also, one fix commit both widened a rule and
rewrote the dependent text to the old narrow list, so every "fixed" item from that commit needed a cross-check against
its siblings in the same commit.

**Root cause:** Suggestions get verified when they are written, but only against the issue they fix, not against every
place that consumes the changed text.

**Suggested fix:** In the re-review step, mark each prior suggestion the author applied verbatim and grep every
consumer of the changed text (citations, cards, corpus assertions) for fit. When a regression traces back to the
reviewer's wording, say so in the comment ("my wording, sorry") instead of presenting it as an author mistake. Also,
when one commit changes both a rule and text that depends on it, diff the two against each other.
