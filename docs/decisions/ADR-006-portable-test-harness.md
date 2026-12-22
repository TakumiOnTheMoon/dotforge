# ADR-006: Portable Test Harness Instead of Bats-core

- Status: Accepted
- Date: 2026-12-22

## Context

Bats-core is the preferred shell testing framework, but it is not installed in the development environment and the project rules forbid automatically installing test dependencies into the user's system.

## Decision

Evaluate Bats-core as a future enhancement and implement tests with a small POSIX `sh` harness (`tests/helpers/test_helper.sh`) that provides assertions and summaries. Tests run with `./scripts/test.sh` and use fixtures/mocks for external dependencies.

## Alternatives

- Auto-install Bats via a package manager: modifies the user's environment.
- No automated tests: unacceptable for Phase 1.
- Use a language-specific test runner: adds a runtime dependency.

## Consequences

- Positive: tests run anywhere with `sh`; no setup step.
- Negative: less expressive than Bats; migration path may be needed later.
