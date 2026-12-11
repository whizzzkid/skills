---
skill: wk-workstyle-testing
date: 2026-12-11
type: correction
severity: high
verified-against-source: yes
---

Unit tests built from hand-made framework objects passed while the filter did nothing in the running app.

**What happened:** A trace filter was tested only with hand-built single-service spans. Every example and most mutants
passed. Adversarial review then showed that the framework's auto-activated ORM integration wraps every DB query in an
extra root span with a different service name. Real traces never matched the filter.

**Root cause:** The fixtures modelled the shape the author expected rather than one captured from the real
instrumentation stack. Mutation testing can only kill mutants against the shape the fixtures encode, so it gave false
confidence.

**Suggested fix:** When code filters or transforms objects that a framework produces (traces, events, request envs),
include at least one example that produces them through the real framework path and asserts on that output. Before
writing fixtures, print the real shape once and build the fixtures from it.
