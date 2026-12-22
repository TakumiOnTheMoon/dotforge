# ADR-001: Native Shell as the Core Implementation

- Status: Accepted
- Date: 2026-12-22

## Context

Dotforge must work on macOS and Linux with Bash and Zsh, including macOS's default Bash 3.2, without installing a runtime.

## Decision

Implement the core in POSIX `sh` modules sourced directly by Bash/Zsh. Shell-specific code is isolated in `shell/bash/` and `shell/zsh/`.

## Alternatives

- A Python/Go CLI that generates shell config: adds a runtime dependency.
- A custom DSL and interpreter: violates KISS and the non-goals.
- Separate Bash and Zsh codebases: duplicates logic and invites drift.

## Consequences

- Positive: zero mandatory dependencies, fast startup, Bash 3.2 compatibility.
- Negative: no arrays in shared code; some logic must use simple strings and POSIX utilities.
