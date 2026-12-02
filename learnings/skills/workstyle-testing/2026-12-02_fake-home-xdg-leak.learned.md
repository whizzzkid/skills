---
skill: wk-workstyle-testing
date: 2026-12-02
type: correction
severity: high
verified-against-source: yes
---

Faking HOME in tests does not isolate XDG-aware tools when the caller's shell exports absolute XDG_* vars.

**What happened:** Test suites set `HOME` to a temp dir, but the developer shell exported absolute
`XDG_CONFIG_HOME`/`XDG_DATA_HOME`. The tool under test resolves its config and state dirs from XDG first, so every
local test run wrote config and state into the developer's real config dir. CI stayed green because runners set no
XDG_* vars.

**Root cause:** An absolute XDG_* env var outranks `$HOME` for XDG-aware tools. Confirmed by a negative control:
running init with `XDG_CONFIG_HOME` pointed at a sentinel dir put the config file in the sentinel, not the fake HOME.

**Suggested fix:** Any test helper that fakes HOME must also, at load time, unset `XDG_CONFIG_HOME XDG_DATA_HOME
XDG_STATE_HOME XDG_CACHE_HOME XDG_RUNTIME_DIR`, and every suite that runs the tool must fake HOME, not only some
of them. Add one test asserting the tool's config lands under the fake HOME. Audit the real config dir for leaked
test artifacts after the first local run.
