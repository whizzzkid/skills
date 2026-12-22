---
class: principle
skill: wk-pr
date: 2026-06-23
---

**Rule**

Before merge, verify the CI run for the *current* HEAD SHA has completed
and is green. A green result against an earlier HEAD does not satisfy the gate;
each push that lands new commits starts a fresh CI run that must finish first.
Do not wait for that build before marking ready.

**Why**

Merging while the fresh CI run is still `running` races verification — the
prior run only covered the older commits. "Each commit = each CI run must
complete."

**Where**

Step 5 (Mark Ready), as a HARD RULE before merge.
