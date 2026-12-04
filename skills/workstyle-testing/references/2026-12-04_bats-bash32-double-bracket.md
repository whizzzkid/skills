---
class: principle
---

# A mid-test bats `[[ ]]` is inert under bash 3.2

- **Rule** — In a bats test, end every `[[ … ]]` or `(( … ))` that is not the test's last command in `|| false`
  (or `|| return 1`). Run mutants and new tests under bash ≥ 4.1 as well as the stock shell, and treat a green
  bash 3.2 run as weaker evidence than a bash 5 CI run.
- **Why** — Before 4.1, bash exempts `[[ ]]` and `(( ))` from errexit. bats starts through `#!/usr/bin/env bash`,
  so on stock macOS it runs under `/bin/bash` 3.2 unless a newer bash is first on `PATH`. A false check in the
  middle of a test then does nothing, and the test reports `ok`. A guard-removing mutant stayed green locally and
  went red on bash 5. The bash 5 run also showed that several path assertions in the same suite had never really
  been checked. `[ ]` and plain commands fail as expected on 3.2.
- **Verified** — A scratch suite under bats run by `/bin/bash` 3.2: a bare mid-test `[[ "$x" == *nope* ]]` →
  `ok`; the same check with `|| false` → `not ok`; `(( 1 == 2 ))` mid-test → `ok`; `[ a = b ]` and a failing
  `grep` mid-test → `not ok`. With bash 5 first on `PATH`, all of the bare forms → `not ok`.
- **Where** — `SKILL.md` Rules, after the call-site mutation bullet.
- **Escalation** — Re-violation. The `|| return 1` rule had lived since 2026-10-08 only in `wk-testing-skeleton`'s
  bats-patterns reference, and that version did not say which bash causes the problem. This fold promotes it to a
  baseline `SKILL.md` rule (rung 1). A further re-violation moves it to `**Important:**`.
- **Corrected elsewhere** — `wk-testing-skeleton` bats-patterns now names the mechanism. `wk-env`'s suite comment
  and README claimed bats runs test bodies without errexit, which is too broad; they now name bash 3.2's
  `[[ ]]` exemption. `wk-workstyle-shell`'s `[[ ]]`-over-`[ ]` rule now points here for bats bodies.
