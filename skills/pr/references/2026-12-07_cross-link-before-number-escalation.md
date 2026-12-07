---
class: principle
---

**Rule** — Hard Rule 4's identifier clause: a new PR's number comes from `gh pr create` stdout, and any write citing
it (supersede comment, `gh pr close --comment`) is sent only after the create returns — never in the same parallel
batch.

**Why** — Re-violation. The stdout rule was installed 2026-11-12, yet a replace-and-close flow sent the close comment
in the same parallel batch as the create, citing a number extrapolated from the last PR seen; it was off by one. The
rule named the source but not the ordering, so batching both calls satisfied neither. Escalated one rung
(`**Important:**` → `**Very important:**`) and added the sequencing clause; the general mechanism lives in `wk-gh`
Step 3.

**Where** — `SKILL.md` → Hard Rules → 4.
