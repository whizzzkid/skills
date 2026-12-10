---
skill: wk-sitrep
date: 2026-12-10
type: pattern
severity: medium
verified-against-source: no
---

Gather agents lose some connectors and get blocked mid-run; replaying the missing domain in the main session recovered both.

**What happened:** A rollover run launched six gather agents. The people-domain agent reported its recruiting connector as not registered, although the main session had the tools deferred and loadable by exact name. Separately, the issue-tracker, calendar and chat agents each had a few calls rejected by a fail-closed tool-gateway hook ("Failed to contact ... API") and stopped early, leaving one query gap. Replaying the recruiting lookup and the single narrow tracker query in main filled both gaps in under a minute. One listing call in main also returned a 429, so one carry-over item stayed unverified and was labelled as such.

**Root cause:** (unverified — inferred from symptom) Subagents do not reliably inherit the orchestrator's deferred connectors, and the gateway hook intermittently fails closed under parallel load. Replay in main worked, which only shows main had the tools, not why the agents did not.

**Suggested fix:** In the dispatch step, state that a `tool_unavailable` or hook-blocked domain is replayed in main with a narrow, field-limited query before the page is compiled, and that a still-failing call (429) is labelled "not reverified" on the page. Cap agent briefs so the heaviest query (an unbounded project-wide listing) is never the one a hook rejection cuts off.
