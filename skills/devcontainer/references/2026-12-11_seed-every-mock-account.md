---
class: principle
source: learnings/skills/devcontainer/2026-12-11_seed-every-mock-account.learned.md
date: 2026-12-11
skill: wk-devcontainer
---

**Rule** — When seeding a local preview, create per-user rows for every identity the dev auth stub exposes (read the
list from the stub's controller or config), vary which row is starred or pinned, and verify by signing in as a
non-admin account and fetching a per-user page before declaring the preview ready.

**Why** — The seed keyed per-user history to the first account it created. The user switched to another mock account
via the account switcher, saw an empty list, and read it as a bug.

**Where** — `SKILL.md` → *Smoke-test the running app*, bullet after the app-write-path seeding bullet; README
Noteworthy.
