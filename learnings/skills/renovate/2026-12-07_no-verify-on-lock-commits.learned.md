---
skill: wk-renovate
date: 2026-12-07
type: correction
severity: medium
verified-against-source: yes
---

Agent passed `--no-verify` to the per-bump lockfile commits in the Step 3 loop, bypassing pre-commit hooks.

**What happened:** The scripted apply-and-commit loop added `--no-verify` to `git commit -C <dependabot-commit>`. A
later commit without it showed that the repo's pre-commit type-check hook fails whenever the bundle cannot be
installed (no private-registry credentials), so the bypass had been hiding an environment blocker.

**Root cause:** The Step 3 snippet shows `git commit -C` without a hooks reminder; the agent treated lockfile-only
commits as hook-exempt.

**Suggested fix:** State in Step 3 that per-bump commits run hooks like any other commit. A hook that needs an
installed bundle fails on unresolvable credentials: that blocker is out of reach, so stop and ask the user before
committing. Never bypass the hook.
