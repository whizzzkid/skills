---
skill: wk-pr-merge
date: 2026-12-31
type: gap
severity: medium
verified-against-source: yes
---

`gh pr merge` refuses a native stack member; `gh stack merge <pr> --yes --squash` works.

**What happened:** The plain merge call returned a GraphQL error because the PR belonged to a stack. The stack command merged up to that PR. Each squash then left the next layer conflicting with the default branch.

**Root cause:** Stack membership locks merging to the stack command, and squashing a lower layer removes the shared history the next layer needs for a clean merge.

**Suggested fix:** Pick the merge command from stack membership, and plan one base merge per remaining layer. Keep the upper side of a conflict only for files where the base equals the old lower layer byte for byte.
