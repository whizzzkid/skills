---
skill: wk-devcontainer
date: 2026-12-11
type: gap
severity: medium
verified-against-source: yes
---

Check the internal mirror's allowed tags before picking a devcontainer base image, and probe the image's toolchain.

**What happened:** A devcontainer used public Docker Hub images to avoid a registry login; a review bot flagged them
because external images are blocked by supply-chain gates. The org mirror allowed full `3.x.y` Ruby tags but not
`3.x-slim`, and the full image shipped gcc and the -dev libraries but not g++ or make.

**Root cause:** The skill's templates do not mention registry-mirror policy, and "full image has build tools" was an
assumption until `command -v g++ make` disproved it.

**Suggested fix:** In Step 1, grep the org's mirror config (or a sibling repo's compose) for the exact image/tag and
prefer the mirrored reference, documenting the registry login in the README. After choosing a base, run
`docker run --rm <image> sh -c 'command -v gcc g++ make'` and a real `bundle install` against the lockfile before
committing, mounting credentials as a read-only file.
