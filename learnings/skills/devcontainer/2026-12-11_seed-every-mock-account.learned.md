---
skill: wk-devcontainer
date: 2026-12-11
type: gap
severity: low
verified-against-source: yes
---

Demo seed data must cover every sign-in identity the preview offers, not just the admin.

**What happened:** A devcontainer preview seeded per-user history (a "recent" list) for one mock account only. The
user signed in as a different mock account via the account switcher and saw an empty list, which read as a bug.

**Root cause:** The seed script keyed per-user rows to the first account it created; the dev auth stub exposes several
identities and nothing in the skill says to enumerate them.

**Suggested fix:** When seeding a local preview, iterate the app's mock-account list (read it from the dev auth
controller or config) and create each user's per-user rows, varying which row is starred or pinned. Verify by signing
in as a non-admin account and fetching the per-user page before telling the user the preview is ready.
