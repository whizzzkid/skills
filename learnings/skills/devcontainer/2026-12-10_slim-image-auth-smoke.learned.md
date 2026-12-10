---
skill: wk-devcontainer
date: 2026-12-10
type: gap
severity: medium
verified-against-source: yes
---

A slim public Ruby base image needs `libssl-dev`, and a private gem source is safest mounted as the host Bundler file.

**What happened:** The first `devcontainer up` on `ruby:<ver>-slim` failed in `postCreateCommand` because the `openssl`
gem's native extension found no OpenSSL headers. The private gem registry worked with no env forwarding by mounting
the host's `$HOME/.bundle/config` read-only and pointing `BUNDLE_USER_CONFIG` at it. A later HTTP smoke test of the
stubbed sign-in failed twice. First, a per-form CSRF token was taken from the wrong form. Second, `curl -X POST -L`
kept POST across the 302, so the OmniAuth request phase rejected it.

**Root cause:** The skill has no apt baseline for slim images and no smoke-test recipe for apps behind sign-in.
Seeding demo data also needs the app's real write path: content attached to the wrong model 500'd the page.

**Suggested fix:**
- Add a slim-image apt baseline: `build-essential libffi-dev libssl-dev libyaml-dev git curl tzdata`.
- Prefer a read-only mount of the host Bundler config over forwarding a token env var, since it removes the
  credential-print risk entirely.
- For a sign-in smoke test, take the CSRF token from the target form and use `--data` without `-X POST`, so curl
  downgrades to GET on redirects.
- Seed demo data through the model's own create path.
