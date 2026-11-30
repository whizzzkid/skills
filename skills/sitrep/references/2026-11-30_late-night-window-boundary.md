---
class: principle
skill: wk-sitrep
date: 2026-11-30
severity: medium
---

# Late-night spill belongs to the working day it ends

**Rule** — Convert every evidence stamp to the user's timezone, then attribute user-authored evidence stamped after a
day's window end but before 04:00 local the next day (and before that day's `start`) to the earlier working day. List
it labelled `late, after midnight` with its local timestamp and record the reclassification in Meta, plus the closed
day's snapshot during a rollover. Never move evidence another author made.

**Why** — A merge-and-transition batch ran minutes after local midnight (still the prior evening in the tracker's own
zone). Strict half-open midnight bounds filed it under a weekend gap day, so the closed day's evidence read nearly empty
while its page still listed those merges as pending.

**Where** — `SKILL.md` start Stage 0.5; `references/yesterday-synthesis.md` Evidence window;
`references/missed-end-rollover.md` Shared gather; sibling `README.md` Yesterday synthesis.

**Adjusted from the suggestion** — the report scoped the move to gap-day windows only; the same split hits a
non-rollover `start` whose previous-workday window ends at midnight, so the rule lives in the shared Yesterday window
and is bounded by a fixed cutoff and the next `start` instead of "a few hours". The reported "corrections line" does
not exist in the snapshot template; the note goes in Meta and the snapshot instead.
