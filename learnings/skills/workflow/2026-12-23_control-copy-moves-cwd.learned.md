---
skill: wk-workflow
date: 2026-12-23
type: correction
severity: low
verified-against-source: yes
---

A `cd` into a scratch copy moved the shell for every later call, so lint and the full suite ran in the wrong place.

**What happened:** A negative-control command changed into a temporary directory. Lint and the full suite, sent in the
same batch with relative paths, then ran there. The background suite still reported exit code 0.

**Root cause:** The shell's directory carries over between calls, and the wrapper ended with a successful `tail`, which
hid the suite's failure.

**Suggested fix:** Run scratch-copy commands in a subshell, start each gate from an absolute path, and return the gate's
own exit code. Never accept a zero exit without reading the example count.
