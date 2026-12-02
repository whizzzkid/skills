---
skill: wk-pr-review
date: 2026-12-02
type: pattern
severity: medium
verified-against-source: yes
---

For policy-data PRs, compare the effective resolved value on base vs head with the repo's own resolver, not the changed rows.

**What happened:** A PR added hundreds of rows to a rules CSV and its description said that, apart from one named set of
paths, everything else keeps its current level. My agent ran the repo's resolver on both base and head for every affected
codebase, using generic paths and concrete examples generated from each glob. That showed some paths getting looser that
the description didn't mention. Repos with no rule at all had resolved to a no-match default that ignores modifiers.
Once such a repo has any terminal rule, the global decrease-only modifiers start applying to it, so README and agent-doc
paths dropped below the default.

**Root cause:** Reading only the changed rows can't show how a new rule interacts with existing global modifiers. I
confirmed the mechanism with the resolver's verbose output on base and head.

**Suggested fix:** When a PR edits a rules or policy data file and the repo ships a resolver or evaluator, Phase 1 should
diff the effective outputs on base vs head over every key the PR touches. Include concrete paths generated from the
globs of every rule on those keys, plus each actor or modifier dimension. Treat any path that moves in the loosening
direction as a claim to check.
