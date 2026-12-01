---
class: principle
skill: wk-sitrep
date: 2026-12-01
---

# Line-based page assertions strip the final newline; write only on all-pass

- **Rule:** Build the generated page in a variable, run every assertion over it, and write `live.md` only when all
  pass. Before any line-based check (no blank line in a column body, one `data-t` per line), remove the trailing
  newline and then split, so the empty element after the final newline is not counted as a line.
- **Why:**
  - A "no blank line in the body" assertion split the body on newlines without stripping the trailing one. The empty
    tail read as a blank line, so the check rejected a valid page and aborted the run. Same class as the Stage 5
    clause: a check that rejects valid output is the defect, so fix the check.
  - Writing only after every check passes means a buggy check costs a re-run, not a half-written live page. The
    reporting run's abort left the page untouched, so that half of the rule held.
- **Rejected suggestion:** Keep the generator as a script file in the harness's per-session scratch directory so a
  failed check or a Stage 7 write-back becomes a small edit plus a re-run. Rejected again, as in the 2026-10-22 fold.
  The installed write-scope HARD RULE bans any write outside `$SITREP_REPO/$EMPLOYER/`, and an installed HARD RULE
  wins over a learning's remedy. Narrowing that rule to cover only the repo, cwd and skills home would relax a guard,
  which needs the user's explicit consent, not a folding worker's call. The re-send cost is real, so it is left open
  for the user to decide.
- **Where:** `SKILL.md` → `start` Stage 4 → *Generate spans; never hand-type them* → *Line checks strip the final
  newline first* (applies to `end` Stage 5 too).
