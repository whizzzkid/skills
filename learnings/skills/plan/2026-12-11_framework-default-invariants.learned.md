---
skill: wk-plan
date: 2026-12-11
type: correction
severity: medium
verified-against-source: yes
---

Recommending a "simpler" framework config flip over a user-chosen mechanism without reading what the default protects.

**What happened:** The simplest-viable gate swapped a user-chosen scheduled cleanup task for a one-line config change that
turns off a job queue's retention of finished records. Adversarial review then showed, from the gem source and its
README, that the retained records back the queue's recurring-task dedup across concurrent schedulers. The PR had to be
reworked back to the original design.

**Root cause:** The plan checked only who *reads* the retained data (no admin UI), not which framework invariants
depend on it. A library default that keeps data is often load-bearing for the library itself.

**Suggested fix:** In Step 2.5, before proposing to flip a library default (especially one that keeps or discards
data), grep the library's README and source for the setting's name and list every internal dependency. Present any
dependency in the recommendation, or keep the user's chosen design.
