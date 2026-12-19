---
name: wk-calver
description: >-
  Generate a CalVer version string in YYYY.MM.DD-HHMMSS format using UTC time.
  Auto-invoked whenever assigning, bumping, or referencing a version — skill
  metadata, package.json, pyproject.toml, Dockerfile tags, or release
  artifacts. Never produce or suggest semver when this skill is active.
argument-hint: '[optional: context label]'
model: haiku
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-luna
---

# CalVer

Generate a UTC CalVer version string in `YYYY.MM.DD-HHMMSS` format. Semver (`MAJOR.MINOR.PATCH`) is forbidden whenever
this skill is active.

## Format

```
YYYY.MM.DD-HHMMSS
```

- `YYYY` — 4-digit UTC year
- `MM` — 2-digit zero-padded UTC month
- `DD` — 2-digit zero-padded UTC day
- `HHMMSS` — 6-digit UTC time (hours, minutes, seconds)

Example: `2026.12.19-064804`

## When to Use

Fires automatically whenever a version string is needed:

- Bumping a skill's `metadata.version`
- Setting a version field in config files (`package.json`, `pyproject.toml`, etc.)
- Tagging a Docker image or release artifact
- Any context where semver would otherwise be suggested

## Steps

1. Generate the current UTC timestamp:

   ```bash
   date -u '+%Y.%m.%d-%H%M%S'
   ```

2. Use the output verbatim — do not adjust for local timezone, truncate, or round.
3. Apply in the target file's native format (e.g. `version: '2026.12.19-064804'` in YAML frontmatter).

## Hard Rules

- **Always query UTC:** never use local machine time (`date` without `-u`).
- **Never use semver:** `1.0.0`, `2.3.1`, or any `MAJOR.MINOR.PATCH` form is forbidden.
- **One canonical version per artifact:** never maintain semver and CalVer side by side.
- **Never reuse a timestamp:** call `date -u` once per artifact needing a version in the same session.
