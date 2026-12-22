# ADR-005: Explicit Profiles and Local Overrides

- Status: Accepted
- Date: 2026-12-22

## Context

A server session, root user or hostname must never imply that high-impact behavior is desired. Users still need machine-specific customization.

## Decision

Profiles (`default`, `development`, `server`) are selected explicitly via `DOTFORGE_PROFILE`, defaulting to `default`. Machine-specific changes live in a separate `local.sh` file under an XDG-compatible config directory, loaded last and never tracked by Git.

## Alternatives

- Auto-detect root/SSH and switch to a privileged profile: unsafe.
- Put local changes directly in repository files: risks leaking secrets.
- Single profile with feature flags only: harder to communicate and document.

## Consequences

- Positive: predictable behavior, safe server usage, clear customization point.
- Negative: users must choose a profile during installation if they want non-default features.
