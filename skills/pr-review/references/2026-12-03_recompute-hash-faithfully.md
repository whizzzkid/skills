---
class: principle
---

# A reimplemented replay cannot refute a claim until it matches the tool

**Rule** — When a claim about a tool-computed value (content hash, checksum, count) must be replayed and the repo's own
tool cannot run, read every normalization step the tool applies before the value is computed (splitting, whitespace
trimming, line-ending handling, excluded keys). A mismatch from the reimplementation stays Unverified until the
script reproduces the tool's logic; never mark the claim Refuted on it.

**Why**

- The repo's validate command could not run from a plain checkout (it embedded build-time assets), so a frontmatter
  hash was recomputed in a script. The first attempt mismatched and read as a refuted claim; the tool's splitter trims
  the body's whitespace before hashing, which the script skipped.
- A reimplementation that skips any normalization step produces a false mismatch indistinguishable from a real one.
  Same family as "a red result from your own tooling indicts the tooling first" — the script is the suspect until it
  agrees with the tool on a known input.
- Classified `partial`: the "check derivation before contradicting a figure" HARD RULE covers figures the author cites,
  not a value the reviewer recomputes with a stand-in for the tool.

**Where** — `skills/pr-review/SKILL.md` → Phase 1 → Claims, next to the cited-figures sub-bullet.
