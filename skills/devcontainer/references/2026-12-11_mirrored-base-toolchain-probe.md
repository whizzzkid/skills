---
class: principle
source: learnings/skills/devcontainer/2026-12-11_ecr-mirror-tag-coverage.learned.md
date: 2026-12-11
skill: wk-devcontainer
---

**Rule** — Pick the devcontainer base from the internal registry mirror's allowed tags, never a public image, and
document the registry login. Probe the whole toolchain (`command -v gcc g++ make`) and run a real `bundle install`
against the lockfile before committing.

**Why** — Public images avoided a login but were flagged by supply-chain gates. The mirror allowed full version tags
but not the `-slim` variant. The full image shipped `gcc` and `-dev` headers yet lacked `g++` and `make` — "full image
has build tools" was an assumption until the probe disproved it.

**Where** — `SKILL.md` → Step 1, two bullets after the base-image apt bullet; README Noteworthy.

**Related** — `wk-buildkite` → *CI pipeline config* (mirrors may be pre-seeded, not pull-through).
