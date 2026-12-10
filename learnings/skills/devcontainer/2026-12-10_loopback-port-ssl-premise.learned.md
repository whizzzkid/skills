---
skill: wk-devcontainer
date: 2026-12-10
type: correction
severity: high
verified-against-source: yes
---

Bind a published dev port to loopback, and verify a "server lacks SSL" premise before you weaken TLS.

**What happened:** The devcontainer published `"3001:3000"`, which binds all host interfaces. The app's dev mode signs
any visitor in as a mock admin with no password, so anyone on the LAN could have signed in. A review bot caught it.
Separately, the compose file set `ssl_mode: preferred` with a comment saying the stock `mysql:8.0` image offers no
SSL. That premise was false: the image generates certs on first start, and a `required` connection negotiated TLS 1.3.

**Root cause:** The short-form port mapping was copied without checking what the app exposes unauthenticated. The SSL
override came from the skill's Common Mistakes row ("SSL is required but the server doesn't support it" → use
`preferred`), applied pre-emptively instead of only on that error. CI's compose ran the same image with no override.

**Suggested fix:**
- Template every published port as `127.0.0.1:<host>:<container>`. Call out dev-auth stubs as the reason.
- Reword the SSL row: apply `preferred` only after reproducing that exact error, and check first that the CI compose
  for the same image needs no override.
- Before writing any override, diff the env against the CI compose. Every key the dev compose adds beyond CI needs a
  reproduced reason.
