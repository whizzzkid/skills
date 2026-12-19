# wk-calver

> Generate a CalVer version string in `YYYY.MM.DD-HHMMSS` format using UTC time. Replaces semver across skill
> metadata, configs, Docker tags, and release artifacts.

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-calver [context label]` |
| Model-invocable | automatic on any version assignment — skill metadata, `package.json`, `pyproject.toml`, Docker tags, release artifacts |

## How It Works

```mermaid
flowchart TD
    A[Version needed] --> B[Run: date -u '+%Y.%m.%d-%H%M%S']
    B --> C[Use output verbatim]
    C --> D{Context}
    D -->|SKILL.md metadata| E["metadata:<br/>  version: 'YYYY.MM.DD-HHMMSS'"]
    D -->|package.json / pyproject.toml| F["version: 'YYYY.MM.DD-HHMMSS'"]
    D -->|Dockerfile tag| G["image:YYYY.MM.DD-HHMMSS"]
    D -->|Multiple artifacts| H["Call date -u once per artifact<br/>Never reuse a timestamp"]
```

## Noteworthy

- **Semver is forbidden** — `1.0.0`, `2.3.1`, or any `MAJOR.MINOR.PATCH` form must not be produced or suggested.
- **Always UTC** — `date` without `-u` produces non-reproducible timestamps across timezones.
- **Never reuse a timestamp** — invoke `date -u` separately for each artifact versioned in the same session.
- **Integrations** — pairs with [`wk-docker`](../docker/README.md) for image tags and [`wk-commit`](../commit/README.md)
  when bumping skill or artifact versions.
