---
skill: wk-pr-merge
date: 2026-12-23
type: pattern
severity: medium
verified-against-source: yes
---

Preserve tested content across partial stack merges.

A squash can leave the open child conflicted even though its history already contains the parent. Check the parent trees for equality and verify the reconciled child tree matches the pre-merge tree. A successful automatic merge alone can duplicate documentation. Confirm the next checkout is ready before removing the merged checkout.
