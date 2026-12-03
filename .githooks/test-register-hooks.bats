#!/usr/bin/env bats
# Tests for scripts/register-hooks.sh (manifest → settings.json merge and retire path).
# Run: bats .githooks/test-register-hooks.bats
#
# Every assertion carries an explicit `|| return 1` so a failing assertion that is
# not the last command in a body still fails the test.

setup() {
  REPO_ROOT="${BATS_TEST_DIRNAME}/.."
  FIX="$BATS_TEST_TMPDIR"
  mkdir -p "$FIX/scripts"
  cp "$REPO_ROOT/scripts/register-hooks.sh" "$FIX/scripts/"
  REGISTER="$FIX/scripts/register-hooks.sh"
  export CLAUDE_SETTINGS="$FIX/settings.json"
}

# Writes the fixture manifest next to the copied registrar.
manifest() {
  printf '%s\n' "$1" >"$FIX/scripts/hooks-manifest.json"
}

# Prints every command string under one event bucket, one per line.
commands_in() {
  python3 -c 'import json,sys; s=json.load(open(sys.argv[1])); print("\n".join(h["command"] for e in s.get("hooks",{}).get(sys.argv[2],[]) for h in e["hooks"]))' \
    "$CLAUDE_SETTINGS" "$1"
}

@test "adds a manifest hook missing from settings" {
  manifest '{"PreToolUse":[{"matcher":"Bash","command":"keep.sh"}]}'
  run bash "$REGISTER"
  [[ "$status" -eq 0 ]] || return 1
  [[ "$(commands_in PreToolUse)" == "keep.sh" ]] || return 1
}

@test "second run is a no-op" {
  manifest '{"PreToolUse":[{"matcher":"Bash","command":"keep.sh"}]}'
  bash "$REGISTER"
  run bash "$REGISTER"
  [[ "$output" == *"no change"* ]] || return 1
  [[ "$(commands_in PreToolUse | wc -l | tr -d ' ')" == "1" ]] || return 1
}

@test "retired command is deleted from settings and other hooks stay" {
  cat >"$CLAUDE_SETTINGS" <<'JSON'
{"other":1,"hooks":{"PreToolUse":[
  {"matcher":"Bash","hooks":[{"type":"command","command":"old.sh"}]},
  {"matcher":"Skill","hooks":[{"type":"command","command":"keep.sh"}]}
]}}
JSON
  manifest '{"_retired":{"PreToolUse":["old.sh"]},"PreToolUse":[{"matcher":"Skill","command":"keep.sh"}]}'
  run bash "$REGISTER"
  [[ "$status" -eq 0 ]] || return 1
  [[ "$output" == *"retired 1"* ]] || return 1
  [[ "$(commands_in PreToolUse)" == "keep.sh" ]] || return 1
  python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))["other"] == 1' "$CLAUDE_SETTINGS" || return 1
  [[ -f "$CLAUDE_SETTINGS.bak" ]] || return 1
}

@test "retired hook sharing an entry keeps its sibling hook" {
  cat >"$CLAUDE_SETTINGS" <<'JSON'
{"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[
  {"type":"command","command":"old.sh"},{"type":"command","command":"sibling.sh"}]}]}}
JSON
  manifest '{"_retired":{"PreToolUse":["old.sh"]}}'
  run bash "$REGISTER"
  [[ "$status" -eq 0 ]] || return 1
  [[ "$(commands_in PreToolUse)" == "sibling.sh" ]] || return 1
}

@test "event bucket emptied by retirement is dropped" {
  cat >"$CLAUDE_SETTINGS" <<'JSON'
{"hooks":{"Stop":[{"matcher":"","hooks":[{"type":"command","command":"old.sh"}]}]}}
JSON
  manifest '{"_retired":{"Stop":["old.sh"]}}'
  run bash "$REGISTER"
  [[ "$status" -eq 0 ]] || return 1
  python3 -c 'import json,sys; assert "Stop" not in json.load(open(sys.argv[1]))["hooks"]' "$CLAUDE_SETTINGS" || return 1
}

@test "retired command absent from settings changes nothing" {
  manifest '{"_retired":{"PreToolUse":["old.sh"]},"PreToolUse":[{"matcher":"Skill","command":"keep.sh"}]}'
  bash "$REGISTER"
  run bash "$REGISTER"
  [[ "$output" == *"no change"* ]] || return 1
}

@test "command both active and retired fails without writing settings" {
  printf '{"hooks":{}}\n' >"$CLAUDE_SETTINGS"
  manifest '{"_retired":{"PreToolUse":["dup.sh"]},"PreToolUse":[{"matcher":"Bash","command":"dup.sh"}]}'
  run bash "$REGISTER"
  [[ "$status" -ne 0 ]] || return 1
  [[ "$output" == *"both active and retired"* ]] || return 1
  [[ "$(cat "$CLAUDE_SETTINGS")" == '{"hooks":{}}' ]] || return 1
}

@test "shipped manifest retires the profile-sourcing Bash rewrite hook" {
  run python3 -c 'import json,sys; m=json.load(open(sys.argv[1])); r=m["_retired"]["PreToolUse"]; a=[e["command"] for e in m["PreToolUse"]]; assert any("profile.sh" in c for c in r); assert not any("profile.sh" in c for c in a)' \
    "$REPO_ROOT/scripts/hooks-manifest.json"
  [[ "$status" -eq 0 ]] || return 1
}
