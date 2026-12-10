---
class: principle
---

# A conversion keeps the source authoritative and ends with a side-by-side check

**Rule** — when an artifact is derived from a source (regenerated from a file, or an
inventory, spec, or notes turned into stories, slides, or a summary):

- Keep each item's title and intent as the source states them; the user's spoken
  elaborations and research findings are supporting detail, never a replacement.
- Add no claim the source lacks; leave an unsourced template slot (owner, baseline,
  date) out or write `TBD`.
- Before reporting done, compare the artifact to the source item by item — count,
  order, sub-items, owners, wording — and name every intentional difference.

**Why** — a broader explanation given during the conversation reads as an upgrade of
the item, so it overwrites the item's actual intent; a template invites filling every
slot, so a missing fact becomes an invented one; and nested sub-items fold silently into
their parent. None of this is visible from inside the finished artifact, so a "done"
report with no side-by-side ships the drift to the reader.

**Escalation** — the invented-slot half re-violated the prior baseline bullet
("regeneration is a transform: adds no claim absent from the source", shipped
2026-07-27). Escalated rung 1 → 2 (`**Important**`), widened from "regeneration from a
source file" to any source-to-artifact conversion, and extended with the two missing
rules (source wording authoritative; item-by-item comparison before done). The skill's
description now names conversions as a trigger, since the incident's task never read as
"docs affected by code changes".

**Where** — `skills/docs/SKILL.md` → *Claim-Grounding Gate*.
