---
class: principle
---

**Rule** — A write that cites an identifier another call returns (new PR/issue number, comment id, run id) goes in a
later tool call than the producing call. Never send it in the same parallel batch or a backgrounded chain; read the
value from the producer's stdout, then compose the body.

**Why** — An agent opened a replacement PR and closed the old one in one parallel batch. The close comment named a
"superseded by" number guessed from the last PR number seen; the create returned the next number up, because an
intervening number was already taken. PRs and issues draw from one per-repo number sequence, so extrapolation is never
safe. The link pointed at the wrong item.

**Where** — `SKILL.md` → Step 3: Canonical surface for GitHub writes → "A write that cites a returned identifier waits
for the call that returns it." Companion: `wk-pr` Hard Rule 4 (escalated in the same fold).
