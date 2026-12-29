---
skill: wk-adversarial-review
date: 2026-12-29
type: surprise
severity: medium
verified-against-source: yes
---

A blanket rescue in the code under test turned a crashing mutant into a false survivor.

**What happened:** A "force the guard true" mutant survived a negative assertion. The mutated branch raised on a nil
value before reaching the asserted call, and the method's catch-all rescue swallowed it, so "not called" still passed.
A non-crashing version of the same mutant was killed.

**Root cause:** Step 5 mutation testing does not say to check that a mutant runs to completion.

**Suggested fix:** When the code under test rescues broadly, confirm a surviving mutant did not raise (check the
rescue's log output) before reporting a test gap; make the mutant nil-safe and rerun.
