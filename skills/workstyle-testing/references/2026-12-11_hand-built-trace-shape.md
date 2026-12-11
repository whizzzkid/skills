---
class: principle
skill: wk-workstyle-testing
date: 2026-12-11
severity: high
---

# Build fixtures for framework-produced objects from the real framework

- **Rule** — Code that filters or transforms objects a framework emits (traces/spans, events, request envs, ORM
  results) → print one real instance from the running stack before writing fixtures, build fixtures from that captured
  shape, and keep at least one example that produces the objects through the real framework path and asserts on its
  output.
- **Why** — A filter was tested only with hand-built single-service objects. Every example and most mutants passed,
  but an auto-activated framework integration wrapped each real operation in an extra root object with a different
  identifier, so production input never matched. Mutation testing kills mutants only against the shape the fixtures
  encode, so it gave false confidence. Caught by adversarial review, not the suite.
- **Where** — `SKILL.md` Rules: new bullet after "Shape assertions never prove a feature works" (that rule covers
  config/data literals; it did not cover fixture shape for framework-emitted objects).
