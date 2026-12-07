# wk-learn

> Post-completion learning capture for any wk-* skill. Writes a structured learning file for later distillation via wk-sharpen.

**Version:** `2026.12.07-231004`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `wk-learn <skill-name>` or `wk-learn scan` |
| Model-invocable | automatic on: end of any wk-* skill run (called by skill's Post-Completion step) |

## How It Works

```mermaid
flowchart TD
    A[Skill run completes] --> B{$WK_SKILLS_HOME set?}
    B -- No --> C[Tell user to set variable — stop]
    B -- Yes --> D{wk-learn scan?}
    D -- Yes --> E[Resolve runtime transcript provider]
    E --> F[Extract interruption signals: stop-words, denials, corrections]
    F --> G[Classify each by affected skill]
    G --> H[Write one learning file per finding]
    D -- No --> I[Reflect through 4 lenses: wrong, missing, worked, surprised]
    I --> J{Any notable findings?}
    J -- No --> K[Skip — routine run, nothing to write]
    J -- Yes --> L[Write $WK_SKILLS_HOME/learnings/skills/SKILL-NAME/DATE_slug.md]
    H --> M[Deduplicate against existing learnings]
    M --> N[Report summary]
    L --> O[Signal: distill with wk-sharpen when ready]
    click O href "https://github.com/whizzzkid/skills/blob/main/skills/sharpen/README.md" _blank
```

## Noteworthy

- **Not every run produces a learning:** If all four reflection lenses (wrong, missing, worked, surprised) are empty, no file is written — avoiding noise in the learnings directory.
- **User-supplied fixes are captures:** a remediation command or instruction the user gives for a failure is recorded
  even when not phrased as a correction, and a tool or environment fix routes to that tool's skill so the next failure of
  that class loads it.
- **Scan mode is runtime-aware:** `wk-learn scan` uses the active runtime's
  transcript provider when available. With no matching session transcript, it
  scans current-conversation history and labels the result degraded rather than
  falsely reporting zero interruptions.
- **HARD RULE — root-cause provenance:** when a learning names a deterministic artifact (hook, script, CI check, linter, generator), the frontmatter carries `verified-against-source: <yes | no | n/a>` and an unconfirmed mechanism is marked `(unverified — inferred from symptom)`. A workaround that works is not evidence for the mechanism it avoided, so an unmarked guess would otherwise reach [`wk-sharpen`](../sharpen/README.md) with the authority of a finding.
- **HARD RULE — strip incident-specific tokens:** Learning files must not contain session IDs, transcript paths, exact timestamps, or verbatim user prose naming third parties. The principle is distilled, not the incident.
- **Deduplication before write:** Scan mode checks for existing `(skill, slug)` files including `.learned.md` archives. Duplicate findings append a `## Additional evidence` bullet rather than creating a parallel file.
- **`.learned.md` extension signals absorption:** After [`wk-sharpen`](../sharpen/README.md) distills a learning into a skill, the owning skill renames the file from `.md` to `.learned.md` so it is never re-processed.
- **Feeds batch distillation:** Learnings accumulate during the day and are batch-distilled when [`wk-sharpen`](../sharpen/README.md) runs on unprocessed files.
- **HARD RULE — a new learning stays untracked, never `git add`ed:** it ends in `.md`, never `.learned.md` (which marks an already-distilled file and is skipped by [`wk-sharpen`](../sharpen/README.md)); confirm the path matches `<YYYY-MM-DD>_<slug>.md`. The pre-commit filename hook accepts only the `.learned.md` form, so the repo deliberately keeps undistilled learnings out of history — the distillation pass is what renames and commits them, and a "clean tree" check must treat the untracked file as expected state.
