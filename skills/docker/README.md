# wk-docker

> Use for Linux container, Docker, Docker Compose, devcontainer, and `mise` runtime workflows. Covers image tag
> verification, runtime env forwarding, `ENTRYPOINT`/`CMD` safety, secret-safe compose output, scoped bind-mount
> permissions, safe disk cleanup, devcontainer debugging, and `mise exec --` execution.

**Version:** `2026.12.21-082123`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-docker`, Dockerfile/compose edits, devcontainer setup/debugging, `mise` tool errors |
| Model-invocable | automatic on Docker/Compose/devcontainer errors, image/env wiring, or missing/mismatched `mise` tools |

## How It Works

```mermaid
flowchart TD
    A[Container / Runtime task] --> B{Surface}
    B -->|Image / Dockerfile| C[docker manifest inspect<br/>Audit ENV & ENTRYPOINT<br/>Pin floating tags]
    B -->|Compose / Secrets| D[--log-level error & file secrets<br/>Scoped permissions only<br/>Safe prune — never volumes]
    B -->|Devcontainer| E[Audit CI config first<br/>Bind 127.0.0.1 ports<br/>Pin lowercased -p & trace errors]
    B -->|Mise runtime| F[mise --version / which<br/>Wrap with mise exec --<br/>Catch silent version drift]
```

## Key Rules

- **Verify before pinning:** run `docker manifest inspect` before every `FROM`, audit the full runtime env read set
  against forwarding lists (`ENV VAR=""` + explicit `-e` on `docker compose run`), check `ENTRYPOINT`/`CMD`, and pin
  floating tags before reaching for `--network=host`.
- **Secret-safe & scoped:** suppress verbose Compose output (`--log-level error`), never print `docker compose config`
  with interpolated secrets, and never `chmod -R` git trees for bind-mount `EACCES`.
- **Safe cleanup:** reclaim space with `docker builder prune -af` and `docker image prune -f`; **never** prune volumes.
- **Devcontainers:** audit CI config first, bind published host ports to `127.0.0.1`, guard dev-only env overrides in
  tests, pin the lowercased `<basename>_devcontainer` project name on teardown, and use `--log-level trace` (and
  `BUILDX_BAKE_ENTITLEMENTS_FS=0` for bake entitlement errors) before changing config.
- **Mise:** inspect via `mise --version`/`mise which`, always run non-interactive commands via `mise exec --`, and
  watch for silent toolchain drift against `.mise.toml` / `.tool-versions`.
