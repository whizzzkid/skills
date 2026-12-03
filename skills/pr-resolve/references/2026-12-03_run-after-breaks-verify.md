---
class: one-off
source: learnings/skills/chezmoi/2026-12-03_run-after-breaks-verify.learned.md
date: 2026-12-03
skill: wk-pr-resolve
---

# A reviewer's `run_onchange_` → `run_` sketch breaks `chezmoi verify`

- **Scenario:** A review fix-sketch said a chezmoi `run_onchange_` script that exits early (waiting on outside app
  state) should become an always-run `run_` / `run_after_` script, so it retries on every apply. The fix was applied.
- **Symptom:** The repo's render test, which ends in `chezmoi verify`, failed, as would any doctor command calling
  `verify`. Reproduced (chezmoi 2.74, isolated source/dest/state): after `apply`, `verify` exits 1 while any `run_`
  script exists and 0 with only `run_onchange_` scripts. chezmoi treats an always-run script as permanently pending.
- **Fix:** Keep `run_onchange_` and fold a hash of the outside state into the rendered script, so a state change
  changes the script and re-runs it, e.g. `{{ if stat $f }}{{ include $f | sha256sum }}{{ else }}missing{{ end }}`
  (`include` accepts absolute paths). After changing a script prefix, run `chezmoi apply` then `chezmoi verify`.
- **Why not promoted:** chezmoi-specific, and no skill owns chezmoi. The general rule already held: Step 4 treats
  external findings as hypotheses and Step 6 verifies every fix with the repo's own build/lint/test. That gate caught
  the regression before it shipped, so nothing in `SKILL.md` failed.
