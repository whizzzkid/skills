---
skill: wk-sitrep
date: 2026-12-08
type: gap
severity: medium
verified-against-source: no
---

Day-window epoch bounds were computed from the shell clock, but sources disagreed on the user's timezone.

**What happened:** The rollover computed the closed day's bounds with the shell's `date`, which read offset -0600. The calendar reported events in offset -0700, mail headers carried offset -0800, and the previous page labelled everything offset -0700. Agents each noticed a different offset and re-derived their own windows or flagged the bounds as misaligned. One agent also labelled evidence stamped before local midnight as "late, after midnight", because it assumed the wrong midnight.

**Root cause:** (unverified — inferred from symptom) The skill says to compute bounds from the shell zone but never says to reconcile that zone with the calendar's zone first, and the machine zone, calendar zone and mail zone can all differ. The late-spill rule also depends on local midnight, so a wrong offset misfiles evidence.

**Suggested fix:** In Step 0, read the calendar's primary timezone once and compare it with the shell offset. Mismatch → pick the calendar zone as the user's zone, compute every epoch bound from it, state it in Meta, and tell each agent the exact offset so none re-derive it. Have agents label late-spill only against that zone's midnight.
