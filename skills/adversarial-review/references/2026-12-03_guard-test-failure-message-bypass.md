---
class: principle
---

**Rule** — A guard test (golden, snapshot, generated-file or drift check) that kills a mutant is not yet proven. Obey
its failure message literally — paste the printed output into the expected side, run the regen it names, or edit only
the expected side — and re-run. Green without the guarded step (version bump, migration, changelog) is a bypass
`blocker`.

**Why** — A test comparing an expected artifact to the code proves the two agree; it cannot prove a transition (a bump)
happened. A PR claimed a version constant could not drift from a struct shape because its golden had no update flag.
Mutating the struct turned the test red, which reads as a kill; pasting the printed "got" block, or editing only the
golden's version line, turned it green with no bump. The failure message is the bypass's instructions, so a mutation
run that stops at red never tests the path a hurried author will take.

**Where** — [`wk-adversarial-review`](../README.md) Step 5, mutation-test sub-bullet. Claim-side pointer:
[`wk-pr-review`](../../pr-review/README.md) Phase 1 "Guard claims".

**Not changed** — `wk-testing-skeleton` exempts snapshot tests from mutation verification ("the diff verifies"). Left
as is: that exemption is about assertion strength, and a mutation run would not have found this bypass either — the
gap is the remediation path, which this probe covers at review time.

**Already covered** — the incident's second note (head moved twice during the adversarial dispatch, so every comment
was re-anchored) is the existing `wk-pr-review` Phase 5 "Head moved" re-derive rule firing correctly; no escalation.
