---
skill: wk-renovate
date: 2026-12-23
type: gap
severity: high
verified-against-source: no
---

Pin exact versions by transplanting lockfile spec blocks, not by rewriting Gemfile requirements.

**What happened:** Temporarily pinning gems in a scratch Gemfile and running `bundle lock --conservative --update <names>` moved about 100 unrelated gems, including majors and downgrades.

**Root cause:** (unverified — inferred from symptom) Changed Gemfile requirements appear to make Bundler unlock far more than the named gems.

**Suggested fix:** Copy only the named gems' spec blocks from each Dependabot lockfile, pull a companion only when a constraint is unsatisfied, then run a plain `bundle lock` per stage and require the file to stay byte-identical. Report security fixes among the transitives left out.
