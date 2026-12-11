---
class: principle
---

# Same-team prior art before new infrastructure

**Rule** — the prior-art research agent searches the owning team's other repos for the same capability (job runner,
scheduler, auth) as well as the platform's paved road. When an infra choice is in scope, that search completes before
infra options are drafted or provisioning requests filed, and the plan aligns with the sibling's solution or states
why it diverges.

**Why** — a plan proposed a new queue backend, then an in-process job plugin; the user pointed to a same-team app
already running a database-backed job queue in a separate worker on the same deploy chart. Aligning with it changed the
design and made a provisioning request unnecessary. Research had covered the platform's defaults but not sibling repos.

**Where** — `SKILL.md` → Step 1, item 3 (agent D — prior art).
