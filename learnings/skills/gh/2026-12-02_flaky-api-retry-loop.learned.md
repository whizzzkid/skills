---
skill: wk-gh
date: 2026-12-02
type: correction
severity: low
verified-against-source: yes
---

A retry loop around `gh` must test the command's own exit status and that its output isn't empty, never a downstream filter's exit status.

**What happened:** While the GitHub API was throwing intermittent TLS and dial timeouts, a loop of the form
`out=$(gh ... | grep -v hint) && break` exited after the first try. `grep -v` succeeded on the error text, so the
failure looked like success. A second loop that tested `gh` directly, with `2>/dev/null` and a check for non-empty
output, retried correctly.

**Root cause:** In a pipeline the exit status comes from the last stage, so the filter hid the failure.

**Suggested fix:** Put a retry pattern in wk-gh: capture `gh` output by itself, check both the exit code and
`[ -n "$out" ]`, then filter afterwards. Also add backoff of at least 15s, because GitHub's transient TLS timeouts
cluster together.
