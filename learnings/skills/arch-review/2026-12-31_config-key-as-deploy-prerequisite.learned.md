---
skill: wk-arch-review
date: 2026-12-31
type: surprise
severity: high
verified-against-source: no
---

A feature flag that is off does not make new required config inert: a missing secret can fail the deploy itself.

**What happened:** A flag-gated design listed its secret as a prerequisite for turning the flag on. The repo's own docs say an unset secret-backed key aborts the secrets sync, so no pod starts.

**Root cause:** (unverified — taken from the repo's docs, not reproduced) The secrets sync resolves every declared key at deploy time, before any flag is read.

**Suggested fix:** Split prerequisites into "before merge" and "before flag on", and trace each new config key to when it is resolved, not to where it is used.

**Also:** For designs that match two at-least-once event streams, probe "re-request" events (a label re-added to an already-processed item) and "event not recorded yet" separately. Both slipped past earlier reviews that covered each state on its own.
