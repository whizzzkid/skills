---
skill: wk-pr-review
date: 2026-12-03
type: surprise
severity: low
verified-against-source: yes
---

Re-deriving a "hash recomputed" claim outside the repo's tool needs the tool's exact canonicalization.

**What happened:** The repo's own validate command could not run from a plain checkout (it embeds build-time assets),
so the agent recomputed a frontmatter content hash in a script. The first attempt mismatched and looked like a refuted
claim; the repo's splitter trims whitespace from the body, which the script skipped.

**Root cause:** Read the hashing function and its splitter; the body is whitespace-trimmed before hashing. A
reimplementation that skips any normalization step yields a false mismatch.

**Suggested fix:** In the claims step, when replaying a checksum claim with a reimplementation, read every
normalization step (split, trim, line-ending, excluded keys) in the source first; a mismatch from a reimplementation is
Unverified until it matches the tool's logic, never Refuted.
