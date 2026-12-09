---
class: recipe
---

# Step 0 bootstrap recipes

Canonical env/path resolution, user-timezone resolution, push-destination gate, and SilverBullet start probe for
both sub-commands.

## Verify environment and paths

Resolution order for each key: `.sitrep.yml` at the working repo root → env var →
skill default. The config probe runs first so per-project config can supply the
vars without shell-profile exports.

```bash
# Per-project overrides: .sitrep.yml at the working repo root wins over env/defaults.
_CFG="$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null)/.sitrep.yml"
if [ -f "$_CFG" ]; then
  _yml() { sed -n "s/^$1:[[:space:]]*\"\{0,1\}\([^\"]*\)\"\{0,1\}[[:space:]]*\$/\1/p" "$_CFG"; }
  _v=$(_yml sitrep_repo); [ -n "$_v" ] && SITREP_REPO="$_v"
  _v=$(_yml employer);    [ -n "$_v" ] && EMPLOYER="$_v"
  _v=$(_yml sitrep_port); [ -n "$_v" ] && SITREP_PORT="$_v"
  # Comma-separated connector domains the user waived for all runs, e.g. "lattice, jira".
  WAIVED_CONNECTORS=$(_yml waived_connectors)
  # Comma-separated remote owners (orgs) approved to receive pushes, e.g. "my-employer-org".
  PUSH_OWNERS=$(_yml push_owners)
fi

test -n "$SITREP_REPO" || { echo "SITREP_REPO is not set"; exit 1; }
# Relative sitrep_repo resolves against the .sitrep.yml directory (else cwd); absolute paths keep
# `git -C "$SITREP_REPO" add "$LIVE_FILE"` from doubling the prefix when the git toplevel is a parent.
_BASE="$PWD"; [ -f "$_CFG" ] && _BASE="$(dirname "$_CFG")"
case "$SITREP_REPO" in /*) ;; *) SITREP_REPO="$_BASE/$SITREP_REPO" ;; esac
SITREP_REPO=$(cd "$SITREP_REPO" && pwd -P) || { echo "SITREP_REPO does not exist"; exit 1; }
test -n "$EMPLOYER"    || { echo "EMPLOYER is not set"; exit 1; }
SITREP_PORT="${SITREP_PORT:-3000}"

# USER_TZ comes from "Resolve the user's timezone" below; unset → shell zone (Meta: "zone unverified").
test -z "$USER_TZ" || export TZ="$USER_TZ"
TODAY=$(date +%Y-%m-%d)
YEAR=$(date +%Y); MONTH=$(date +%m); DAY=$(date +%d); WEEK=$(date +%V)
LIVE_FILE="$SITREP_REPO/$EMPLOYER/live.md"
SNAPSHOT_DIR="$SITREP_REPO/$EMPLOYER/$YEAR/$MONTH/$DAY"
SNAPSHOT_FILE="$SNAPSHOT_DIR/snapshot.md"
SNAPSHOT_URL="http://localhost:$SITREP_PORT/$EMPLOYER/$YEAR/$MONTH/$DAY/snapshot"
WEEK_MEM_FILE="$SITREP_REPO/$EMPLOYER/.dismissed/$YEAR-W$WEEK.jsonl"

mkdir -p "$SITREP_REPO/$EMPLOYER" "$SNAPSHOT_DIR" "$(dirname "$WEEK_MEM_FILE")"
```

## Resolve the user's timezone

Machine, calendar and mail zones can all differ (travel, a remote shell, a server clock). Resolve one zone in main
before any date is computed, then hand it to every consumer — an agent that infers its own offset files evidence
against the wrong midnight.

- **Source order:** the primary calendar's zone (an IANA field, when the connector exposes one) → the offset on a
  timed event of the primary calendar (all-day events carry none) → the shell zone, labelled "zone unverified" in Meta.
- **Never from mail.** A `Date:` header carries the sender's offset; convert it, never adopt it.
- **Calendar ≠ shell → calendar wins.** Meta records both, e.g. `zone: <calendar zone> (shell <shell offset>)`.
- **Offset-only → POSIX zone string.** Sign inverts (POSIX counts west of UTC); one offset holds for one date, so
  re-read it for a window that crosses a DST change.

```bash
# _offset_tz -0700 → '<-0700>+7:00'; TZ='<-0700>+7:00' date +%z prints -0700.
_offset_tz() {
  local o="$1" s h m
  s=${o:0:1}; h=${o:1:2}; m=${o:3:2}
  if [[ $s == - ]]; then s=+; else s=-; fi
  printf '<%s>%s%d:%s' "$o" "$s" "$((10#$h))" "$m"
}
USER_TZ="${CAL_IANA_ZONE:-}"                                   # IANA name from the connector, when exposed
test -n "$USER_TZ" || { test -z "${CAL_OFFSET:-}" || USER_TZ=$(_offset_tz "$CAL_OFFSET"); }
test -z "$USER_TZ" || export TZ="$USER_TZ"
echo "zone=${USER_TZ:-shell (unverified)} offset=$(date +%z) shell_offset=$(env -u TZ date +%z)"
```

