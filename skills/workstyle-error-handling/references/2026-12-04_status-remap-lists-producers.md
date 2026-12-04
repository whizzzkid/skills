---
class: principle
---

# List every producer before giving a status code a new meaning

- **Rule** — Before a fix maps a status code or error class to an outcome (success, "already done", retryable), list
  every producer of it: the cause the finding names, followed redirects, auth middleware, routing misses, proxies.
  Producers indistinguishable → narrow the match (e.g. `redirect: 'manual'` so a redirect never counts as success)
  instead of mapping the bare code. Spec the server behaviour the client now relies on.
- **Why** — A review bot argued that a lost DELETE response should count as success because the retry returns 404.
  The fix mapped 404 to "already removed". The next bot pass found an expired session also yields 404: the client
  follows the sign-in redirect and keeps the DELETE method (Fetch rewrites only POST to GET on a 301/302), landing on
  a GET/POST-only route. "Not signed in" became a false success. The fix was checked only against the path the finding
  described; nobody enumerated the code's producers first.
- **Where** — `wk-workstyle-error-handling` `SKILL.md` → Rules (new producer-listing rule) and When to Use (status
  remap trigger); `wk-pr-resolve` `SKILL.md` → Step 6 (pointer bullet, since review fixes are where the remap is made
  against a single named path); both READMEs and the root index row.

## Not adopted

- Placing the full rule only in `wk-pr-resolve` Step 6 — the remap mistake is not review-specific; any error-path edit
  can make it, so the mechanics live in the error-handling skill and Step 6 points there.
