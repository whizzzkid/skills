---
class: principle
---

**Rule** — For authorized prompt comparisons, use the runner's configured production model and source access
on identical base and head inputs. Report differences beside each rate. After long runs, refresh the reviewed
revision and auto-merge setting before drafting, without replacing the final posting and approval checks.

**Why** — A different model or missing caller context can change which cases get flagged. A long experiment
can also outlast the revision or merge settings it started with.

**Where** — Phase 1 prompt and policy checks; Phase 5 payload preparation.
