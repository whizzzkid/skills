---
skill: wk-pr-review
date: 2026-12-29
type: pattern
severity: medium
verified-against-source: yes
---

A clean merge with a sibling PR does not prove the pair works; build and test the merged tree.

**What happened:** The author said a sibling change would need a small rebase because both touched the same lines.
The merge was textually clean, but the merged tree failed generated-document tests: one side added an entry holding
a default that the other side changed. Separately, running the suite from a scratch checkout under the system temp
directory failed unrelated tests, because a path guard rejects working directories there.

**Root cause:** Overlap claims were checked by merge output alone; scratch location was not specified.

**Suggested fix:** When a PR names a sibling or stacked change, export `git merge-tree --write-tree` output, run code
generation and the tests on it. Put scratch checkouts outside the system temp directory.
