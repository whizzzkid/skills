---
class: principle
source: learnings/skills/devcontainer/2026-12-10_slim-image-auth-smoke.learned.md
date: 2026-12-10
skill: wk-curl
---

**Rule** — Never pair `-X <METHOD>` with `-L`. Let `--data` imply POST so curl downgrades to GET on 301/302/303; keep
`-X` for `PUT`/`PATCH`/`DELETE` without `-L`; use `--post30x` to keep POST across a redirect deliberately.

**Why** — curl's man page: the `-X` method string is used for all requests, so with `-L` it is re-sent after a 30x
without the usual method change. A sign-in form submitted with `-X POST -L` re-POSTed to the redirect target, which
rejected it. Surfaced in a devcontainer smoke test; the mechanics are curl's, so the rule lives here.

**Where** — `SKILL.md` → *Redirects — never pair `-X` with `-L`*; README Noteworthy; `wk-devcontainer` smoke-test
section links here.
