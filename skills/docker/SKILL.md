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
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# Docker, Devcontainers & Mise

Unified container and runtime guidance for Linux.

## Pre-Flight

- Verify CLI and daemon before builds/compose:
  `command -v docker >/dev/null && docker info >/dev/null 2>&1 || echo "DOCKER_UNAVAILABLE"`.
- Report daemon or registry auth errors (`authorization failed` / `ExpiredToken` → user needs registry login, e.g.
  `aws sso login`) explicitly; never start a host daemon silently.

## Image & Dockerfile Rules

- **HARD RULE — verify every tag before `FROM`:** `docker manifest inspect <image>:<tag> 2>&1`. On `no such manifest`,
  try `v` prefix or patchless tag and confirm with the user.
- **Probe base OS & toolchain:** `docker run --rm --entrypoint cat <image>:<tag> /etc/os-release` (Debian → `apt-get`,
  Alpine → `apk`). Slim official images purge build headers — probe before trusting:
  `docker run --rm <base> sh -c 'command -v gcc g++ make; dpkg -s libssl-dev'`.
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
  - `docker compose run` does **not** inherit service `environment:` — pass `-T` and `-e VAR=value` explicitly:
    `docker compose run --rm -T -e RAILS_ENV=test app ...`.
- **Debugging build failures:** read full error output, run the failing `RUN` interactively from the previous layer, and
  verify `COPY` / `COPY --from=<stage>` sources exist.
- **HARD RULE — pin floating tags before `--network=host`:** on `RUN` network/fetch errors in DinD, pin floating `FROM`
  tags to tool-version files first; `--network=host` masks the root cause.
- **Bind-mount overlay shadows `COPY`:** volume mounts (`-v <checkout>:/workdir`) replace the image filesystem under the
  mount point. Produce generated artifacts (Go embeds, codegen) in the step command (`go generate ./... && go test`),
  never via `COPY` into an overlaid path.
- **Worktree `.git` file trap:** a git worktree's `.git` is a file pointing to a host path that dangles inside a
  container (`fatal: not a git repository`). When container tools run `git`, copy to a temp standalone repo,
  `rm -f "$TMP/.git" && git -C "$TMP" init -q && git -C "$TMP" add -A && git -C "$TMP" commit -qm test`, mount `$TMP`,
  and clean up after.

### Common Exit Codes

| Code | Meaning | Code | Meaning |
|------|---------|------|---------|
| `1` | General error | `127` | Command not found |
| `17` | Build failed | `137` | OOM killed (`SIGKILL`) |
| `125` | Daemon error | `139` | Segfault (`SIGSEGV`) |

## Secrets, Permissions & Safe Cleanup

- **HARD RULE — secret-safe compose output:** pass `--log-level error` when Compose forwards credentials; never print
  `docker compose config` in agent-visible output with secrets. Prefer file-backed secrets (read-only mounts); else
  capture under `umask 077`, prove redaction with a canary, show only an exact-value-redacted copy, and delete the raw
  file on exit. Piping through `tail` is **not** redaction (only show the final JSON line after the redacted copy proves
  it value-free). If leaked, name the var so the user can rotate it.
- **Hand-started containers:** on private-registry auth failure in `docker run`, grep setup scripts for the exact env
  var name/format — never guess `<REGISTRY>_API_KEY`.
- **HARD RULE — scoped permissions only; never `chmod -R` git trees.** Recursive perms on `.git/` is a red flag. For
  bind-mount `EACCES`, grant write only on exact needed paths, use `chown <container-uid>`, or use a scratch dir outside
  the checkout.
- **Safe disk cleanup:** on `no space left on device` / `not enough free space`, inspect usage with `docker system df`
  first and confirm before pruning:

```bash
docker system df
docker builder prune -af
docker image prune -f
```

- **HARD RULE — NEVER prune volumes** (`docker volume prune`, `docker system prune --volumes`) — they hold DB and
  dependency data shared across worktrees.

## Devcontainer Rules

- **HARD RULE — audit CI config first:** read CI `compose.yml`, `config/database.yml`, `.ruby-version`, and extra
  services in `Gemfile` before writing `.devcontainer/` files. Diff dev overrides against CI; every extra override
  requires a reproduced error.
  - DB adapter: `trilogy` needs no `libmysqlclient-dev`; `mysql2` needs it.
  - Slim official base images (`ruby:<ver>-slim`) purge build headers → install baseline
    `build-essential libffi-dev libssl-dev libyaml-dev git curl tzdata` (probe `dpkg -s libssl-dev`).
  - Persist gems across restarts: `ENV BUNDLE_PATH="/usr/local/bundle"` and `ENV BUNDLE_APP_CONFIG="/usr/local/bundle"`.
  - **Private gem source:** bind-mount `$HOME/.bundle/config` read-only and set `BUNDLE_USER_CONFIG` to the mount path
    (never forward a token var; inspect key names first and drop host-path settings; `BUNDLE_*` env vars still win).
