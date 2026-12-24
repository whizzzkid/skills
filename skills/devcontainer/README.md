# wk-devcontainer

> Use when creating or debugging a devcontainer for a Rails app (or any mise-managed project).

**Version:** `2026.12.24-232726`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | "set up devcontainer", "create devcontainer", "devcontainer not working", "bundle install fails in devcontainer", "mise tools missing in container" |
| Model-invocable | automatic on: devcontainer creation or debugging requests for mise-managed projects |

## How It Works

```mermaid
flowchart TD
    A[Audit project first] --> B[Read .buildkite/docker/compose.yml<br/>config/database.yml<br/>.ruby-version<br/>Gemfile services]
    B --> C[Write Dockerfile<br/>FROM ghcr.io/jdx/mise pinned<br/>BUNDLE_PATH env vars<br/>No PATH wiring]
    C --> D[Write docker-compose.yml<br/>context:..<br/>bundle-cache volume<br/>CONFIG__ overrides from CI<br/>depends_on healthcheck]
    D --> E[Write devcontainer.json<br/>postCreateCommand: bundle install + db:create<br/>rubyLsp.rubyVersionManager: mise]
    E --> F[Update mise.toml<br/>auto_install = true<br/>ruby version matches .ruby-version]
    F --> G[Validate: run postCreateCommand<br/>Smoke-test the running app<br/>Check common failure modes]
```

## Noteworthy

- **Check `.buildkite/docker/compose.yml` first** — it is the authoritative source for `CONFIG__` env var keys, service image versions, and SSL mode settings; copy them, don't guess.
- **Bind published ports to loopback** — `127.0.0.1:<host>:<container>`, or `forwardPorts` with nothing published;
  the short form binds every host interface, and dev-mode auth stubs then sign in anyone on the LAN.
- **Every env key beyond CI needs a reproduced reason** — stock `mysql:8.0` serves TLS, so never pre-emptively relax
  `ssl_mode`; only a reproduced error that CI's compose for the same image also overrides justifies it.
- **Never add `ENV PATH=.../shims` or `eval "$(mise activate bash)"` to the Dockerfile** — the `jdx/mise` image already configures both; manual additions cause double-activation bugs.
- **Never `COPY mise.toml` or `RUN mise install` in the Dockerfile** — use `auto_install = true` in `mise.toml` instead; tools install on first container start when the workspace bind-mounts.
- **`BUNDLE_PATH` and `BUNDLE_APP_CONFIG` must both be set** in the Dockerfile to `/usr/local/bundle`; without them the named `bundle-cache` volume is bypassed and gems reinstall on every restart.
- **The base image sets the apt list** — the minimal list holds for the `jdx/mise` base only; a slim official language
  image purges build headers, so install `build-essential libffi-dev libssl-dev libyaml-dev git curl tzdata` or native
  gems (`openssl`, `psych`) fail in post-create.
- **Take the base from the internal mirror's allowed tags** — public images fail supply-chain gates, and a mirror may
  lack a tag's `-slim` variant; probe `command -v gcc g++ make` and run a real `bundle install` before committing.
- **Private gem source → mount the host Bundler config read-only** and point `BUNDLE_USER_CONFIG` at it instead of
  forwarding a token var; Compose then resolves only a path, so nothing secret is printed.
- **Smoke-test through the real paths** — seed demo data via the app's own create path; for a sign-in flow, take the
  CSRF token from the target form and submit with `--data -L`, never `-X POST` (it re-sends POST after the redirect).
- **Seed every mock sign-in identity** — per-user demo rows for each account the dev auth stub offers, not just the
  admin; verify by signing in as a non-admin and loading a per-user page.
- **`trilogy` adapter does not need `libmysqlclient-dev`** — only the `mysql2` adapter links against libmysqlclient; adding it for trilogy is a common unnecessary dependency.
- **`MISE_TRUSTED_CONFIG_PATHS: /workspace` is required** in the compose environment — the bind mount replaces the `/workspace` directory that was trusted at image build time, so trust must be re-granted at runtime.
- **Pin the Compose project name in every teardown/rebuild command** — `devcontainer up`/VS Code create the stack under the lowercased `<basename>_devcontainer` (Compose rejects uppercase project names); a bare `docker compose -f … down` targets an empty project and silently leaves it running. Prefer the `composeProjectName` that `devcontainer up` reports; the lowercased derivation is the fallback.
- **Surface the real build error first** — `devcontainer up` hides the cause behind a generic build failure; a trace log shows it. Under Compose 5.x bake the usual cause is a filesystem entitlement for the CLI's temp features Dockerfile (prefix `BUILDX_BAKE_ENTITLEMENTS_FS=0` on the CLI call). Plain compose is a last resort only when no features are
  declared and nothing relies on `devcontainer exec` — a stack started outside the CLI lacks the labels `exec` finds
  containers by.
- **Host port held by a sibling worktree** — never edit the committed mapping or stop the other stack. A throwaway
  container on the stack's network covers ad hoc work; when hooks call `devcontainer exec`, start this worktree's stack
  with an uncommitted override that resets published ports and stamps the `devcontainer.local_folder` /
  `devcontainer.config_file` labels (remap with `ports: !override` when host access is still needed), then run the
  post-create steps by hand.
- **Guard the test suite against dev-only env overrides** — Compose `environment:` applies to every process, so an
  opt-in override also flips the test run; unset it in a test support file and prove the guard with a negative control.
  For config failures, rerun the same seed without the suspect override inside the container.
  Settle the branch before `devcontainer up` — post-create reads the live tree, so a mid-install switch breaks the bundle.
- **Prepare the test DB the way CI does** — `RAILS_ENV=test db:prepare` (or `db:reset`) loads seeds into a fresh DB
  and skews count-based tests; use CI's recipe or `db:test:prepare`.
- **Isolate parallel tests** — use separate databases and Redis instances. Run tests that change server-wide
  settings alone and verify restoration before reuse.
- **Check hook discovery** — when hooks use `devcontainer exec`, start with `devcontainer up` and verify lookup.
  Reserve `--skip-post-create` for manual provisioning that covers required lifecycle steps.
- **Do not stream startup output when Compose resolves host credentials** — prefer file-backed secrets; otherwise capture under `umask 077`, print only an exact-value-redacted copy, and verify with a canary. This covers every `devcontainer up` call (retries and trace runs too); a `tail` pipe is not redaction, and a leak already in tool output is reported to the user for rotation.
