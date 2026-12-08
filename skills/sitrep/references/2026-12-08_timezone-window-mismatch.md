---
class: principle
skill: wk-sitrep
date: 2026-12-08
severity: medium
---

# Resolve the user's zone once; every date and bound derives from it

**Rule** — In Step 0, resolve one user zone in main: the primary calendar's zone (IANA field when the connector exposes
one, else the offset on a timed primary-calendar event) wins over the shell zone; no calendar → shell zone, flagged
"zone unverified" in Meta. Compute `$TODAY`, snapshot paths, every epoch bound and the 04:00 late-spill cutoff from it;
state zone + offset in Meta and every agent brief. Agents convert stamps into it and never re-derive a window.
Mail-header offsets belong to the sender and are never evidence of the user's zone.

**Why** — The shell clock, the calendar and mail headers each reported a different offset. The skill said "the user's
timezone" and `TZ=<zone>` but never said where the zone comes from, so bounds came from the shell while agents each
re-derived windows from a different source, and one filed pre-midnight evidence as `late, after midnight`.

**Verified against source** — The calendar connector's calendar listing exposes no zone field and all-day events carry
no offset; timed events render with one. So the recipe falls back to an offset → POSIX zone string
(`<-0700>+7:00`, sign inverted), checked to yield the same epoch as the IANA name for the same date.

**Where** — `SKILL.md` Step 0; `references/bootstrap.md` → Resolve the user's timezone;
`references/subagent-contract.md` → Orchestrator: dispatch; `references/missed-end-rollover.md` → Shared gather;
`references/yesterday-synthesis.md` → Evidence window.
