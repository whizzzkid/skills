---
skill: wk-cal
date: 2026-12-14
type: correction
severity: medium
verified-against-source: no
---

Interview scorecard/prep blocks take precedence over events marked Free; check each overlapping event's Free/Busy status before declaring a slot taken.

**What happened:** The post-interview scorecard block was not created because the only gap before a personal block was 30 minutes against a 45-minute need. The personal block was treated as busy without checking its availability status. The user pointed out it was marked Free, so the scorecard could simply have been created over it.

**Root cause:** (unverified — inferred from symptom) The slot scan treated any event on the calendar as occupying time and never read the Free/Busy (transparency) field. The calendar connector's list and get calls did not return that field in this session, so the status could not be read; that limitation was not recorded and the slot was reported as taken anyway.

**Suggested fix:** When scanning for a prep or scorecard slot, read Free/Busy for every overlapping event and treat Free events (personal flexible blocks, focus blocks) as overlappable. Scorecard and prep blocks take precedence over them and are created at the preferred time and full length. If the connector cannot return Free/Busy, record that as a gap and try an availability query that does expose it (free/busy lookup) before falling back to a warn item. Never report a slot as busy without evidence.
