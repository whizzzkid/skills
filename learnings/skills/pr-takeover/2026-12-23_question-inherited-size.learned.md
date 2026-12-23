---
skill: wk-pr-takeover
date: 2026-12-23
type: correction
severity: high
verified-against-source: n/a
---

Takeover adopted the inherited design as the baseline without checking it against the original request.

**What happened:** The inherited PR was about ten times larger than the request needed. Takeover planned only the
remaining work (review findings, tests), so all later effort went into repairing code that was then deleted.

**Root cause:** Step 4 looks for patterns, TODOs and test gaps, and Step 6 plans what is left. Both assume the existing
code should stay. No step asks whether it should.

**Suggested fix:**
- Step 4: read the original request, then record a keep, shrink or replace decision for the inherited design, with the
  line count and an estimate of the smallest version.
- Shrink or replace: show the user both sizes and get a decision before Step 6.
- Let the >30% scope rule exempt a net deletion, so that simplifying does not force stack mode.
