---
class: principle
source: learnings/skills/renovate/2026-08-20_known-broken-dep-exclusion.md
date: 2026-08-20
skill: wk-renovate
---

## Principle

Honor known exclusions before edits. A batch directive needs no second
confirmation unless the user asks for a checkpoint.

## Evidence

Agent began applying a major-version Redis client bump before the user
interrupted. The manifest had already been edited, requiring a correction.

## Resolution

The original checkpoint was superseded: highlight majors, apply exclusions
and route by eligible count. Keep compatibility checks mandatory.
