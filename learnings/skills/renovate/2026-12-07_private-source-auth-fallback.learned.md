---
skill: wk-renovate
date: 2026-12-07
type: gap
severity: medium
verified-against-source: yes
---

Scoped bundler re-resolve fails without private-source credentials even when every bumped gem is public.

**What happened:** The private gem registry key was absent from the host shell, so container provisioning and every
`bundle lock --conservative --update <gem>` failed with "Authentication is required" — bundler fetches the index of
every source in the Gemfile, not only the source of the named gem.

**Root cause:** Step 3 assumes the scoped resolve can run; it has no fallback when registry auth is missing and the
agent cannot obtain the secret.

**Suggested fix:** Add a fallback: per bump, extract the gem's dependency block from the Dependabot branch's lockfile
(`git show origin/<branch>:Gemfile.lock`) and compare constraints against base versions; when base already satisfies
them, pin by editing the version lines directly (plus any new dependency lines in that block), commit, and leave
`bundle install` validation to CI — reporting local install/test gates as unverified.
