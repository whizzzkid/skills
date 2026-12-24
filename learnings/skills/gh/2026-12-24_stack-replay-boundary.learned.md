---
skill: wk-gh
date: 2026-12-24
type: gap
severity: high
verified-against-source: yes
---

Check the stack base against the actual fork point before replaying commits.

**What happened**

A stack rebase tried to replay merged pull requests before the only open layer.

**Root cause**

The imported stack base preceded the merge base of the active branch and its remote trunk. The todo list included commits already on the trunk.

**Suggested fix**

Compare the replay range with the active branch’s unique commits. Abort on extra commits and rebase the remaining layer from its verified fork point.
