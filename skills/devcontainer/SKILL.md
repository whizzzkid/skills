---
name: wk-devcontainer
description: >
  Use when creating or debugging a devcontainer for a Rails app (or any
  mise-managed project) — generates Dockerfile, docker-compose.yml, and
  devcontainer.json with correct mise, Bundler, MySQL, and Redis wiring.
  Trigger phrases: "set up devcontainer", "create devcontainer", "devcontainer
  not working", "bundle install fails in devcontainer", "mise tools missing in
  container".
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: tools
metadata:
  author: whizzzkid
  version: "2026.12.23-095315"
  model:
    openai: gpt-5.6-terra
---

# wk-devcontainer

Create or debug a `.devcontainer/` setup for a mise-managed Rails app.

## When to Use

- Setting up a new devcontainer from scratch
- Debugging broken mise tool resolution, Bundler cache, MySQL/Redis connectivity
- After `postCreateCommand` fails or tools are missing in the container

## Step 1: Audit the project first

**HARD RULE: Check CI compose before writing any config.** Project already
demonstrates the correct Docker override pattern.

```bash
cat .buildkite/docker/compose.yml   # authoritative for CONFIG__ overrides
cat config/database.yml             # which keys drive DB connection
cat .ruby-version                   # pin this exactly in mise.toml
grep -E "redis|sidekiq|elasticsearch" Gemfile | head -10  # extra services needed
```

- Read all four.
- CI compose → exact image versions, service names, `CONFIG__` keys. Copy them, don't guess.
- **Diff the dev compose env against CI before writing any override.** Each key (or value) the dev file adds beyond CI
  for the same image needs a reproduced error as its reason, never a premise. (Copied "the image lacks X" comments
  are how a false premise weakens a guard.)
- DB adapter in `Gemfile`: `trilogy` → no `libmysqlclient-dev` needed; `mysql2` → needs it.
- **The base image sets the apt list.** The minimal list in the templates holds only for the `jdx/mise` base. A slim
  official language image (`ruby:<ver>-slim`) purges its build headers after compiling Ruby, so a native-extension gem
  (`openssl`, `psych`) fails in `postCreateCommand` → install the baseline
  `build-essential libffi-dev libssl-dev libyaml-dev git curl tzdata`. Probe a base before trusting it:
  `docker run --rm <base> dpkg -s libssl-dev`.
- **Pick the base from the internal mirror's allowed tags, never a public one.** Supply-chain gates block external
  images, so a public base that skips a registry login fails review. Grep the mirror config (or a sibling repo's
  compose/Dockerfile) for the exact `<registry>/<image>:<tag>`; a mirror may carry full version tags but not their
  `-slim` variant. Document the registry login in the README.
- **Probe the whole toolchain, never infer it from one tool.** A full image can ship `gcc` and `-dev` headers yet lack
  `g++` or `make`: `docker run --rm <base> sh -c 'command -v gcc g++ make'`, then a real `bundle install` against the
  lockfile (credentials mounted read-only) before committing.

## Steps 2-4: Write the config files

See [references/config-templates.md](references/config-templates.md) for
complete Dockerfile, docker-compose.yml, and devcontainer.json templates with
key decisions and HARD RULEs (no manual PATH/shim wiring, no COPY mise.toml,
no env var the app conditionally defaults).

**HARD RULE: bind every published host port to loopback.** Write `127.0.0.1:<host>:<container>` in every compose
`ports:` entry, override, and `docker run -p`; prefer `forwardPorts` (publishes nothing). The short form
`<host>:<container>` binds all host interfaces, and dev-mode auth stubs (mock admin, passwordless sign-in) then sign in
anyone on the LAN.

- **Important — a dev-only `environment:` override ships with a test-suite guard.** Compose env reaches every process
  in the container regardless of app env, so an opt-in override (feature flag, config-source var) also flips the test
  run — specs can reach the network. Unset the vars in a test support file loaded before any config read, document it,
  and prove it with a negative control (guard removed → specs fail).
- **Settle the branch before `devcontainer up`.** Switching mid-install swaps the live lockfile; rerun post-create.
- **Important:** hooks using `devcontainer exec` → start with `devcontainer up`, not plain Compose (missing labels).
  For manual provisioning only, use `--skip-post-create` and perform required skipped lifecycle steps yourself.
  Verify with `devcontainer exec --workspace-folder . true`. For port conflicts see the labeled override below.

