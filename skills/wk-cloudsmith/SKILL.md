---
name: wk-cloudsmith
description: Working with Cloudsmith package registry — upload, query, and auth patterns
model: sonnet
effort: low
model-invocable: true
license: MIT
group: tools
metadata:
  author: whizzzkid
  version: "2026.12.07-225447"
  model:
    openai: gpt-5.6-terra
---

# Cloudsmith

## Raw package upload — two calls, never one multipart POST

A single multipart `-F` POST to `upload.cloudsmith.io/v1/packages/.../raw/` returns 404: that path does not exist.

### Step 1: PUT file bytes
```bash
# Returns JSON: {"identifier": "<single-use-token>"}
curl -sS --fail-with-body \
  -X PUT \
  -H "X-Api-Key: $CLOUDSMITH_API_KEY" \
  -H "Content-Type: application/octet-stream" \
  --data-binary "@/path/to/binary" \
  -o response.json \
  -w '%{http_code}' \
  "https://upload.cloudsmith.io/{ORG}/{REPO}/{package-name}"

identifier=$(jq -r '.identifier' response.json)
```

### Step 2: POST metadata
```bash
# Creates the package entry with name, version, tags
curl -sS --fail-with-body \
  -X POST \
  -H "X-Api-Key: $CLOUDSMITH_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"package_file\":\"$identifier\",\"filename\":\"$name\",\"name\":\"$name\",\"version\":\"$version\",\"tags\":\"$tags\"}" \
  "https://api.cloudsmith.io/v1/packages/{ORG}/{REPO}/upload/raw/"
```

- Tags: a **comma-separated string**, never an array (`{"tags": "{package-name},stable"}`); the API rejects arrays.
- Error bodies: use `--fail-with-body` (curl 7.76+), never `-f`/`--fail`; plain `--fail` exits before writing the body
  to the `-o` file on 4xx/5xx.

## Auth header

Use `-H "X-Api-Key: $CLOUDSMITH_API_KEY"`, NOT `Authorization: Bearer` (returns 401 or 403).

## Buildkite cloudsmith-auth plugin

`cloudsmith-auth-buildkite-plugin` ($GITHUB_ORG fork, mode: publish) exchanges a Buildkite OIDC token for a short-lived
API key and injects `CLOUDSMITH_API_KEY` (minted publish token) and `CLOUDSMITH_REPO` (repo slug, e.g. `{ORG}`).
`CLOUDSMITH_ACCOUNT` is NOT injected: set it separately or hardcode.

```yaml
plugins:
  - "ssh://git@github.com/$GITHUB_ORG/cloudsmith-auth-buildkite-plugin.git#v2.2.0":
      mode: publish
```

`Buildkite::Builder` Ruby DSL:
```ruby
plugin :cloudsmith_auth, mode: "publish"
plugin :docker_compose, run: context[:runner], env: ["CLOUDSMITH_ACCOUNT", "CLOUDSMITH_API_KEY", "CLOUDSMITH_REPO"]
```

List `CLOUDSMITH_REPO` in docker_compose's `env:` array: docker_compose forwards only listed vars, so without it the
container never receives it and the script falls back to the default.

## Bundler credentials for a Cloudsmith gem source

Bundler ignores `CLOUDSMITH_API_KEY`; it reads credentials per gem source, so derive the variable name. The export
below is for contexts handed a minted key (CI, a manually started container); an auth failure takes the HARD RULE
below instead.

- Name: the source hostname, periods → `__`, hyphens → `___`, uppercased, `BUNDLE_`-prefixed (`dl.cloudsmith.io` →
  `BUNDLE_DL__CLOUDSMITH__IO`). Value: `USERNAME:PASSWORD`, username the literal `token`:

  ```bash
  export BUNDLE_DL__CLOUDSMITH__IO="token:$CLOUDSMITH_API_KEY"
  ```

- Derive the name from the Gemfile `source` host, never from memory: a vanity or org-specific host yields a different
  variable.
- A **manually started** container does not inherit the project's provisioning export, so `bundle install` 401s there
  while project tooling works: read that script for the exact name rather than reconstructing it.
- **HARD RULE: private-source auth failure (`Authentication is required`, `Bad username or password`) → refresh, then
  forward; a missing API-key env var is never a blocker.** Bundler never reads that var, so its absence proves nothing:
  never ask the user to export a key because it is unset. Host or container, in order:
  1. **Probe by resolving, never by key lookup:** `bundle lock --print --update > /dev/null` on the host. Bundler
     checks the full source-URL key before the host key (`self[uri.to_s] || self[uri.host]`), so an empty
     `bundle config get <host>` or env var is a false negative. (Bare `--print` on an unchanged lockfile skips the
     index fetch and passes vacuously; `--update` forces it and still writes nothing — verified.)
  2. **Probe fails → refresh via the setup tool's Bundler token group.** Setup tools split registry auth into a
     CLI-login group and per-package-manager entitlement-token groups (`<registry>-bundler`, `-npm`, `-pip`, …); only
     the latter writes the user Bundler config's per-source-URL keys. List the doctor groups, run the Bundler token
     group then the install group, confirm that config's mtime moved, re-probe. (A passing login group that leaves the
     file untouched fixed nothing.)
  3. **Container → forward by name.** A container has its own Bundler config and receives only the env vars its
     compose file forwards, so refreshed host credentials never reach it alone. Export the source-URL value under the
     derived name on the host, then pass the name only (keeps the value out of argv):

     ```bash
     export BUNDLE_<HOST>="$(bundle config get --parseable '<source-url>' | sed 's/^[^=]*=//')"
     docker exec -e BUNDLE_<HOST> <container> bundle install
     ```

  - Never print the value; never export a personal API key as a `BUNDLE_*` override (it masks the unprovisioned
    token and swaps the user's identity for the project's entitlement).
  - "Unobtainable" means all three steps ran and failed; only then report a blocker or take a caller's fallback.

## Org and repo naming

This project: org (account) `{ORG}`, repo `{ORG}`, full address `{ORG}/{ORG}`.

- Upload URL for `{package-name}-linux-x64`: `https://upload.cloudsmith.io/{ORG}/{ORG}/{package-name}-linux-x64`
- Metadata API URL: `https://api.cloudsmith.io/v1/packages/{ORG}/{ORG}/upload/raw/`

## Querying packages (for tier-resolver download)

```bash
# List packages matching a name query
curl -sS \
  -H "X-Api-Key: $CLOUDSMITH_API_KEY" \
  "https://api.cloudsmith.io/v1/packages/{ORG}/{ORG}/?query=name:{pkg-name}&page_size=1"

# CDN download URL is in the response as .cdn_url
# CDN download requires basic auth (not X-Api-Key):
curl -u "$CLOUDSMITH_USER:$CLOUDSMITH_API_KEY" -fsSL -o binary "$cdn_url"
```

## DRY_RUN pattern

When `CLOUDSMITH_API_KEY` is absent, skip publish and exit 0 (local runs):

```bash
if [[ -z "$CLOUDSMITH_API_KEY" ]]; then
  echo "DRY RUN — CLOUDSMITH_API_KEY not set, skipping publish"
  exit 0
fi
```
