---
skill: wk-workstyle-testing
date: 2026-12-08
type: correction
severity: medium
verified-against-source: yes
---

Race-injection unit specs that wrap a stubbed method must assert the injection fired.

**What happened:** Unit specs simulated a concurrent winner by wrapping a class method (`Model.find_by`, `Model.insert`)
and asserted convergence. They passed against the pre-fix code too: that code reached the same behavior through a
different method (a relation's `find_by`, `create!`), so the injected race never ran. An adversarial reviewer caught it
by running the specs against the old implementation.

**Root cause:** The assertions checked only the end state, which the unfixed code also reaches; nothing proved the
stub was reached.

**Suggested fix:** When a spec injects behavior via `and_wrap_original`, record each injection (a `winners` array or
`have_received`) and assert it ran. Negative-control every new spec against the pre-change code before claiming it
guards the change. Also: count lines in rspec output with `examples?,`, because a single-example run prints `1 example,`.