**HARD RULE: Never stream `devcontainer up` output when Compose interpolates a
host credential** — some CLI versions print the resolved Compose model. Enumerate
host vars Compose references first; prefer file-backed secrets; else `umask 077`,
capture output to a temp file, show only an exact-value-redacted copy, delete the raw
capture on exit, and prove it with a canary. Direct startup with a forwarded
credential is a blocker.

- **Important:** the rule covers every `devcontainer up` call in any section — first run, retry, `--log-level trace`
  — and any `environment:` entry forwarding a host var (`KEY: ${KEY:-}`) counts. Piping through `tail` is not the
  redaction step: the final JSON line (outcome + compose project name) is safe to show only after the redacted copy
  proves it value-free.
- Raw output already reached tool output → tell the user a secret was written to local tool output (and which var),
  so they can rotate it.
- **Private gem source → mount the host's Bundler config file, never forward a token var.** Bind-mount the host's
  `$HOME/.bundle/config` read-only and set `BUNDLE_USER_CONFIG` to the mount path. Compose then interpolates only a path, so
  no credential reaches the printed model or the container env. `BUNDLE_*` env vars (the Dockerfile's `BUNDLE_PATH`)
  still beat that global file. List its key names first (never values) and drop any host-path setting it carries.

**Mise profiles (optional):** keep host `mise.toml` lean; add container-only
tools via `mise.devcontainer.toml` + `MISE_PROFILE: devcontainer` in compose.

## Step 5: Update mise.toml

Add to the project's `mise.toml`:

```toml
[settings]
auto_install = true   # install tools on container start, no COPY+install at build time

[tools]
ruby = "3.4.7"   # must match .ruby-version exactly
```

Ruby version must match `.ruby-version` exactly → mismatch causes Bundler
lockfile platform conflicts.

## Parallel test shards

- Give each shard its own test database and Redis instance. Verify the effective endpoints before running together;
  database names do not isolate Redis keys.
- Run tests changing server-wide settings (e.g. MySQL `super_read_only`) alone on a dedicated test server or
  after all other clients finish. Restore and verify the original settings before reusing the server.

## Smoke-test the running app

- **Seed demo data through the app's own write path** (model create method, service, or seeds), never raw inserts or
  hand-picked associations. Data attached to the wrong model renders as a 500, not as a seeding error.
- **Seed per-user data for every identity the dev auth stub offers**, never only the admin. Read the mock-account list
  from the stub's own controller or config and loop over it; then sign in as a non-admin account and fetch a per-user
  page before calling the preview ready. (An account switcher lets the user be anyone; an empty list reads as a bug.)
- **App behind sign-in → script the real form flow with a cookie jar** (`-c`/`-b`):
  - GET the page that holds the target form and take the CSRF token from **that** form. Per-form tokens differ, so a
    token taken from another form on the page is rejected.
  - Submit with `--data` and `-L`, never `-X POST` (`wk-curl` → *Redirects*). `-X` re-sends POST after the 302, and a
    sign-in strategy's request phase rejects that re-sent POST.

## Teardown / rebuild the stack

**HARD RULE: pin the Compose project name in every teardown/rebuild command.**
`devcontainer up` and VS Code "Reopen in Container" create the stack under
project `<workspace-folder-basename>_devcontainer`, **lowercased** (Compose rejects uppercase
project names, so an unlowered `-p` fails on a mixed-case worktree directory). A bare `docker compose -f
.devcontainer/docker-compose.yml down` defaults the project to the compose
file's parent-directory basename (`devcontainer`) → targets an empty project and
silently leaves the real stack running.

- Take `-p` from `composeProjectName` in `devcontainer up`'s final JSON line when that output is at hand (the CLI's
  own name); the lowercased derivation below is the fallback. Never a raw `basename "$PWD"` (keeps uppercase).

```bash
proj="$(basename "$PWD" | tr '[:upper:]' '[:lower:]')_devcontainer"
docker compose -p "$proj" ps                                          # verify target before acting
docker compose -p "$proj" -f .devcontainer/docker-compose.yml down    # stop (add -v to drop volumes)
docker compose -p "$proj" -f .devcontainer/docker-compose.yml build   # rebuild
```

### Host port already bound by a sibling worktree

Two worktrees of one project publish the same host port, so the second stack
cannot start. A published port exists only for **host** access —
container-to-container traffic uses the Compose network — so a task that merely
needs to run inside the project environment does not need one.

