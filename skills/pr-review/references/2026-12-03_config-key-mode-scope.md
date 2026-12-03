---
class: principle
---

# Judge a declarative-key claim by its consumer, per run mode

- **Rule** — When a PR adds or changes a config or frontmatter key and claims what it does, grep the key's readers and
  list which run modes or code paths actually apply it. A mode or path that ignores the key refutes an unqualified
  claim. Use an existing test that pins the behavior as the one-run proof. If the production mode is chosen outside
  the repo (agent or deploy environment), post the finding as `question:`, not `concern:`.
- **Why** — A data-only diff carries no logic, so a diff-only review confirms the claim from the key's name. In the
  reported review, a key said to withhold low-severity findings was honored by only one of the two declared run
  modes; an existing unit test pinned the other mode ignoring it.
- **Where** — `SKILL.md` Phase 1, the declarative-data bullet after the Claims block (merged with the policy-resolver
  rule; Phase 1 runs in full in every mode).
- **Harness note (one-off)** — a package that embeds a directory at compile time needs that directory populated (copy
  in, run, remove) before its tests compile; not promoted because it is build-tool mechanics, not review method.