- **HARD RULE — bind every published host port to loopback:** use `127.0.0.1:<host>:<container>` in compose `ports:`,
  overrides, and `docker run -p` (or prefer `forwardPorts`). Short-form `<host>:<container>` exposes dev auth stubs on
  the LAN.
- **Guard dev-only env overrides in tests:** compose `environment:` hits test runs too — unset dev overrides in a test
  helper loaded before config reads and prove with a negative control.
- **Settle branch before `devcontainer up`:** `postCreateCommand` reads the live tree; switching branches mid-install
  swaps lockfiles underneath it.
- **Smoke-test the running app:**
  - Seed demo data through the app's own write path (model/service/seeds), never raw inserts.
  - Seed per-user data for **every** identity the dev auth stub offers (loop the stub's account list); sign in as a
    non-admin and verify a per-user page before calling the preview ready.
  - Behind sign-in → use a cookie jar (`-c`/`-b`), GET the page holding the target form and extract **that** form's
    CSRF token, and submit with `--data` + `-L` (never `-X POST`, which re-sends POST after 302).
- **HARD RULE — pin lowercased Compose project name on teardown/rebuild:** `devcontainer up` uses lowercased
  `<workspace-basename>_devcontainer` (Compose rejects uppercase; bare `-f` targets `devcontainer` and leaves the stack
  running). Use `composeProjectName` from `devcontainer up` JSON, else:

```bash
proj="$(basename "$PWD" | tr '[:upper:]' '[:lower:]')_devcontainer"
docker compose -p "$proj" ps
docker compose -p "$proj" -f .devcontainer/docker-compose.yml down
```

- **Sibling worktree port clashes:** never edit committed ports or stop the sibling stack. Attach a throwaway container
  to `${proj}_default` with no published ports — or, if hooks/scripts call `devcontainer exec`, start this worktree's
  stack with an uncommitted external override using `ports: !reset []` (or
  `ports: !override ["127.0.0.1:<free>:<container>"]`) + `devcontainer.local_folder` and `devcontainer.config_file`
  labels, run `postCreateCommand` manually, and verify `devcontainer exec --workspace-folder . true` (and confirm
  declared features exist).
- **HARD RULE — trace opaque build errors first:** rerun `devcontainer up --log-level trace` (redacted) before changing
  config. On bake fs-entitlement errors (`--allow=fs.read=...`), prefix `BUILDX_BAKE_ENTITLEMENTS_FS=0`
  (`COMPOSE_BAKE=false` does not help). **Grep hooks/scripts for `devcontainer exec` before any plain-compose
  fallback** — any hit means fix the build, never fall back to plain `docker compose up`.

### Top Devcontainer Failure Modes

- **Test DB seeded unexpectedly:** `RAILS_ENV=test bin/rails db:prepare` (and `db:reset`) runs `db/seeds.rb` → use CI's
  recipe (`db:drop db:create db:migrate`) or `bin/rails db:test:prepare` (no seeds).
- **Config YAML masked by env:** `CONFIG__<SECTION>__<KEY>` outranks YAML → list names only
  (`env | cut -d= -f1 | command grep '^CONFIG__'`), re-run with `env -u <VAR>` to isolate.
- **`mysql:8.0` SSL errors:** stock `mysql:8.0` generates TLS certs on start → never pre-emptively downgrade to
  `preferred`; reproduce the exact error first and check CI compose.
- **Manual `docker run` / `exec` Bundler 401:** hostname-derived `BUNDLE_<HOST>` isn't inherited from provisioning →
  export in the same shell or forward via `docker exec -e <NAME>`.

## Mise Runtime Management

- **Diagnose before assuming uninstalled:** `mise --version`, `mise ls`, `mise which <tool>`, `mise where <tool>`,
  `mise current`, `mise doctor`. Key subcommands: `mise ls-remote <tool>`, `mise env`, `mise install`,
  `mise use <tool>@<exact-ver>` (never `latest`/`lts`), `mise trust`.
- **Non-interactive shells:** apply `mise exec -- <cmd>` consistently across **all** commands in repos with `.mise.toml`
  or `.tool-versions`, not just commands that previously failed (never `eval "$(mise activate bash)"`).
- **Recognize silent toolchain drift (system `$PATH` != pinned version):**
  - Go: `compile: version "goX.Y" does not match go tool version "goA.B"`
  - Node: `The engine "node" is incompatible with this module` (or syntax errors on pinned features)
  - Python: `SyntaxError` on pinned features; `pip` resolving wheels for wrong ABI
  - Ruby: `Your Ruby version is X, but your Gemfile specified Y`
- **Container wiring:** set `MISE_TRUSTED_CONFIG_PATHS: /workspace` in compose env and `[settings] auto_install = true`
  in `mise.toml`; match `.ruby-version` / language version files exactly.
