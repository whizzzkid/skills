---
name: wk-docker
description: >-
  Use for Linux container, Docker, Docker Compose, devcontainer, and mise
  runtime workflows. Covers image tag verification, runtime env forwarding,
  ENTRYPOINT/CMD, secret-safe compose output, scoped bind-mount permissions,
  safe disk cleanup, devcontainer debugging, and mise exec execution.
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: tools
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# Docker, Devcontainers & Mise

Unified container and runtime guidance for Linux.

## Pre-Flight

- Verify CLI and daemon before builds/compose:
  `command -v docker >/dev/null && docker info >/dev/null 2>&1 || echo "DOCKER_UNAVAILABLE"`.
- Report daemon or registry auth errors explicitly; never start a host daemon silently.

## Image & Dockerfile Rules

- **HARD RULE — verify every tag before `FROM`:** `docker manifest inspect <image>:<tag> 2>&1`. On `no such manifest`,
  try `v` prefix or patchless tag and confirm with the user.
- **Probe base OS & toolchain:** check `/etc/os-release` (`apt-get` vs `apk`). Slim official images purge build headers
  — probe before trusting: `docker run --rm <base> sh -c 'command -v gcc g++ make; dpkg -s libssl-dev'`.
- **ENTRYPOINT / CMD awareness:**
  - Custom `ENTRYPOINT` wraps `sh -c '...'` → add `ENTRYPOINT []` after installing tools and verify
    `docker run --rm <image> sh -c 'echo works'`.
  - Before editing `entrypoint.*`/`run.*`/`start.*`, confirm Dockerfile invokes it:
    `grep -E '^(ENTRYPOINT|CMD)' Dockerfile`.
- **HARD RULE — full runtime env forwarding audit:**
  - Declare every entrypoint env var with `ENV VAR=""` before `ENTRYPOINT`/`USER`.
  - Compose/CI forward only explicitly listed vars — unlisted vars are silently absent. Grep full runtime call graph
    (`ENV[`, `ENV.fetch`, `os.environ`, `process.env`, `$VAR`), diff against forwarding lists across compose files, and
    flag gaps. Never use host SHA as proxy for container artifact SHA.
  - `docker compose run` does **not** inherit service `environment:` — pass `-e VAR=value` explicitly.
- **HARD RULE — pin floating tags before `--network=host`:** on `RUN` network/fetch errors in DinD, pin floating `FROM`
  tags to tool-version files first; `--network=host` masks the root cause.

### Common Exit Codes

| Code | Meaning | Code | Meaning |
|------|---------|------|---------|
| `1` | General error | `127` | Command not found |
| `17` | Build failed | `137` | OOM killed (`SIGKILL`) |
| `125` | Daemon error | `139` | Segfault (`SIGSEGV`) |

## Secrets, Permissions & Safe Cleanup

- **HARD RULE — secret-safe compose output:** pass `--log-level error` when Compose forwards credentials; never print
  `docker compose config` in agent-visible output with secrets. Prefer file-backed secrets (read-only mounts); else
  capture under `umask 077`, show only an exact-value-redacted copy, delete raw file on exit. If leaked, name the var
  so user can rotate it.
- **Hand-started containers:** on private-registry auth failure in `docker run`, grep setup scripts for the exact env
  var name/format — never guess `<REGISTRY>_API_KEY`.
- **HARD RULE — scoped permissions only; never `chmod -R` git trees.** For bind-mount `EACCES`, grant write only on
  exact needed paths, use `chown <container-uid>`, or use a scratch dir outside the checkout.
- **Safe disk cleanup:** on `no space left on device` / `not enough free space`:

```bash
docker system df
docker builder prune -af
docker image prune -f
```

- **HARD RULE — NEVER prune volumes** (`docker volume prune`, `docker system prune --volumes`) — they hold DB and
  dependency data shared across worktrees.

## Devcontainer Rules

- **HARD RULE — audit CI config first:** read CI compose, DB config, and version files before writing `.devcontainer/`
  files. Diff dev overrides against CI; every extra override requires a reproduced error.
- **HARD RULE — bind every published host port to loopback:** use `127.0.0.1:<host>:<container>` in compose `ports:`,
  overrides, and `docker run -p` (or prefer `forwardPorts`). Short-form `<host>:<container>` exposes dev auth stubs on
  the LAN.
- **Guard dev-only env overrides in tests:** compose `environment:` hits test runs too — unset dev overrides in a test
  helper loaded before config reads and prove with a negative control.
- **Settle branch before `devcontainer up`:** `postCreateCommand` reads the live tree; switching branches mid-install
  swaps lockfiles underneath it.
- **HARD RULE — pin lowercased Compose project name on teardown/rebuild:** `devcontainer up` uses lowercased
  `<workspace-basename>_devcontainer` (Compose rejects uppercase; bare `-f` targets `devcontainer` and leaves the stack
  running). Use `composeProjectName` from `devcontainer up` JSON, else:

```bash
proj="$(basename "$PWD" | tr '[:upper:]' '[:lower:]')_devcontainer"
docker compose -p "$proj" ps
docker compose -p "$proj" -f .devcontainer/docker-compose.yml down
```

- **Sibling worktree port clashes:** never edit committed ports or stop the sibling stack. Attach a throwaway container
  to `${proj}_default` with no published ports — or, if hooks call `devcontainer exec`, use an uncommitted external
  override with `ports: !reset []` + `devcontainer.local_folder` and `devcontainer.config_file` labels.
- **HARD RULE — trace opaque build errors first:** rerun `devcontainer up --log-level trace` (redacted) before changing
  config. On bake fs-entitlement errors (`--allow=fs.read=...`), prefix `BUILDX_BAKE_ENTITLEMENTS_FS=0`
  (`COMPOSE_BAKE=false` does not help). Plain `docker compose up` is a last resort only when nothing calls
  `devcontainer exec`.

## Mise Runtime Management

- **Diagnose missing tools before assuming uninstalled:** `mise --version`, `mise ls`, `mise which <tool>`,
  `mise current`, `mise doctor`.
- **Non-interactive shells:** always prefix commands with `mise exec -- <cmd>` when `.mise.toml` or `.tool-versions`
  is present (never `eval "$(mise activate bash)"`).
- **Recognize silent toolchain drift:** system tool on `$PATH` differs from pinned version (Go stdlib mismatch, Node
  engine/syntax error, Python ABI/syntax error, Ruby Gemfile mismatch) → wrap every invocation in `mise exec --`.
- **Container wiring:** set `MISE_TRUSTED_CONFIG_PATHS: /workspace` in compose env and `[settings] auto_install = true`
  in `mise.toml`; match language version files exactly.
