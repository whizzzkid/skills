#!/usr/bin/env bash
# Idempotently merge the hooks declared in hooks-manifest.json into the
# Claude Code settings file. Safe to run repeatedly — an entry whose exact
# command string is already present is skipped, so this never duplicates.
# Commands listed under the manifest's "_retired" map ({event: [command, ...]})
# are deleted from settings, so removing a hook takes effect on every machine.
#
# Override the target settings file with CLAUDE_SETTINGS (used by tests).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MANIFEST="$SCRIPT_DIR/hooks-manifest.json"
SETTINGS="${CLAUDE_SETTINGS:-$HOME/.claude/settings.json}"

[[ -f "$MANIFEST" ]] || { echo "register-hooks: manifest not found: $MANIFEST" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "register-hooks: python3 required" >&2; exit 1; }

MANIFEST="$MANIFEST" SETTINGS="$SETTINGS" python3 - <<'PY'
import json, os, shutil

manifest_path = os.environ["MANIFEST"]
settings_path = os.environ["SETTINGS"]

manifest = json.load(open(manifest_path))

if os.path.exists(settings_path):
    settings = json.load(open(settings_path))
    shutil.copy(settings_path, settings_path + ".bak")
else:
    os.makedirs(os.path.dirname(settings_path) or ".", exist_ok=True)
    settings = {}

active = {e["command"] for ev, es in manifest.items() if not ev.startswith("_") for e in es}
conflicts = active & {c for cs in manifest.get("_retired", {}).values() for c in cs}
if conflicts:
    # Retiring and re-adding the same command would churn settings on every run.
    raise SystemExit(f"register-hooks: command both active and retired: {sorted(conflicts)[0][:60]}")

hooks = settings.setdefault("hooks", {})
added = 0
removed = 0

# Retire first: a hook dropped from the manifest is deleted from settings by its exact
# command string, so a hand removal no longer reverts on the next install. Entries left
# with no hooks, and event buckets left with no entries, are dropped.
for event, commands in manifest.get("_retired", {}).items():
    retired = set(commands)
    bucket = hooks.get(event)
    if not bucket:
        continue
    kept_entries = []
    for entry in bucket:
        kept_hooks = [h for h in entry.get("hooks", []) if h.get("command") not in retired]
        dropped = len(entry.get("hooks", [])) - len(kept_hooks)
        for h in entry.get("hooks", []):
            if h.get("command") in retired:
                print(f"  - {event} [{entry.get('matcher') or 'all'}] -> {h['command'][:60]}")
        removed += dropped
        if kept_hooks:
            entry["hooks"] = kept_hooks
            kept_entries.append(entry)
    if kept_entries:
        hooks[event] = kept_entries
    else:
        del hooks[event]

for event, entries in manifest.items():
    if event.startswith("_"):  # skip _comment and similar metadata keys
        continue
    bucket = hooks.setdefault(event, [])
    present = {h.get("command") for e in bucket for h in e.get("hooks", [])}
    for entry in entries:
        cmd = entry["command"]
        if cmd in present:
            continue
        bucket.append({
            "matcher": entry["matcher"],
            "hooks": [{"type": "command", "command": cmd}],
        })
        present.add(cmd)
        added += 1
        print(f"  + {event} [{entry['matcher'] or 'all'}] -> {cmd[:60]}")

if added or removed:
    json.dump(settings, open(settings_path, "w"), indent=2)
    open(settings_path, "a").write("\n")
    print(f"register-hooks: added {added}, retired {removed} hook(s) in {settings_path} (backup: .bak)")
else:
    print(f"register-hooks: all hooks already present in {settings_path} — no change")
PY
