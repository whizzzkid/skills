---
skill: wk-workstyle-rails
date: 2026-12-11
type: correction
severity: high
verified-against-source: yes
---

A config key meant to be set from a secret must be declared sensitive (nil) in each deployed env block, not only given a default.

**What happened:** A retention setting was added only under the manifest's `default:` block and documented as "set it per environment". The config library only consults the secrets store for keys whose env block declares them with a nil value, so a stored secret would have been silently ignored. The docs also claimed a changed value applies on the next run, but the library caches every key per process.

**Root cause:** Assumed "configurable" meant "has a manifest entry" without reading the config library's source resolution order and caching layer.

**Suggested fix:** When a user asks for an env/secret-configurable value, read the config library's source chain (cache, env, external secrets, manifest) before wiring. Declare the key sensitive per deployed env, keep a dev/test default, name the env-var override, state restart semantics, and note that the secret must exist before the first reader ships.
