---
skill: wk-adversarial-review
date: 2026-12-31
type: gap
severity: medium
verified-against-source: yes
---

A per-row error fix landed in one loop; a sibling loop with the same shape in another file was missed.

**What happened:** A review found that one row's error aborted a per-row loop in a sweeper job, and it was fixed there.
A bot then flagged the same shape in a second class of the same diff: a plain loop inside a rescue-all wrapper, where
the first error skips every later row.

**Root cause:** The sibling sweep covered the changed file only. A rescue-all wrapper around the second loop made it
look safe, but the wrapper protects the caller, not the remaining rows. That path was also worse, because it runs once
and nothing retries it.

**Suggested fix:** After fixing a partial-failure loop, grep the whole diff, not only the file, for every loop that
writes per item. For each, answer two questions: does one failure stop the rest, and what retries the ones skipped?
