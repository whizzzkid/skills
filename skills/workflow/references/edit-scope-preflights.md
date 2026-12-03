# Edit-Scope Pre-Flights

Before tests, enumerate every affected site; fix all in one pass:

- **Signature widening** — grep every caller/initializer; fix same commit.
- **`replace_all: true`** — grep first; reject if any occurrence needs different treatment.
- **Agent-brief identifiers** — grep declaring source; quote exact names, never recalled.
- **Guard modification** — verify upstream change doesn't already make the guard correct.
- **Test-harness reachability** — unreachable branches → extract pure module with unit tests.
- **Shared-contract ownership** — grep for existing format owner; import, don't duplicate.
- **False-positive scoping** — fix targets the offending class, not severity ladder.
- **Coupled edits** — name the invariant tying the edits together; gate all of them on every precondition up front,
  never per edit (rule: `SKILL.md` Phase 2, coupled edits land all-or-nothing).
- **"Every path" invariants** — enumerate every termination class (exit codes, exception, signal, failed external
  update, crash before/after the success write) as a matrix and test each cell before the first push (rule: `SKILL.md`
  Phase 3).
- **Input-bound provenance** — a new step that consumes an input sees only the validations that ran before it; list
  them at the new call site and cite one for every bound or format assumption (rule: `SKILL.md` Phase 2, a new step
  inherits only the guards that ran before it).
- **Migrated / verbatim-copied files** — before moving each file, grep every audit or inventory report for its path;
  fix each finding or defer it with a stated reason in that file's commit. Add a repo-wide test that no managed file
  still references the retired system's paths or env vars. (A verbatim copy preserves behavior — including every
  defect the audit already found; a denylist scrub never sees them.)
