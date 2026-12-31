---
name: wk-buildkite
description: >-
  Use when working with Buildkite CI — checking build status, investigating
  failures, viewing job logs, or monitoring builds after push. Activates on
  Buildkite URLs or `bk` CLI operations. Use this instead of GitHub tools for
  CI status.
allowed-tools:
  # Read-only bk commands
  - "Bash(bk build view:*)"
  - "Bash(bk build list:*)"
  - "Bash(bk build watch:*)"
  - "Bash(bk build download:*)"
  - "Bash(bk job list:*)"
  - "Bash(bk job log:*)"
  - "Bash(bk artifacts list:*)"
  - "Bash(bk artifacts download:*)"
  - "Bash(bk agent list:*)"
  - "Bash(bk agent view:*)"
  - "Bash(bk pipeline list:*)"
  - "Bash(bk pipeline view:*)"
  - "Bash(bk pipeline validate:*)"
  - "Bash(bk auth status:*)"
  - "Bash(bk cluster list:*)"
  - "Bash(bk cluster view:*)"
  - "Bash(bk organization list:*)"
  - "Bash(bk config list:*)"
  - "Bash(bk config get:*)"
  - "Bash(bk version:*)"
  - AskUserQuestion
model: sonnet
effort: medium
model-invocable: true
user-invocable: true
license: MIT
group: tools
metadata:
  author: whizzzkid
  version: "2026.12.31-224836"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-1.5
---

# Buildkite

Use the `bk` CLI for all CI tasks instead of GitHub tools.

## Pre-flight

- **HARD RULE: investigate only your own branches.** Verify the branch is one you created before debugging; unfamiliar →
  stop:
  ```bash
  gh pr view "$PR" --json headRefName,author --jq '.headRefName + " (@" + .author.login + ")"'
  ```
- **HARD RULE:** Use the local `bk` CLI for every inspection — never `npx` or `WebFetch` on Buildkite URLs when `bk` is
  available. Verify once: `command -v bk >/dev/null || { echo "bk CLI not on PATH"; exit 1; }`
- **HARD RULE:** Before any `bk` command, verify auth: `bk build view -p <pipeline> -b main --json 2>&1 | head -3`.
- **HARD RULE: strip warning prefix on every `--json | jq` pipe** — `grep -v '^Warning:'`.
- URL pasted → parse pipeline/build from path, use `bk build view`. Specific build → positional:
  `bk build view -p <pipeline> <build-number> --json`. On `bk build view`, `-b` = `--branch`; on `bk job log`, `-b` =
  `--build-number`.
- Pipeline slug: `bk build view --json 2>&1 | jq -r '.pipeline.slug'`. Build URL: `jq -r '.web_url'`; use `-w`/`--web`
  only when the user explicitly asks to open the browser.
- Downloads: write to `/tmp/agent/buildkite/<build_number>/<job_id>/<filename>`; `mkdir -p` first.

## Auth errors

Any `bk` command returning 401/403/scope-missing/`Error: GET https://api.buildkite.com` → **stop**; tell the user to run
`bk auth login`. Never configure auth, create tokens, or extract tokens from config for curl workarounds. Exception:
`Mutation operations are not allowed` is NOT a stop-case → try `bk build rebuild` first. ≥2 consecutive rebuilds with
identical error → classify as infra-side, stop diagnosing.

## Checking build status

```bash
bk build view -p <pipeline> -b <branch> --json 2>&1 | grep -v '^Warning:' | \
  jq '{number: .number, state: .state, finished: .finished_at, \
       jobs: [.jobs[] | select(.state | IN("failed","broken","canceled","timed_out")) | \
              {name: .name, state: .state, exit_status: .exit_status}]}'
```

- Current branch: canonical query above. Specific build: positional build number, filter `.type == "script"` jobs.
- **Rollup is not per-job evidence** — use per-job view for specific job claims:
  ```bash
  bk build view -p <pipeline> <build-number> --json 2>&1 | grep -v '^Warning:' | \
    jq -r --arg s '<step-name>' '.jobs[] | select(.name // "" | test($s)) | "\(.name) \(.state) exit=\(.exit_status)"'
  ```
- **No matching job = unwired gate, not a pass.** Guard name with `// ""` (null-named jobs abort `test()`). Count 0 →
  grep repo for wiring, report unwired.
- States: [references/build-job-states.md](references/build-job-states.md). `broken` jobs are almost never root cause —
  investigate `failed` first.
- Upstream step status inside a build: `buildkite-agent step get "outcome" --step "<step-key>"`
  (`passed|failed|soft_failed|timed_out|broken`); never use sentinel files or artifact searches as proxies (crash before
  cleanup → no signal).

## HARD RULE: never predict build outcomes

Never state a build will pass without fetching the actual result. After every push, fetch and report state.

## Investigating failures

**HARD RULE: check branch currency before diagnosing failures** — `git rev-list --count origin/main..HEAD`; branch
behind main → sync first, rebuild second.

1. Overall status → canonical query (failed, broken, canceled, timed-out jobs).
2. Fetch + analyze logs: `bk job log <job-uuid> -p <pipeline> -b <build-number> --no-timestamps 2>&1`. Raw REST logs →
   strip ANSI escapes AND `_bk;t=<epoch-ms>` markers first.
