---
class: principle
source: learnings/skills/renovate/2026-12-07_no-verify-on-lock-commits.learned.md
date: 2026-12-07
skill: wk-renovate
---

**Rule** — Per-bump commits in the Step 3 loop are ordinary commits: hooks run, lockfile-only commits included, and
every bypass (`--no-verify`, env/config disables) is forbidden. A hook that needs an installed bundle fails when a
source credential is unobtainable; that is an out-of-reach blocker, so stop and ask the user before committing.

**Why** — The scripted apply-and-commit loop showed a raw `git commit -C` with no hooks reminder, so the agent read
lockfile-only commits as hook-exempt and added `--no-verify`. The bypass hid an environment blocker: the repo's
pre-commit type-check hook fails whenever the bundle cannot install. The hand-pin fallback for an unobtainable
credential also said "commit" without naming the hook that the same missing credential breaks.

**Classification** — `partial`. `wk-commit`'s hook HARD RULE (installed 2026-10-09, before the report) already forbids
every bypass and routes credential blockers to the user, so that rule is `already-covered` at HARD RULE level. No label
rung sits above HARD RULE (see the `wk-pr-resolve` precedent), and a label bump in `wk-commit` cannot reach an agent
committing from a scripted loop that never loads it. The gap was the call site: `wk-renovate` Step 3 neither named the
rule nor routed per-bump commits through it.

**Where** — `SKILL.md` → Step 3 (per-bump commit bullet, hand-pin "commit" pointer, loop snippet comment); README
Key Rules and Integration.
