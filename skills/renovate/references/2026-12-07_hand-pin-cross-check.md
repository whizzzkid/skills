---
class: one-off
---

**Scenario** — Bumps were hand-pinned into a lockfile because a private-source credential was unobtainable. Later in
the session a real resolve became possible.

**Symptom** — None; this is a practice that worked. A diff of the hand-edited lockfile against a later real resolve's
printed output (`bundle lock --print`, which writes nothing) matched exactly, which proved the hand edits correct.

**Fix** — When a credential becomes reachable after a hand-pin, re-resolve without writing and diff the output against
the committed lockfile. Any difference → take the resolved lines and rerun the local gates that were reported
unverified.

**Why not promoted** — One field observation. The exact resolve form is not settled: a bare `--print` on an unchanged
lockfile skips the index fetch (see `wk-cloudsmith`'s probe rule), and a scoped `--update` can overshoot the advertised
pins. Promote to the hand-pin bullets in `SKILL.md` Step 3 once a verified command form exists.
