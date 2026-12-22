---
skill: wk-pr
date: 2026-12-22
type: correction
severity: high
verified-against-source: n/a
---

Mark a PR ready as soon as the work is done; an open question or a slow CI build is no reason to hold it in draft.

**What happened:** A finished PR stayed in draft across several rounds of work. The agent cited an open design question,
a teammate's pending decision, and later a slow CI build. No reviewer engaged until the user asked for it to be readied.

**Root cause:** The agent treated undecided questions as "work genuinely unfinished", which Step 5 accepts as a valid
exit. Reviewers, bots and people alike, only engage with a ready PR, so the draft delayed the feedback that would have
settled those questions.

**Suggested fix:** In Step 5, define "genuinely unfinished" as code or tests still to be written. State that open design
questions, pending teammate decisions, and running CI never justify a draft: list the questions in the PR description,
ready the PR, and watch CI afterwards.
