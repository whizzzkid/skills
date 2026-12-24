---
skill: wk-devcontainer
date: 2026-12-24
type: pattern
severity: medium
verified-against-source: yes
---

Remove development overrides from test processes that exercise the real test configuration.

**What happened**

One authentication example failed while the rest of the suite passed.

**Root cause**

The Compose environment overrode the test credential fixture even when the test environment was selected.

**Suggested fix**

Inspect Compose overrides when a real configuration example fails. Unset the development override for the test command and rerun the same seed.
