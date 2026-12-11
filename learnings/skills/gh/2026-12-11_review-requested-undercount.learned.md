---
skill: wk-gh
date: 2026-12-11
type: surprise
severity: medium
verified-against-source: no
---

`gh search prs --review-requested=@me` can miss team-queue review requests that the notifications feed shows.

**What happened:** A gather agent's review-requested search returned about 100 open PRs, yet the notification list named a dozen more team-requested PRs absent from the search results, so the "PRs awaiting me" bucket was incomplete.

**Root cause:** (unverified — inferred from symptom) the search index lags or caps team-based requests; search results are not a complete queue.

**Suggested fix:** When compiling a review queue, cross-check search results against `gh api notifications` (reason `review_requested`) and say in the report that the list may not be exhaustive; never present the search count as the full queue.
