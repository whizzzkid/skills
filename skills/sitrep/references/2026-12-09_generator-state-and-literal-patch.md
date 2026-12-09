---
class: principle
skill: wk-sitrep
date: 2026-12-09
severity: medium
---

# jq generator state, literal patches, zsh row loops, carried times across a zone change

**Rule** — In the span generator, advance state with `.n += 1 | . as $s`, never `(.n += 1) as $s`. Swap literal text
with `split($old) | join($new)` after asserting the target occurs, never `sub`/`gsub`. Split shell rows with
`while read -r a b`, never zsh `set -- $r`. When the resolved zone differs from the prior page's, convert every
carried clock time and relabel the zone in section headers.

**Why** — Reproduced (jq 1.8.2, zsh 5.9): the `as` form gave three spans `t:1`; `sub("f(x"; …)` failed with
`Regex failure: end pattern with unmatched parenthesis`, while `split|join` swapped it literally; `set -- $r` on
`"a b"` set one positional. The zone rule (Step 0, installed the day before) covers bounds but not text carried
from a page written in another zone, so a carried meeting time stayed an hour off.

**Classification** — jq traps and zone carry: `partial` (no rule covered them). zsh `set -- $r`: re-violation of the
`wk-workstyle-shell` word-splitting trap, which already names `set -- $p`. That trap is escalated one rung there;
sitrep only points at it.

**Rejected** — "build the page from a JSON spec and regenerate on write-back". It conflicts with the installed Stage 4
rule (mostly carry-over → transform the prior page in place, keyed by `data-t`). The installed rule wins.

**Where** — `SKILL.md` Step 0 zone bullet and Stage 4 *Generate spans* → *jq traps*;
[`rendering-contract.md`](rendering-contract.md#patching-an-existing-page) → jq generator traps;
[`bootstrap.md`](bootstrap.md) → Carried times follow the zone.
