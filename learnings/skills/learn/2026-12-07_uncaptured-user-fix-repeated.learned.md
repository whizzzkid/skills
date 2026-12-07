---
skill: wk-learn
date: 2026-12-07
type: correction
severity: high
verified-against-source: yes
---

A user's fix-it instruction in an earlier session was never captured, and the same environment failure recurred.

**What happened:** In an earlier session the user gave the exact remediation for a private-registry auth failure (a
scoped provisioning-doctor command). No learning file, skill, or memory recorded it. A grep this session found none. So
the agent chased a missing env var instead, and the user had to repeat the correction.

**Root cause:** The live-capture rule fires on "user correction", but the remediation was a plain instruction rather
than an explicit "you got X wrong", so it was not treated as capture-worthy.

**Suggested fix:** Make any user-supplied remediation command for an environment or tool failure a capture trigger,
even when it isn't phrased as a correction. Route it to the tool's skill so the next failure of that class loads it.
