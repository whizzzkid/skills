---
class: principle
---

# Secret-settable config keys follow the library's source chain

**Rule** — before wiring a config key meant to be set per environment or from a secret, read the config library's
resolution chain (process cache, env vars, external secrets store, manifest) in its source. Declare the key in each
deployed env block the way the library requires for secret lookup, keep a dev/test default, name the env-var override,
state restart semantics from the cache layer, and note the secret must exist before the first reader ships.

**Why** — a key added only under the manifest's default block and documented as "set it per environment" would have
ignored a stored secret: the library consults the secrets store only for keys an env block declares as sensitive. The
docs also promised the value applies on the next run, but the library caches every key per process.

**Where** — `SKILL.md` → "Environment- or secret-configurable settings" (HARD RULE).
