---
class: principle
---

# A hand-removed hook returns while its install manifest still ships it

**Rule**

- A hook removed from settings that reappears was re-installed, not re-added: check the install source (the skills
  hook manifest) before removing it again.
- Manifest still declares it → report the manifest entry as the root cause; the fix is deleting it there plus a retire
  path in the registrar. A settings-only removal reverts on the next install.
- When distilling a learning whose fix is a config, manifest, or installer change, make that change in the same fold,
  or record it as an open action. A prose-only fold of an installer bug leaves the bug installed.

**Why**

- Verified against source: the registrar merges every manifest entry whose exact command string is absent from the
  settings file, and has no removal path. The manifest's first `PreToolUse` entry is the input-rewriting `Bash` hook.
  So each install run undoes a hand removal. In one session the hook was removed twice and came back twice, and every
  reviewed Bash call needed a second round trip.
- The earlier fold of the same hook (input-rewrite refusal) changed only skill prose and left the manifest entry as
  "reported, not applied". The installed artifact kept shipping the bug.

**Where**

- `skills/env/SKILL.md` → Step 3.6 (reappearing-hook check).
- `skills/sharpen/SKILL.md` → Step 7 (land the fix where it is installed).

**Not changed in this fold**

- The manifest entry was not deleted: the dispatching session said not to edit the hook manifest in this cycle. Still
  open: delete the first `PreToolUse` entry (matcher `Bash`, the `jq ... updatedInput` profile-source prefixer) from
  the hook manifest.
- The registrar's retire path was not added: without a manifest change it has nothing to consume. Still open: teach
  the registrar a `_retired` list of exact command strings that it deletes from every event bucket (dropping buckets
  left empty), with a test that a retired entry already in a settings file is removed and the other entries stay.
