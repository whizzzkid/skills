---
skill: wk-pr-review
date: 2026-12-11
type: pattern
severity: low
verified-against-source: yes
---

A "the default path masks/scrubs X" claim on a policy-config diff needs a sampled base-vs-head run, not one example.

**What happened:** A de-identification contract PR claimed unlisted keys "reach the safe destination masked". One
hand-picked hex SHA passed the base scrubber unchanged; a large randomized sample showed only a minority were mangled
(digit-run patterns), so the claim was partially true and the real impact was data quality, not leak.

**Root cause:** Pattern-based scrubbers act on value shape; a single sample cannot characterize the hit rate.

**Suggested fix:** In the "judge config by its consumer" rule, add: when a claim is about a pattern-based
transform's effect on a value class, drive a randomized sample through base and head and report the rate.
