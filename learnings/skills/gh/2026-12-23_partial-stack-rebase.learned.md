---
skill: wk-gh
date: 2026-12-23
type: pattern
severity: medium
verified-against-source: yes
---

Check the new parent before repeating a stack rebase.

A partial stack merge can rebase a child on the server. Inspect its new base and use git range-diff to compare patches against the earlier range. If all match, align the clean local branch with an expected-old-value guard and avoid another push.
