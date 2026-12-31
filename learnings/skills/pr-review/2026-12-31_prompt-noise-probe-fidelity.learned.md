---
skill: wk-pr-review
date: 2026-12-31
type: surprise
severity: medium
verified-against-source: yes
---

Noise figures for an LLM-prompt change depend heavily on probe fidelity: model and source access.

**What happened:** A first probe ran the changed prompt on captured diffs with no repository, on a model other than the
production one, and showed a high false-positive rate. Re-running with the changed files and callers available
cleared most of one batch; switching to the production model surfaced a different set of flagged cases. Separately,
the PR head moved and auto-merge was disabled by someone else during the long probe runs.

**Root cause:** The skill asks for real-input probes of prompt changes but does not say to match the production model
or to give the model the source the production run can read.

**Suggested fix:** For prompt or policy diffs, read the production model id from the runner config, run base and head
arms with the changed files and callers available, and state remaining fidelity gaps next to any rate. Re-query head
and merge settings after long probes, before building the payload.
