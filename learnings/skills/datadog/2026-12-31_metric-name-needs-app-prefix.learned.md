---
skill: wk-datadog
date: 2026-12-31
type: correction
severity: low
verified-against-source: yes
---

An empty metric query was reported as a gap when the query only used the wrong name.

**What happened:** A metric was queried by the name in the application code. It returned no series and was reported to
the user as missing data that needed fixing before a rollout. The metric had been reporting all along.

**Root cause:** The app's statsd client adds a namespace prefix, so the name in code is not the name in Datadog.
Listing metrics by the app's prefix showed the full name at once.

**Suggested fix:** When a query returns an empty series, run `pup metrics list --filter '*<last part of the name>*'` and
a second filter on the app name before calling the metric missing. State a gap only after the list confirms it.
