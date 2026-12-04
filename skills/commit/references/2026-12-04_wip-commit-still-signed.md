---
class: principle
---

# A parking commit is still a commit: sign it

- **Rule** — Sign every commit regardless of its intended lifetime. A WIP or parking commit made in place of a stash
  before a branch switch, a local-only commit, or one a later soft-reset discards is signed when made; never pass
  `--no-gpg-sign`, `-n`, or `git -c commit.gpgsign=false` for it.
- **Why** — An agent parked work with an unsigned "wip" commit, reasoning that a local throwaway commit sat outside the
  signing rule; the permission classifier blocked it and a normal signed commit succeeded first time. The baseline rule
  already forbade the flag, so this is a re-violation: escalated one rung (baseline prose → **Important**) and the
  lifetime carve-out the agent inferred is now named and closed in the rule itself.
- **Where** — `SKILL.md` → Commit Signing (first bullet); `references/commit-signing.md` opening line; README signing
  bullet.
