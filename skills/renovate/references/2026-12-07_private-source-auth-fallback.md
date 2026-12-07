---
class: principle
source: learnings/skills/renovate/2026-12-07_private-source-auth-fallback.learned.md
date: 2026-12-07
skill: wk-renovate
---

**Rule** — A scoped lockfile re-resolve needs credentials for every package source, not only the bumped package's.
When a private-source credential is unobtainable, hand-pin each bump from the Dependabot branch's lockfile spec block,
but only when the base lockfile already satisfies every dependency constraint in that block (copy new dependency lines
and the `CHECKSUMS` line when present). An unsatisfied constraint means a transitive bump is needed: exclude that PR.
Report the local install, build, and test gates as unverified; CI green is the only gate left.

**Why** — Bundler fetches the index of every Gemfile source before resolving, even under `--conservative --update
<gem>`. Reproduced locally: a two-source Gemfile whose private source returned 401 made a scoped update of a public
gem fail with `Authentication is required for <host>`. The container-credential rule assumed the secret exists on the
host and only needed re-exporting; it gave no route when the secret is absent.

**Classification** — `partial`: the Step 3 lock-line edit (validated by `bundle install`) and the container
credential-export bullet existed, but neither covered an environment where no resolve or install can run.

**Where** — `SKILL.md` → Step 3 (scoped re-resolve credential bullet); README Key Rules. Credential provisioning stays
with `wk-cloudsmith` (setup-tool token group); unverified-gate reporting follows `wk-workflow`'s environment-failure
rule.
