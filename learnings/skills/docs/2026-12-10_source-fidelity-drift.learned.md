---
skill: wk-docs
date: 2026-12-10
type: correction
severity: high
verified-against-source: n/a
---

A derived document drifted from its source list: items were renamed, a sub-item was dropped, and fields were invented.

**What happened:** The task was to turn an ordered milestone list into one-slide-per-item user stories. The agent wrote
each slide from the user's spoken explanations and from research findings, not from the source wording. Where an
answer described an item more broadly, that wording replaced the item's actual intent: one experiment item was
renamed as a different feature, and another item's title was rewritten. Template slots ("Today", "Owner") were filled
with no source, which produced an invented baseline and an invented owner. A nested sub-item was silently folded
into its parent. The agent reported the work as done without comparing it against the source, and the user caught
the drift.

**Root cause:** The skill does not say the source text is authoritative when converting one artifact into another,
and it has no final step that checks the result against the source.

**Suggested fix:** When converting a source document (an inventory, spec or meeting notes) into another artifact
(stories, slides or a summary), apply these rules:
1. The source wording is the source of truth. Keep each item's title and intent faithful to it. Add the user's
   elaborations as supporting detail; never let them replace the source wording.
2. Never fill a template slot without a source. Omit it or write TBD.
3. Before reporting done, compare the artifact against the source item by item: count, order, sub-items, owners and
   wording. Tell the user about every intentional difference.
