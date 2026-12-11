---
class: principle
---

# A review queue is a union of sources, never one search's count

- **Rule:** When compiling "PRs awaiting my review", raise `gh search prs --limit` above the search API's
  `total_count`, union `team-review-requested:<org>/<slug>` for each of the user's teams, admit a `review_requested`
  notification only after a live PR read shows it open with the user or one of their teams still requested, and
  report the result as "at least N" with the sources named.
- **Why:** Verified by probe against the live API:
  - `gh search prs` without `--limit` returned 30 results while `total_count` was 114 (silent truncation; a result
    count equal to the limit is the tell).
  - `review-requested:@me` omitted open PRs whose `requested_teams` held a team the user is an active member of;
    `team-review-requested:<org>/<slug>` on the same repo returned them.
  - The notifications feed held hundreds of `review_requested` entries for merged/closed PRs or requests already
    satisfied, so it over-counts and cannot stand in for the queue on its own.
- **Where:** `SKILL.md` → Step 2: Scope All Commands → "A review queue is a union of sources".

## Rejected

- The incident's root-cause hypothesis ("the search index lags") was not adopted: the observed gap was reproduced
  deterministically (default limit cap plus team-request omission), not as lag.
- Suggested fix "cross-check against notifications" alone was narrowed: notifications need a live-state filter or
  they inflate the queue with closed PRs.
