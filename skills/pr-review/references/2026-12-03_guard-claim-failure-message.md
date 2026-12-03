---
class: principle
---

**Rule** — A PR claim that a guard prevents drift ("cannot drift", "forces a bump", "no update flag") is an empirical
claim. Replay it with the guard-test bypass probe owned by `wk-adversarial-review` Step 5: mutate the guarded input,
obey the failure message literally, re-run. Green without the guarded step → Refuted. Runs in every mode (`light`
uses it as the claim's one targeted run).

**Why** — The absence of an update flag was read as a guarantee. The printed "got" block was pasteable, and editing
only the golden's version line also passed, so the guard checked agreement, not that a bump happened.

**Where** — [`wk-pr-review`](../README.md) Phase 1 Claims sub-bullet "Guard claims"; mechanics in
[`2026-12-03_guard-test-failure-message-bypass.md`](../../adversarial-review/references/2026-12-03_guard-test-failure-message-bypass.md).

**Already covered** — head moving during a long dispatch: Phase 5 "Head moved" rule
([`2026-10-22_head-moved-mid-review.md`](2026-10-22_head-moved-mid-review.md)) fired correctly in the incident.
