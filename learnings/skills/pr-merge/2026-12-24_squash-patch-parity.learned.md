---
skill: wk-pr-merge
date: 2026-12-24
type: pattern
severity: medium
verified-against-source: yes
---

Verify squash merges against their actual parent when the base advances.

**What happened**

The merged tree included a dependency update that landed after the tested branch had been pushed.

**Root cause**

The merge parent had advanced by a separate dependency-only commit. The two stable patch IDs matched.

**Suggested fix**

Check the changes between base revisions and compare the submitted and merged patches before attributing a tree difference to the merge.