Attach a throwaway container to the running stack's network and named volumes,
publishing nothing:

```bash
proj="$(basename "$PWD" | tr '[:upper:]' '[:lower:]')_devcontainer"
docker network ls; docker volume ls          # resolve real names before running
docker run --rm -it \
  --network "${proj}_default" \
  -v "${proj}_bundle:/usr/local/bundle" \
  -v "$PWD:/workspace" -w /workspace \
  <app-image> bash
```

- Read the network and volume names off the running stack; the `_default` suffix
  and volume prefixes follow the **pinned project name**, not the compose file's
  directory.
- Never resolve this by editing the committed port mapping — that breaks the other
  worktree and lands an unrelated diff. Never stop the other worktree's stack.

**Very important — hooks or scripts call `devcontainer exec` → the throwaway container is not enough.** Grep them
first (a pre-commit hook that falls back to `devcontainer exec` counts).
`devcontainer exec` finds its container only by the `devcontainer.local_folder` + `devcontainer.config_file` labels
(exact path match off Windows), which neither a throwaway nor a hand-started compose container carries — hooks then
fail with "Dev container not found". Start this worktree's own stack with an **uncommitted** override, kept outside
the tree, that resets every published port and stamps both labels:

```yaml
services:
  <service>:                 # devcontainer.json "service"; reset ports on every service that publishes one
    ports: !reset []
    labels:
      devcontainer.local_folder: <absolute workspace path>
      devcontainer.config_file: <absolute workspace path>/.devcontainer/devcontainer.json
```

```bash
docker compose -p "$proj" -f .devcontainer/docker-compose.yml -f <override.yml> up -d
```

- Host access still needed → remap instead of reset:
  `ports: !override ["127.0.0.1:<free host port>:<container port>"]` (loopback HARD RULE).
- Then run the `postCreateCommand` steps by hand (only `devcontainer up` runs them) and prove the lookup with
  `devcontainer exec --workspace-folder . true` before relying on any hook.
- Features declared → plain compose never applies the CLI's features overlay; confirm the tools the hooks need exist in
  the container before trusting a hook's result.

## `devcontainer up` fails at the image build

**HARD RULE: surface the real build error before changing config.** The CLI reports only
"An error occurred building the Docker Compose images"; never guess from that line.

- Rerun with `devcontainer up --log-level trace` (capture under the credential rule above) and grep the capture for
  `privileges` / `error`, or rerun the generated compose overlay command from the trace by hand.
- **Important:** `additional privileges requested: pass "--allow=fs.read=<tmp>/Dockerfile-with-features"` → Compose
  5.x builds via buildx bake, which gates reads outside the build context; the CLI writes its features Dockerfile to a
  temp dir. `COMPOSE_BAKE=false` does not help — never try it first. Set `BUILDX_BAKE_ENTITLEMENTS_FS=0` (buildx's
  documented opt-out) in the CLI's own process env and retry:
  `BUILDX_BAKE_ENTITLEMENTS_FS=0 devcontainer up --workspace-folder .` (`devcontainer.json` env keys reach the
  container, never the host-side build).
- **Plain compose is a last resort, never a substitute.** Grep hooks and scripts for `devcontainer exec` first;
  any hit → fix the build, never fall back (see startup label check above).
- Still failing, no features declared (the overlay adds nothing), and nothing relies on `devcontainer exec` → bring
  the stack up with plain `docker compose -p "$proj" -f .devcontainer/docker-compose.yml up -d`, run the
  `postCreateCommand` script by hand, and enter via `docker compose -p "$proj" exec` or
  `devcontainer exec --container-id <id>`.

## Common Mistakes

