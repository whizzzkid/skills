---
class: principle
---

# Never pipe any chain-stopping command before `&&`

**Rule**

- Any command whose failure must stop the chain — a validation gate, `git commit`, `git push`, `git switch`,
  `git pull`, any state-changing step — never feeds a pipe before `&&`.
- Run push as its own call and branch on its real exit code; elsewhere capture `$?` or `set -o pipefail` first.

**Why**

- `git push … | tail -1 && git switch <default> && git pull` ran the switch and pull after the SSH agent refused the
  push: the pipeline's status was `tail`'s (0). The checkout landed on the default branch behind the work, and the
  failure surfaced only from stderr text.
- The installed rule named only validation gates before `&& git commit`; the same trap applies to every step whose
  failure must halt the chain. Classified `partial` (scope widened), not a ladder escalation — the prior text never
  covered push.

**Where**

- `skills/commit/SKILL.md` → Hook and verify rules (widened `Important` bullet).
- `skills/commit/references/staging-discipline.md` → "dependent commit chains fail fast" (scope adds push and later
  checkout moves).
