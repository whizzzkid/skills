---
skill: wk-workstyle-testing
date: 2026-12-03
type: correction
severity: medium
verified-against-source: no
---

A named-pipe test with no time limit hung the whole suite.

**What happened:** A bats test wrote to a named pipe from a background writer, then read it in several shells, one
after another, all through the same pipe path. Partway through the suite one reader blocked forever. That stalled the
entire run, and it would have stalled CI the same way.

**Root cause:** (unverified, inferred from symptom) The hang did not reproduce in isolation. The likely cause is a stray
writer, left over from an earlier killed run, using the same pipe path. Whatever the cause, nothing bounded the
blocking read, so a hang could only ever be a stall, never a failure.

**Suggested fix:**
- Give each case in a FIFO or other IPC test its own fresh pipe.
- Track the writer's pid, then kill it and wait on it after each case.
- Bound every blocking read with a hard timeout. `perl -e 'alarm N; exec @ARGV'` works on both macOS and Linux;
  GNU `timeout` does not ship with macOS.
- Wrap ad-hoc suite runs in a time limit too, so a hang fails fast.
