---
class: principle
---

**Rule** — A user-supplied remediation is a capture trigger even when it is not phrased as a correction. A remediation
is a fix command or instruction the user gives for a failure ("run X", "use Y instead"). Capture it in the response
that receives it, and route a tool or environment fix to that tool's skill.

**Why** — In an earlier session the user gave the exact remediation for a private-registry auth failure: a scoped
provisioning-doctor command. Nothing recorded it. A later session hit the same failure and searched learnings, skills,
and memory. It found nothing, chased a missing env var instead, and the user had to repeat the fix. The live-capture
trigger list named "user correction", so the agent did not see a plain instruction as capture-worthy. The scan-mode
signals matched only stop-words and explicit corrections, so a retro scan missed it too.

**Where** — `wk-workflow` → Mandatory Activation live-capture HARD RULE (trigger list); `wk-learn` → Step 2 lens 1 and
the Step 3 tool-routing HARD RULE; [`scan-mode.md`](scan-mode.md) → Step S2 signals.
