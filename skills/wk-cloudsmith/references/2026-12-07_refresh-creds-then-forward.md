---
class: principle
source: learnings/skills/cloudsmith/2026-12-07_refresh-creds-then-forward.learned.md
date: 2026-12-07
skill: wk-cloudsmith
---

# Private-source auth failure: refresh, then forward — never block on a missing API-key env var

**Rule** — On any Bundler private-source auth failure (`Authentication is required`, `Bad username or password`),
host or container: probe by resolving (`bundle lock --print --update > /dev/null`), refresh through the setup tool's
Bundler token group when the probe fails, then forward the refreshed per-source-URL value into a container under the
derived `BUNDLE_<HOST>` name, passed by name only (`docker exec -e NAME`). Never print the value. A missing API-key env
var is never a blocker; "unobtainable" means all three steps failed.

**Why** — The failing run keyed on an absent API-key env var and asked the user to export it, though the setup tool's
doctor check refreshes credentials into the user Bundler config and never sets an env var. Its key probe was a false
negative: credentials are stored under the full source URL, not the host. Refreshed host credentials also never reach
a container, which has its own Bundler config and only the env vars its compose file forwards. Downstream, the
dependency-update skill took its hand-pin fallback (which skips hooks and local gates) while the credential was
obtainable all along.

**Verification** — Checked against the owning source, not the report:

- Bundler `Settings#credentials_for` is `self[uri.to_s] || self[uri.host]` — full-URL key first, host key as fallback;
  `Settings.key_for` maps `.` → `__` and `-` → `___` (the prior name rule omitted hyphens).
- `bundle config get --parseable '<source-url>'` prints `<source-url>=<value>`; the host-key lookup on the same config
  returned rc 1 (empty) — the false negative reproduced.
- **Correction to the report's suggested probe:** bare `bundle lock --print` against an unchanged lockfile whose only
  source was unreachable returned rc 0 — it skips the index fetch, so it passes vacuously. `bundle lock --print
  --update` failed (rc 17, could not reach host) and left the lockfile byte-identical, so it is the read-only probe.

**Classification** — `partial`, principle. The installed host-failure bullet (token group, no personal key) existed,
but its trigger named only host failures with one error string, it carried no probe or container-forwarding step, and
nothing said a missing API-key var is not a blocker. Not a re-violation: the trigger did not match this run's error
or context, so no escalation label; promoted to a HARD RULE as the MUST-FOLD for a high-severity learning.

**Where** —

- `skills/wk-cloudsmith/SKILL.md` → *Bundler credentials for a Cloudsmith gem source*: the host-failure bullet became
  the refresh-then-forward HARD RULE; name rule gained the hyphen mapping.
- `skills/renovate/SKILL.md` → Step 3 scoped re-resolve bullet: the hand-pin fallback now runs only after the HARD
  RULE's three steps fail; the container-regeneration bullet names forwarding by name.
- `skills/devcontainer/SKILL.md` → *Common Mistakes*: the registry-401 row refreshes and forwards before the offline
  volume-seed fallback; the manual-container row names forwarding by name.

**Rejected suggestions** —

- Bare `bundle lock --print` as the credential probe: vacuous on an unchanged lockfile (see Verification).
- A literal `<doctor> run --only <registry>` invocation: the skill keeps "list the doctor groups, run the Bundler token
  group", since group names vary per setup tool and the login group alone writes no Bundler credentials.
