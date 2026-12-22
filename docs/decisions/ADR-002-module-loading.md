# ADR-002: Cross-platform Module Loading Mechanism

- Status: Accepted
- Date: 2026-12-22

## Context

Modules must load in a deterministic order, avoid duplicate loading and tolerate circular references, across Bash and Zsh.

## Decision

Use a single `df_load_module` function with a colon-delimited `DF_LOADED_MODULES` registry. Modules are marked before being sourced. `shell/init.sh` owns the explicit load order.

## Alternatives

- Rely on shell-specific `fpath`/autoload: not portable to Bash.
- Source files unconditionally: duplicates aliases and wastes startup time.
- Use a manifest parser: extra complexity for a small module set.

## Consequences

- Positive: portable, simple, idempotent, cycle-safe.
- Negative: module names must be unique; the loader cannot parametrize modules.
