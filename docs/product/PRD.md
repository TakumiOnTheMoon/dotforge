# Product Requirements Document

Version: 0.1.0 · Status: Phase 1 MVP

## 1. Background

Unix shell configuration is usually duplicated by hand across machines. It drifts over time, mixes personal tweaks with system behavior, and often grows into an unmaintainable startup file. Cross-platform differences (macOS vs Linux, Bash vs Zsh, Homebrew vs APT/DNF) make sharing configurations risky.

## 2. Vision

A small, reliable, modular shell foundation that users can adopt on any supported macOS or Linux machine without giving up control of their own configuration.

## 3. Target users

- Individual developers who use macOS and Linux machines.
- System administrators who need predictable, low-dependency server shells.
- Open-source contributors who want clear extension points.

## 4. User pain points

- Re-typing the same aliases on every machine.
- Fear of overwriting existing `.zshrc` / `.bashrc`.
- Scripts that break on older Bash (macOS ships Bash 3.2).
- Tools that assume a specific package manager or home directory.
- Shell startup that silently performs network calls or updates.

## 5. Product goals

- One module architecture for Bash and Zsh.
- Cross-platform aliases with no native command override by default.
- Read-only diagnostics available immediately after install.
- Explicit, user-triggered package updates with honest dry-run.
- Non-destructive install and uninstall.
- Documentation that matches implementation.

## 6. Functional scope (MVP)

- Platform/shell/package manager detection.
- Common aliases and read-only Git aliases.
- Package manager adapters: Homebrew, APT, DNF, legacy YUM.
- Commands: `df-update`, `df-outdated`, `df-packages`, `df-doctor`, `df-help`, `df-aliases`, `df-functions`.
- Profiles: `default`, `development`, `server`.
- Local override file outside Git.
- Installer/uninstaller with marker block, backup and idempotency.
- Unit and integration tests, lint scripts and CI workflows.

## 7. Non-functional requirements

- POSIX `sh` compatible shared code; Bash 3.2 safe.
- No network access at shell startup; no automatic updates.
- No hardcoded usernames, home directories, Homebrew prefixes or hostnames.
- No third-party tool required for core operation.
- No secrets in the repository; examples use fictional values.
- Startup should not scan large trees or spawn unnecessary subshells.
- Fail safely: unsupported platforms produce clear messages and correct exit codes.

## 8. User stories

- As a macOS user, I can install Dotforge without losing my existing `.zshrc` content.
- As a Linux server admin, I can use the `server` profile and know nothing will auto-update.
- As a developer, I can discover commands with `df-help` instead of reading source files.
- As a user with an unsupported package manager, I get a clear error instead of a broken command.
- As a contributor, I can add an alias in one file and have it documented through the registry.

## 9. Acceptance criteria

1. New users can understand the project from the README.
2. Bash and Zsh share the same module architecture without syntax conflicts.
3. Core functionality works with no optional tools installed.
4. Repeated installs do not duplicate configuration or backups.
5. Uninstall removes only Dotforge's own block.
6. Package updates are user-triggered and support `--help` and `--dry-run`.
7. Core modules have automated tests; unknown platforms are marked as untested.
8. No real credentials are present in the repository.
9. Declared features are actually implemented.

## 10. Non-goals

- Custom shell interpreter or package manager.
- GUI client, daemon or remote control system.
- Auto-installing tools or auto-upgrading systems at startup.
- Fish shell support in Phase 1.
- Automatic release/tag publication.

## 11. Future roadmap

See [ROADMAP.md](ROADMAP.md). Phase 2 adds deeper system maintenance, Phase 3 optional developer tool integrations, Phase 4 extension ecosystem, Phase 5 community governance.
