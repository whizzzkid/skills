---
skill: wk-adversarial-review
date: 2026-12-23
type: gap
severity: low
verified-against-source: yes
---

A small rewrite that replaces a reviewed design still needs its own quick review.

**What happened:** After an oversized design was replaced with a short one, a bot reviewer found three issues in the
new code: a keyword splat that hid a required argument from the type signature, a previously posted comment left in
place when the feature is switched off, and wording that partly repeats existing messages.

**Root cause:** The earlier review covered code that no longer existed, and the smaller diff was assumed to be safe.

**Suggested fix:**
- Treat a replacement design as a new change and review it once before pushing.
- For anything that posts and later updates a message, check what happens to the old message when posting is skipped.
- Flag a keyword splat that forwards to a method with required keywords; name the keywords instead.
- Allow a valid finding to be declined with its cost stated, when the fix would add more than the risk justifies.
