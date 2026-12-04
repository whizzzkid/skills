---
skill: wk-pr-resolve
date: 2026-12-04
type: gap
severity: medium
verified-against-source: n/a
---

When a fix gives an HTTP status a new meaning, trace every way that status can arrive before shipping the fix.

**What happened:** A review bot said a lost DELETE response should count as success, because the retry returns 404. The fix
mapped 404 to "already removed". The next bot pass found that an expired session also produces a 404: `fetch`
follows the sign-in redirect with the DELETE method onto a GET/POST-only route. The fix had turned "not signed in"
into a false success.

**Root cause:** The fix was checked only against the path the finding described. Before giving 404 a meaning, nobody
listed every producer of a 404, so the redirect path was missed.

**Suggested fix:** In Step 6, when a fix assigns meaning to a status code or error class, list every route that can
produce it (redirects, auth middleware, routing misses) before editing. If those producers can't be told apart,
narrow the match, for example with `redirect: 'manual'` and an origin check. Add a spec pinning the server behaviour
the client now relies on.
