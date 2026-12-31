---
skill: wk-renovate
date: 2026-12-31
type: pattern
severity: low
verified-against-source: yes
---

Red CI on source Dependabot PRs can come entirely from unadvertised transitive bumps.

**What happened:** Two source PRs had failing builds (type-stub verify, linter offenses) and all had a failing
license-policy check. Transplanting only the advertised spec blocks turned every check green with no code changes.
The license alert also came from unsuffixed platform entries the bot had added to the lockfile.

**Root cause:** The bot's lockfiles moved transitive dependencies (a newer linter plugin) and added platform entries
beyond the advertised bumps.

**Suggested fix:** Before regenerating artifacts or editing code to fix a source PR's red check, apply only the
advertised bumps and rerun that gate; fix code only if it is still red.