3. **HARD RULE: classify infra vs. code before attributing a red build to the diff** — read the log body; infra markers
   (retry, never touch the diff):
   `Error setting up job executor`, `job_executor_error`, `exit code -1`,
   `Running agent environment hook` failures, agent lost/terminated.
   Retry single job: `bk job retry <job-uuid>`; retry succeeds = classification done.
   - **A `canceled` job is unexplained, not infra** — read its log and the job that issued the cancel before retrying
     (a fail-closed gate can `buildkite-agent build cancel`, so a real failure renders as `canceled`).
4. Check if pre-existing: canonical query against `-b main`.
5. **Report trigger AND cause separately** — "Build #N triggered by your merge;
   failure in step X is pre-existing/infra, not your diff."

## Monitoring after push

```bash
bk build view -p <pipeline> -b <branch> --json 2>&1 | grep -v '^Warning:' | jq -r '.state'
```

- **HARD RULE: never foreground-poll** (no `until`/`while` on `bk build view`) — run one check, report state; background
  with `run_in_background: true` if needed.
- **HARD RULE: a monitoring announcement states URL + failing step + next action — never just "monitoring in
  background."**
- **HARD RULE: a background watch loop must prove each poll parsed.** Run it under explicit `bash -c` with pipeline and
  branch as separate positional args (never word-split a combined `$p` — zsh does not split it); print a first-poll
  line and a line on every change; empty/unparsable state → print and exit non-zero, never re-poll silently. (A
  parse that fails without output starves the failure branch: the loop reads "still running" while the build is red.)
- **The watch resolves its own target every poll — never a hardcoded build number.** Pushed tip via `git ls-remote`,
  then the newest build for that SHA, so a new push is followed without editing or re-arming. `--commit` takes the
  full 40-char SHA only — a short SHA matched nothing in the field, and `none` read as queued until the time limit — so
  cap consecutive `none` polls and exit non-zero. Launch once with
  `run_in_background: true` (no expiring monitor); a triggered downstream pipeline → a second instance with its slug.
  ```bash
  bash -c 'prev=; n=0; z=0; while :; do n=$((n+1))
    sha=$(git ls-remote origin "refs/heads/$2" | cut -f1)
    [[ -z "$sha" ]] && { echo "poll $n: UNRESOLVED branch tip"; exit 2; }
    b=$(bk build list -p "$1" --commit "$sha" --limit 1 --json 2>&1 | grep -v "^Warning:" \
      | jq -r ".[0].number // \"none\"" 2>/dev/null) || b=
    [[ -z "$b" ]] && { echo "poll $n: UNPARSABLE build list"; exit 2; }
    [[ "$b" == none ]] && z=$((z+1)) || z=0
    (( z >= 20 )) && { echo "poll $n: no build for $sha after $z polls"; exit 3; }
    s=queued; [[ "$b" != none ]] && { s=$(bk build view -p "$1" "$b" --json 2>&1 | grep -v "^Warning:" \
      | jq -r ".state" 2>/dev/null) || s=; }
    [[ -z "$s" || "$s" == null ]] && { echo "poll $n: UNPARSABLE state"; exit 2; }
    cur="${sha:0:8} #$b $s"; [[ "$cur" != "$prev" ]] && echo "poll $n: $cur"; prev=$cur
    case $s in passed) exit 0;; failed|canceled|blocked) exit 1;; esac; sleep 30; done' _ "$PIPELINE" "$BRANCH"
  ```
- Non-required checks do not gate merge — gate on
  `gh pr checks --json name,state,required | jq 'select(.required==true)'`.

## Cancelling and retrying

- Cancel from within: `buildkite-agent build cancel` (no token). From outside: REST `PUT .../builds/{n}/cancel` with
  `write_builds` token.
- Retry: take the first that works: 1) `bk job retry <job-uuid> --yes --no-pager` (no pipeline flag; needs REST-mutation
  token) 2) GraphQL-only → `bk build rebuild <n> -p <pipeline> -y` 3) mutation unavailable + infra failure →
  `git commit --allow-empty -m "ci: retry infra failure"`. Escalate to `bk auth login` only if rebuild also fails.
- `bk artifacts download` forwards the bearer token to S3 presigned URLs → dual-auth rejection: download from the web UI
  instead.

## CI pipeline config

- Trace new variables to each reader through every forwarding layer (pipeline `env:`, plugin allowlists,
  Compose `environment:`, image `ENV` for build-time defaults). Assert each handoff in pipeline specs.
- Include the upload step for render-time reads. Docker plugin `propagate-environment` uses `$BUILDKITE_ENV_FILE`;
  list custom hook-only exports by name in the upload plugin's `environment:` and test the upload YAML.
- Verify `--env` names, never values, in the upload job's Docker invocation or stub Docker under the pinned
  plugin's `hooks/command` (setting variables in renderer tests bypasses forwarding).
- Mirrored image: internal mirrors may be pre-seeded, not pull-through — verify the exact repo exists before pinning;
  absent → reuse an existing pipeline image + install toolchain.

---

## Post-Completion

Invoke `wk-learn buildkite`.
