---
class: principle
skill: wk-workstyle-testing
date: 2026-12-08
severity: medium
---

# An injected behavior must prove it fired

- **Rule** — A spec that injects a race, fault, or concurrent winner by wrapping or stubbing a method
  (`and_wrap_original`, a monkeypatch, a spy) records each injection and asserts it ran at least once, beside the
  end-state assertion. Negative-control every such spec against the pre-change code before claiming it guards the
  change.
- **Why** — Unit specs simulated a concurrent winner by wrapping class-level methods and asserted only convergence.
  They passed against the pre-fix code too: that code reached the same behavior through sibling methods (a relation's
  finder, a different create call), so the wrapped method was never called and the injected race never ran. An
  adversarial reviewer caught it by running the specs against the old implementation — the existing run-red rule had
  not been applied by the author.
- **Where** — `SKILL.md` Rules: new bullet "An injected behavior must prove it fired"; the run-red bullet escalated
  one rung (baseline → `**Important:**`) as a re-violation of text installed 2026-11-17.

## Not promoted

- Counting examples in rspec output: match `examples?,`, because a single-example run prints `1 example,` and a
  plural-only pattern reports zero. Narrow tool-output detail; kept here, not in `SKILL.md`.
