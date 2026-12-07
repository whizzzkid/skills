---
skill: wk-cloudsmith
date: 2026-12-07
type: correction
severity: high
verified-against-source: yes
---

Private gem auth failure: refresh host credentials with the org's provisioning doctor, then forward them into the
container. Never treat a missing API-key env var as a hard blocker.

**What happened:** Bundler failed with "Authentication is required" for the private gem host. The agent keyed on the
absent API-key env var and asked the user to export it. The user had given the fix in an earlier session: run the org
provisioning tool's doctor check scoped to the registry (`<doctor> run --only <registry>`). That check refreshes
per-source-URL credentials in the host's user-level bundler config (`$HOME/.bundle/config`). It does not set an env var.
The correction was never captured, so it was lost.

**Root cause:** Bundler keys credentials by the full source URL (`https://<host>/basic/<org>/<repo>/ruby/`), not by
`<host>` alone. The agent probed `bundle config get <host>` and the env var, both empty, and wrongly concluded there
were no credentials. A devcontainer has its own bundler config and receives only env vars the compose file forwards, so
refreshed host credentials never reach it on their own.

**Suggested fix:** On a private-source auth failure:
1. Run a read-only host resolve (`bundle lock --print > /dev/null`) to test the credentials. If it fails, run the
   org's doctor check for the registry.
2. Extract the per-source-URL value: `bundle config get --parseable '<source-url>' | sed 's/^[^=]*=//'`.
3. Export it as `BUNDLE_<HOST_WITH_DOUBLE_UNDERSCORES>` and pass it by name only: `docker exec -e NAME <container> ...`.
   That keeps the value out of argv.
4. Never print the value.

Also amend wk-renovate's "hand-pin when a private source's credential is unobtainable" step. It should run only after
steps 1–3 fail. In this run the credential was obtainable all along, and the hand-pin path skipped hooks and local
gates.
