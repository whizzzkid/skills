---
class: principle
---

# Gate a `gh` retry loop on `gh`'s own status, never a downstream filter's

- **Rule** — In a retry loop, capture `gh` output by itself and break only when both its exit status and a non-empty
  output check succeed; filter the output after the loop. Back off at least 15s between attempts. Writes are never
  retried blindly; re-query server state first.
- **Why** — A pipeline's exit status is its last stage's. During intermittent TLS and dial timeouts, a loop shaped
  `out=$(gh … | grep -v …) && break` exited after one try because `grep -v` succeeded on the error text. Testing `gh`
  directly, with stderr dropped and a non-empty check, retried correctly. The transient timeouts arrived in clusters,
  so short backoffs burned every attempt inside one outage.
- **Where** — `SKILL.md` → "Retrying transient API failures".