| Symptom | Root cause | Fix |
|---------|-----------|-----|
| `ruby: command not found` in postCreateCommand | Manual `ENV PATH` or `mise activate` line missing (old pattern) — or jdx/mise image version predates built-in activation | Upgrade to `ghcr.io/jdx/mise:2026.5.6+`; remove manual PATH/activate lines |
| Gems reinstall on every restart | `BUNDLE_PATH` not set in Dockerfile; named volume bypassed | Add `ENV BUNDLE_PATH="/usr/local/bundle"` and `ENV BUNDLE_APP_CONFIG="/usr/local/bundle"` |
| `SSL is required but the server doesn't support it` | Server image really serves no TLS (stock `mysql:8.0` does: it generates certs on first start) | Never pre-emptive: reproduce this exact error first. CI's compose runs the same image with no override → the premise is false; fix the client config. `preferred` only for a reproduced error that CI also overrides |
| `mise.toml is not trusted` | Bind mount replaces the `/workspace` that was trusted at build time | Set `MISE_TRUSTED_CONFIG_PATHS: /workspace` in compose environment |
| Build fails: file not found during COPY | `context: .devcontainer` instead of project root | Set `context: ..` on the app build |
| DB connection uses `localhost` | Service hostname confusion | Use `db` (service name) as MySQL host inside Compose network |
| Tools silently absent | `auto_install = true` missing from `mise.toml` | Add `[settings] auto_install = true` |
| Dependency install fails on registry `401` in a fresh container | Expired package-registry credential; the provisioning script treats the registry as the only source | Not a hard stop — refresh, then forward the host credential by name (`wk-cloudsmith` → private-source auth HARD RULE); still unobtainable → seed the dependency volume from a sibling container's volume on the same daemon and install offline (`wk-docker` → *Seed a Dependency Volume from a Sibling*) |
| `down` reports success but containers stay up | Teardown used bare `-f` with no `-p` → empty/wrong project | Pin `-p` to the lowercased `<basename>_devcontainer` to match `devcontainer up`/VS Code |
| Startup output contains a host credential | CLI printed the interpolated Compose model | Use file-backed secrets, or capture under `umask 077` and print only an exact-value-redacted copy; already leaked → tell the user which var, so they can rotate it |
| A published dev port answers from another host on the LAN | Short-form `<host>:<container>` mapping binds all interfaces | Rewrite as `127.0.0.1:<host>:<container>` (or drop it for `forwardPorts`) |
| `port is already allocated` bringing the stack up | A sibling worktree's stack of the same project already publishes that host port | Attach a throwaway container to the running stack's network and volumes with nothing published; hooks use `devcontainer exec` → ports-reset + labels override instead — *Host port already bound by a sibling worktree* |
| `bundle install` 401s in a manually-started container or a later `devcontainer exec` session | Bundler credentials come from a hostname-derived `BUNDLE_<HOST>` var the provisioning script exports in its own shell; neither a manual `docker run` nor a later `exec` session inherits it | Export it in the same command shell, or forward the host's refreshed value by name (`docker exec -e <NAME>`; `wk-cloudsmith` → *Bundler credentials for a Cloudsmith gem source*) |
| `devcontainer up` fails "building the Docker Compose images" while a plain base build succeeds | Compose bake requests an fs entitlement for the CLI's temp features Dockerfile | Trace-log the real error, prefix `BUILDX_BAKE_ENTITLEMENTS_FS=0` on the CLI call; plain compose only when nothing uses `devcontainer exec` — *`devcontainer up` fails at the image build* |
| `devcontainer exec` finds no container; hooks that shell into it fail | Stack was started by plain `docker compose`, which never sets the CLI's `devcontainer.local_folder` / `config_file` labels | Fix the build and bring it up via `devcontainer up`; port clash only: stamp both labels in a compose override; ad hoc only: `devcontainer exec --container-id <id>` |
| Test counts / uniqueness fail on a freshly prepared test DB | `RAILS_ENV=test bin/rails db:prepare` (and `db:reset`) runs `db/seeds.rb` whenever it initializes a DB (seeding defaults on for the primary config in every env) | Mirror CI's test-DB recipe (e.g. `db:drop db:create db:migrate`) or `bin/rails db:test:prepare` (purge + schema load, no seeds) |
| An untouched spec that reads the real config file fails only inside the container | Compose exports a `CONFIG__<SECTION>__<KEY>` override, which the config library ranks above the YAML file | List names only (`env \| cut -d= -f1 \| command grep '^CONFIG__'`, never values), re-run with `env -u <VAR>`; passes → record the override in the PR test plan, not as a regression |
| `openssl` (or `psych`) native extension fails in `postCreateCommand` | Slim official base image purged its build headers | Install the slim-image apt baseline (Step 1); probe the base with `dpkg -s libssl-dev` |
| `GemNotFound` right after `postCreateCommand`'s `bundle install` | Branch switched while post-create was installing; the lockfile changed mid-install | Settle the branch first; re-run post-create after any switch |

## Post-Completion

Invoke `wk-learn devcontainer`.
