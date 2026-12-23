---
skill: wk-pr-review
date: 2026-12-23
type: correction
severity: high
verified-against-source: n/a
---

Review went line by line through an oversized change and never asked whether that much code was needed.

**What happened:** The request was to post a short comment based on a value the system had already computed. The PR
added about 1,200 lines that predicted the outcome of every downstream gate. The review filed 18 correct inline
comments about places where the prediction was wrong, and none about the design. The user questioned the size after the
fixes had made it larger. A version with one fixed message per case needed about 120 lines.

**Root cause:** Phase 1 collects the PR's size and its claims but never compares them with the original request. The
PR description argued for its own design, and the review accepted that framing. Many findings shared one cause (a
second copy of existing rules disagreeing with the original) and were reported one by one.

**Suggested fix:**
- Phase 1: read the original request (ticket, thread), state it in one sentence, and estimate the smallest change that
  meets it. If the hand-written diff is several times larger, make that the first comment, before line-level review.
- Ask of each new module: does it recompute something the system already knows? If so, propose using the existing value.
- Three or more findings with one structural cause become one design comment, not separate line comments.
- An unanswered size or necessity question holds the `approve` flag.
