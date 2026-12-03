---
skill: wk-chezmoi
date: 2026-12-03
type: surprise
severity: medium
verified-against-source: yes
---

Switching a chezmoi script from `run_onchange_` to plain `run_` makes `chezmoi verify` fail on every machine.

**What happened:** A review fix-sketch said a `run_onchange_` script that exited early, waiting on app state, should
become `run_after_` so it retries on each apply. The agent applied it. The repo's render test, which ends in
`chezmoi verify`, then failed. So would any doctor command that calls `verify`.

**Root cause:** chezmoi treats an always-run script as permanently pending, so `verify` never reports clean.

**Suggested fix:** To make an onchange script re-run when outside state changes, add a hash of that state to the
rendered script and keep `run_onchange_`. For example:
`{{ if stat $f }}{{ include $f | sha256sum }}{{ else }}missing{{ end }}` (`include` accepts absolute paths). Before
taking a reviewer's prefix change, run `chezmoi verify` after an apply.
