---
skill: wk-pr-merge
date: 2026-12-11
type: gap
severity: low
verified-against-source: yes
---

The Jira-key scan over a PR's title, body, and branch matches the generated footer's date stamp.

**What happened:** Scanning a PR body with `[A-Z][A-Z0-9]+-[0-9]+` returned a false key built from a stray capital
letter in the footer's URL plus the year and month, which would have sent the ticket-transition step looking for a
nonexistent issue.

**Root cause:** The footer embeds an ISO timestamp inside a URL; the key pattern has no word boundary or project-prefix
allowlist, so `T`-separated dates match.

**Suggested fix:** Strip the generated footer (everything after the final `---` line) before scanning, and anchor the
pattern with word boundaries; treat a lone match whose digits parse as a year-month as noise. Confirm any hit against
the ticket system before acting.
