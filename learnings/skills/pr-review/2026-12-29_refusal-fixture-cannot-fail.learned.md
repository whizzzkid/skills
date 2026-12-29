---
skill: wk-pr-review
date: 2026-12-29
type: gap
severity: medium
verified-against-source: yes
---

New eval fixtures meant to prove "do not flag" rules could not fail the gate.

**What happened:** Refusal fixtures listed no forbidden patterns and relied on a finding cap; the gate metric read only
the forbidden list, so any output passed. The author's perfect refusal score was hollow for those fixtures.

**Root cause:** The scoring metric ignores the cap. A green eval claim was not probed with a deliberately wrong output.

**Suggested fix:** When a diff adds refusal or negative fixtures, feed bogus findings through the real matcher and gate
and require a failure before accepting any score claim.
