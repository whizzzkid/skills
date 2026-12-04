---
skill: wk-workstyle-testing
date: 2026-12-04
type: surprise
severity: high
verified-against-source: yes
---

Under macOS's bash 3.2, a failing `[[ … ]]` check in the middle of a bats test does not fail the test.

**What happened:** A mutant that removed a guard left the test green on a local macOS run: the test's `[[ "$output" == *msg* ]]` check was false, yet the test still passed. On bash 5 the same test failed, and it also exposed four path assertions that had never really been checked locally (macOS's `/var` vs `/private/var` link).

**Root cause:** `bats` runs through `#!/usr/bin/env bash`, which resolves to `/bin/bash` 3.2 on macOS. On bash 3.2, errexit does not fire when a `[[ ]]` expression fails unless it is the test's last command. I confirmed this with a debug print of the output inside the test.

**Suggested fix:** On macOS, run mutation checks and new tests with bash 5 first on `PATH` (for example `PATH=/opt/homebrew/bin:$PATH bats …`), or write `[[ … ]] || false`. Treat a green local bats run on bash 3.2 as weaker than CI's Linux run. Before trusting any new test, check that a mutant turns it red.
