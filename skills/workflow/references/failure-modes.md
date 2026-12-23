---
class: principle
---

# Workflow failure modes

## Before implementation

- **Artifact claims:** Session memory of what you wrote is not the file.
- **Ticket routing:** The claim rule lives in [`wk-jira`](../../jira/README.md), otherwise never loaded.

## Implementation

- **Branch ancestry:** A name check passes on a branch cut from a feature branch; edits then anchor
  to text that never merged.
- **Phase scope:** Pre-built later-phase code inflates review and locks in unvalidated design.
- **Additions:** Each addition looked justified alone; together they left the user unable to operate
  their own setup.
- **Concurrent edits:** Agents share the working tree; a temporary mutant is indistinguishable from
  a real edit.
- **Race reproduction:** A fix for a race the framework prevents passes every test while its
  negative control stays green.
- **Input bounds:** A bound taken from the validated shape breaks when that validation runs later.
- **Coupled edits:** Independent halves reproduce the bug, or wire nothing, on a target missing one anchor.

## Validation

- **Environment failures:** Halting writes nothing the user asked for.
- **Termination matrix:** Path-by-path patching draws one new review finding per push.
- **Full validation:** A green narrow run feels authoritative while CI stays red.
- **Build diagnosis:** A 0%-CPU process is blocked; no flag fixes a lock wait or mixed-toolchain headers.
- **Statistics:** Render and privacy checks pass while a number reads as nonsense to a domain reader.

## Frontend preview

- **Captures:** A stale image outweighs any prose caveat.
- **Lifecycle tests:** A hand-rolled fake models only the lifecycle its author knew; it passed what
  the browser broke.
