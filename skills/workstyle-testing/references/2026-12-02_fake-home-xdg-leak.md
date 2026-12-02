---
class: principle
skill: wk-workstyle-testing
date: 2026-12-02
severity: high
---

- **Rule** — A test helper that points `HOME` at a temp dir must, at load time, also unset every env var that outranks
  `HOME` in the tool's path lookup (for XDG-aware tools: `XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME
  XDG_RUNTIME_DIR`). Every suite that runs the tool loads that helper, one test asserts the tool's config lands under
  the fake `HOME`, and the first local run is followed by an audit of the real config/state dirs for leaked artifacts.
- **Why** — Suites faked `HOME`, but the developer shell exported absolute `XDG_*` vars. An XDG-aware tool resolves
  config and state from `XDG_*` first, so every local run wrote into the developer's real config dir; CI stayed green
  because its runners set no `XDG_*`. Reproduced with a negative control: with `HOME` faked and `XDG_CONFIG_HOME`
  pointed at a sentinel dir, an XDG-aware tool both read and wrote its config in the sentinel, leaving the fake `HOME`
  empty.
- **Where** — `SKILL.md` Rules: "A faked `HOME` isolates nothing the tool resolves from an override first".
- **Classification** — `partial`, not a re-violation. `wk-testing-skeleton`'s RSpec/pytest note ("Nil-out consumed env
  vars in stubbed-ENV tests") covers a test that replaces the whole process environment, leaking CI-injected vars into
  local-green specs. This is the reverse direction (the local shell leaks into a test that overrides one path-root var),
  and its failure writes outside the sandbox instead of failing an assertion. No skill named path-lookup precedence,
  every-suite helper loading, or a landing-location test.