- **Every bound from this zone.** `$TODAY`, snapshot paths, each window's epoch bounds, and the 04:00 late-spill
  cutoff all use `TZ="$USER_TZ"`; print each bound beside its `+%z` so a reader sees the offset it used.
- **Carried times follow the zone.** Resolved zone ≠ the zone the prior page quotes → convert every carried clock
  time (meeting starts, deadlines) into the new zone and relabel the zone in section headers; carried text embeds the
  zone it was written in, so an unconverted line is off by the offset difference.
- **Brief it verbatim.** Every agent brief states the zone name and offset; agents convert source stamps into it
  and report a disagreement, never a re-derived window.

## Verify push destination

Fail closed: `PUSH_ALLOWED=1` only when `origin`'s owner is in the approved set (`push_owners:`, else
`$GITHUB_ORG`). Empty set, no `origin`, a local-path remote, or any other owner → `0`. Visibility is not a
criterion — a private repo under a personal account is still a personal destination.

```bash
PUSH_OWNERS="${PUSH_OWNERS:-$GITHUB_ORG}"
_OWNER=$(git -C "$SITREP_REPO" remote get-url origin 2>/dev/null \
  | sed -E 's#^[A-Za-z+]+://([^@/]+@)?[^/]+/##; s#^[^@/]+@[^:]+:##; s#/.*##')
PUSH_ALLOWED=0
if [ -n "$_OWNER" ] && printf ',%s,\n' "$PUSH_OWNERS" | sed 's/[[:space:]]//g' \
    | command grep -qiF -- ",$_OWNER,"; then
  PUSH_ALLOWED=1
fi
```

- `PUSH_ALLOWED=0` → still commit locally; skip every `git push` this run; tell the user the remote owner
  (`$_OWNER`, or "none") is not approved and to move the repo to an employer-managed org, then add that org to
  `push_owners:`. Never add the current owner to the list on the user's behalf.

## Verify SilverBullet is serving

"Served" means an HTTP answer on `$SITREP_PORT`; process and container probes only choose the start path. A failing
`docker info` with the CLI present is a probe error (runtime stopped), never an empty container list — so it never
reaches the "not installed" branch while a compose deployment exists. Probe the CLI before the daemon: a missing
`docker` binary also fails `docker info`, and treating it as runtime-down sends colima into a start it refuses.

```bash
# Any HTTP response (even 401) proves the server answers; curl exits non-zero only on transport failure.
_sb_up() { curl -sS -o /dev/null --max-time 3 "http://localhost:$SITREP_PORT/" 2>/dev/null; }
_COMPOSE_FILE=""
for _d in "$SITREP_REPO" "$(git -C "$SITREP_REPO" rev-parse --show-toplevel 2>/dev/null)"; do
  for _f in compose.yaml compose.yml docker-compose.yaml docker-compose.yml; do
    if [ -n "$_d" ] && [ -f "$_d/$_f" ]; then _COMPOSE_FILE="$_d/$_f"; break 2; fi
  done
done
if _sb_up; then SB_STATE=served
elif [ -n "$_COMPOSE_FILE" ]; then
  if ! command -v docker >/dev/null 2>&1; then SB_STATE=cli-absent
  elif docker info >/dev/null 2>&1; then SB_STATE=compose-down
  else SB_STATE=runtime-down
  fi
elif command -v silverbullet >/dev/null 2>&1; then SB_STATE=binary
else SB_STATE=absent
fi
echo "SB_STATE=$SB_STATE COMPOSE_FILE=${_COMPOSE_FILE:-none}"
```

Act on `SB_STATE`:

- `served` → continue.
- `cli-absent` → stop and report a CLI install/link gap; never start the runtime. Fix per
  [`wk-docker`](../../docker/README.md) Pre-Flight (installed-but-unlinked package → dry-run the link first), re-run
  Step 0.
- `runtime-down` → invoke [`wk-colima`](../../colima/README.md) `start`; re-check `docker info`, then handle as
  `compose-down`. Runtime still down → stop and report it (never "not installed").
- `compose-down` → `docker compose -f "$_COMPOSE_FILE" up -d`.
- `binary` → `silverbullet "$SITREP_REPO" &`.
- `absent` → stop: "SilverBullet is not installed. Install it, run: silverbullet $SITREP_REPO, then re-run."
- After any start, poll `_sb_up` (about 10 × 1 s). Still down → stop; for compose, show
  `docker compose -f "$_COMPOSE_FILE" logs --tail=20`.
