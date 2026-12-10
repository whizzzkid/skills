---
class: principle
source: learnings/skills/devcontainer/2026-12-10_loopback-port-ssl-premise.learned.md
date: 2026-12-10
skill: wk-devcontainer
---

**Rule** — Every published host port binds loopback (`127.0.0.1:<host>:<container>`), or the app is reached through
`forwardPorts` with nothing published. Every env key the dev compose adds beyond CI's compose for the same image needs
a reproduced error as its reason; never relax a TLS setting on a premise.

**Why** — The short-form `<host>:<container>` mapping binds all host interfaces, and the app's dev mode signed any
visitor in as a mock admin with no password, so the LAN could sign in. Separately, `ssl_mode: preferred` was set on the
premise that stock `mysql:8.0` serves no TLS; the image generates certs on first start and a `required` connection
negotiated TLS 1.3. CI ran the same image with no override. The override came from a Common Mistakes row applied
pre-emptively instead of on its error.

**Where** — `SKILL.md` Steps 2-4 loopback HARD RULE; Step 1 "Diff the dev compose env against CI" bullet; sibling
worktree `!override` example now loopback; Common Mistakes SSL row reworded and a LAN-exposed port row added;
`config-templates.md` drops the `SSL_MODE: preferred` template line and its false "no TLS" key decision.
