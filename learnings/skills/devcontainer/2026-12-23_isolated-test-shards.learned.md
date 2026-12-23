---
skill: wk-devcontainer
date: 2026-12-23
type: surprise
severity: medium
verified-against-source: yes
---

Concurrent RSpec shards need their own Redis, and server-wide database settings still leak between them.

**What happened:** Three shards with separate databases but one Redis gave 32 false failures; one Redis per shard cut that to 1. The last came from a failover spec that sets MySQL `super_read_only` globally. Separately, a stack started with plain `docker compose up` made `devcontainer exec` hooks fail with "Dev container not found".

**Root cause:** Per-worker database names do not isolate Redis keys or global MySQL variables. The devcontainer CLI finds containers by labels that plain compose does not add.

**Suggested fix:** Give each shard its own Redis host, and run specs that change global server state alone. Start the stack with `devcontainer up` (`--skip-post-create` when provisioning by hand).
