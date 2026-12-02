---
class: principle
---

# Judge a policy-data change by the resolver's effective output, not the changed rows

- **Rule** — When a PR edits a rules or policy data file and the repo ships its own resolver or evaluator, run it on
  base and head over every key the PR touches. Feed it concrete inputs expanded from the globs of every rule on those
  keys, across each actor or modifier dimension. Treat every output that moves in the loosening direction as a claim to
  check, whether or not the description says "everything else is unchanged".
- **Why** — Changed rows show what was added, not how it combines with rules already there. In the reported review, keys
  with no rule had resolved to a no-match default that ignored modifiers. Adding any terminal rule to such a key made the
  existing global decrease-only modifiers apply, so unrelated paths dropped below the default. The description never
  mentioned this, and only a base-vs-head diff of the resolver's output (confirmed with its verbose mode) showed it.
- **Where** — `SKILL.md` Phase 1, the bullet after the Claims block (Phase 1 runs in full in every mode).
