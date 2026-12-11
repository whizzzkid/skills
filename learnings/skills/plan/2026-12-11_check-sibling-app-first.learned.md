---
skill: wk-plan
date: 2026-12-11
type: correction
severity: medium
verified-against-source: n/a
---

Before proposing new infrastructure, look for a sibling app owned by the same team that already solved it.

**What happened:** The plan proposed a Redis/Sidekiq queue, then an in-Puma job plugin. The user pointed to a same-team app already running a DB-backed job queue in a separate worker pod on the same deploy chart, which changed the design (worker pod, migration-created schedules, an error filter) and made a provisioning request unnecessary.

**Root cause:** Prior-art research covered the platform's paved road but not sibling repos owned by the same team.

**Suggested fix:** In Step 1 prior-art research, search the owning team's other repos for the same capability (job runner, scheduler, auth) and align with them before drafting infra options or filing provisioning requests.
