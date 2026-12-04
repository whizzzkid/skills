---
skill: wk-plan
date: 2026-12-04
type: gap
severity: medium
verified-against-source: n/a
---

When prior-art research finds an overlapping stalled PR, ask early whether to absorb it rather than design around it.

**What happened:** Research found a stalled draft PR adding an event-log table that overlapped the requested feature.
The design workflow was framed to stay independent of it; mid-research the user redirected scope to take over that PR
(plus add charts), forcing the design stages to be rewritten and the run restarted.

**Root cause:** Step 1 research surfaces in-flight PRs but the skill has no rule to turn an overlapping stalled PR into
a scope question (absorb / stack on / stay independent) before design fan-out. The answer changes the data model.

**Suggested fix:** In Step 0/1, when a found open PR touches the same tables or hot path and is stalled (no activity,
draft), raise a single `[HUMAN-IN-LOOP]` question — "absorb, stack on, or stay independent?" — before dispatching
design agents. Structure design workflows so understand-phase readers are separable (cacheable) from design prompts.
