---
skill: wk-workflow
date: 2026-12-31
type: correction
severity: high
verified-against-source: yes
---

Splitting one bulk UPDATE into per-row transactions silently dropped its all-or-nothing alerting.

**What happened:** A sweeper's bulk update became a loop so that each row could get an audit event. The count, metric and alert ran after the loop, so an error on a later row left earlier rows changed and never reported. The author had seen the partial-failure case and wrongly reasoned that the retry covered it. Two independent reviews caught it.

**Root cause:** The retry selects rows by their old state, so rows already moved are invisible to it.

**Suggested fix:** When replacing a set-based write with a loop, list every side effect that followed it, and add a spec that fails the middle item and asserts the count, the alert and the later steps.
