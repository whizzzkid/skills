---
skill: wk-workstyle-testing
date: 2026-12-03
type: correction
severity: medium
verified-against-source: yes
---

Bounding a blocking FIFO read with an alarm inside bats `run` does not stop the suite hanging.

**What happened:** A test fed a named pipe to a shell and wrapped the shell in `perl -e 'alarm N; exec @ARGV'`. The
alarm killed the shell, but the suite still hung. Moving the command off `run` fixed it. The fix was to write output to
a file (`rc=0; cmd >"$out" 2>&1 || rc=$?`), then kill and wait on the writer, then open the FIFO for writing with a
short alarm to free any reader still blocked. The hang reproduced 45 of 45 times while orphaned bats processes from an
earlier timed-out run and a parallel render job were alive. It reproduced 0 of 45 times after they were gone.

**Root cause:** (unverified — inferred from symptom) `run` captures output through a pipe and waits for every holder of
that pipe to close it. A grandchild (a command-substitution reader blocked on opening the FIFO) kept it open after the
alarm killed its parent. Why the read blocked at all while orphans were alive was not identified.

**Suggested fix:**

- Any test that reads a FIFO or another blocking source must not run it under `run`. Redirect to a file, capture rc
  with `|| rc=$?`, and release blocked readers in the test itself.
- Before rerunning a suite that timed out, kill its leftover processes. Otherwise repro counts are contaminated.
- This corrects the earlier distilled FIFO-hang learning, which treated the alarm bound alone as enough.
