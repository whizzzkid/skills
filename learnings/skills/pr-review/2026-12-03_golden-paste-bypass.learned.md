---
skill: wk-pr-review
date: 2026-12-03
type: pattern
severity: medium
verified-against-source: yes
---

A "no -update flag" golden test can still be bypassed when its failure message prints a pasteable "got" block.

**What happened:** A PR said a version constant could not drift from a struct shape because its golden had no `-update` flag. A mutation run found two bypasses. Pasting the printed "got" text into the golden passed with no bump. Editing only the golden's version line passed too. The PR head also moved twice during the adversarial dispatch, so every comment had to be re-anchored.

**Root cause:** A test that compares the golden to the code only shows the two agree. It cannot show that a bump happened. Reviewers who read "no update flag" as a guarantee do not test what the failure message tells you to do.

**Suggested fix:** For any golden or snapshot guard, mutate the input and then follow the failure message's own instructions literally. If the test then passes, report it. Re-query the head after a long subagent dispatch, before you build the payload.
