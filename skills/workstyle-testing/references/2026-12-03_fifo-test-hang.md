---
class: principle
---

# Bound every blocking wait in a test

**Rule**

- Wrap every blocking call in a test (FIFO or socket read, child `wait`, lock acquire) in a hard timeout:
  `perl -e 'alarm N; exec @ARGV' <cmd>`. Expiry kills the command with SIGALRM, rc 142.
- Give each IPC case its own fresh pipe path; record each background writer's pid, then `kill` and `wait` it in
  teardown.
- Run ad-hoc suite invocations under a time limit too, so a hang fails fast.

**Why**

- A bats suite stalled mid-run on a FIFO reader that never returned; nothing bounded the read, so the hang could only
  ever be a stall, never a failure — and CI would stall the same way.
- Verified mechanism (probe on macOS, bash): a FIFO open blocks until a peer opens the other end. A one-shot background
  writer serves only the reader whose open overlapped it; a second reader on the same path after the writer exits
  blocks forever. The `alarm` wrapper bounded it to rc 142 on every trial, and `alarm` survives `exec`.
- The reporter's inferred cause (a stray writer from an earlier killed run on the same path) did not reproduce in
  isolation and stays unverified; the remedy holds for either cause.
- Correction (later learning): the alarm alone is not a sufficient bound under an EOF-waiting capture (bats `run`,
  `$(...)`) — see `2026-12-03_bats-run-grandchild-hang.md`.
- GNU `timeout` is not part of stock macOS (where present it comes from a package manager), so it cannot be the
  portable bound.

**Where** — `skills/workstyle-testing/SKILL.md` → Rules → "Bound every blocking wait in a test."
