---
skill: wk-buildkite
date: 2026-12-31
type: gap
severity: high
verified-against-source: yes
---

A variable loaded by an agent environment hook never reaches a container started with `propagate-environment: true`.

**What happened:** A feature gate read an env var while a pipeline DSL rendered inside the docker plugin's container. The
var was documented as living in a secrets file that the agent's `environment` hook exports. Every render spec passed,
because the specs set the var directly on the renderer process. Setting it in the secret would have done nothing, with
no error.

**Root cause:** The docker plugin's `propagate-environment` only forwards names listed in `$BUILDKITE_ENV_FILE`, which
holds build-level variables. Hook exports are not in it. The PR had listed this as something to confirm later, although
the plugin source and one existing job log settle it in minutes.

**Suggested fix:** Treat the pipeline-upload step as a forwarding layer in the "new env var" checklist. For a var read at
render time, list it under the plugin's `environment:` and add a spec on the upload YAML. To prove forwarding, run the
pinned plugin's `hooks/command` with a stub `docker` that records its arguments, or read the `--env` names in a live
upload job's `docker run` line.
