---
skill: wk-workstyle-testing
date: 2026-11-30
type: correction
severity: medium
verified-against-source: yes
---

Grep the test package for an existing temp-dir helper before writing a new one.

**What happened:** To fix a cleanup race, the agent wrote a new test helper that used `os.MkdirTemp("", ...)`. The same
package already had a helper that deliberately avoided the OS temp dir. Its doc comment explained why: on Linux CI that
dir resolves under `/tmp`, and the code under test refuses `/tmp`. A review bot caught it after the push.

**Root cause:** The agent fixed the failing line locally, where macOS `TMPDIR` is not `/tmp`, and did not check how
the package already builds that input. The constraint was written down in the existing helper and nowhere else.

**Suggested fix:** Before adding a fixture or temp-dir helper to a test file, grep sibling `_test` files for helpers
that build the same kind of input. Reuse or extend one that exists; never fork a parallel helper. Treat any helper whose
doc comment says "NOT X" as a constraint the new code has to respect.
