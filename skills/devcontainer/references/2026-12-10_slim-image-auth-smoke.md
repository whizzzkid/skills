---
class: principle
source: learnings/skills/devcontainer/2026-12-10_slim-image-auth-smoke.learned.md
date: 2026-12-10
skill: wk-devcontainer
---

**Rule** — The base image sets the apt list: a slim official language base needs the build-header baseline
(`build-essential libffi-dev libssl-dev libyaml-dev git curl tzdata`). A private gem source is mounted as the host
Bundler config file (read-only, `BUNDLE_USER_CONFIG`), never forwarded as a token var. Demo data is seeded through the
app's own write path. A sign-in smoke test takes the CSRF token from the target form and submits with `--data -L`,
never `-X POST`.

**Why** — `ruby:<ver>-slim` ships no `libssl-dev`, `libyaml-dev`, `build-essential`, or `git` (verified with
`dpkg -s` on the image), so the `openssl` gem's native extension failed in `postCreateCommand`. The mounted config needs
no env forwarding, which removes the credential-print path the startup-output HARD RULE guards. curl's man page states
that `-X` applies to every request under `-L`, so the POST was re-sent after the 302 and rejected.

**Corrected over-general rule** — `2026-05-12_apt-package-audit.md` ("drop `libssl-dev`") is now scoped to the
`jdx/mise` base.

**Where** — `SKILL.md` → Step 1 base-image bullet; Steps 2-4 Bundler-config sub-bullet under the credential HARD RULE;
new *Smoke-test the running app* section; Common Mistakes `openssl` row; `config-templates.md` Dockerfile note;
`wk-curl` → *Redirects*; README Noteworthy.
