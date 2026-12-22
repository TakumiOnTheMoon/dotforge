# Roadmap

Status legend: **Implemented** (code exists and is tested where noted), **Planned**, **Not supported in Phase 1**.

## Phase 1 — Foundation and cross-platform aliases

Implemented:

- Repository structure, docs and MIT license
- POSIX sh core loader with duplicate/cycle protection
- Bash and Zsh entry points
- Platform detection (Darwin, Linux, Ubuntu, Debian-compatible, CentOS Stream, CentOS Linux, RHEL and compatible)
- Common aliases, Git read-only aliases, macOS/Linux aliases
- Package manager detection and Homebrew/APT/DNF/YUM adapters
- Profiles: default, development, server
- Local overrides via XDG config directory
- `df-update`, `df-outdated`, `df-packages`, `df-doctor`, discovery commands
- Installer/uninstaller with backup and idempotency
- Unit/integration tests, lint scripts, lint/test CI workflows

Planned (not yet complete):

- macOS runner and container-based Linux runner matrix in CI
- Startup performance baseline workflow
- Optional eza/fzf/zoxide integration

## Phase 2 — Package management and system maintenance

Planned:

- More granular maintenance commands with explicit confirmation
- Better reporting for updatable packages
- Extended server profile guidance

Not supported in Phase 1: automatic system upgrades, `autoremove` by default, reboots, network changes.

## Phase 3 — Developer tool integration

Planned (optional, opt-in only):

- Topgrade integration
- eza/bat/fzf/zoxide/Starship detection with lazy activation
- chezmoi-compatible layout guidance

Not supported in Phase 1: mandatory Oh My Zsh, Starship or chezmoi; automatic installation of developer tools.

## Phase 4 — Advanced configuration and extension ecosystem

Planned:

- Community module conventions
- Configuration migration helpers
- Richer metadata for command discovery

Not supported in Phase 1: plugin marketplace, dynamic remote module loading.

## Phase 5 — Community and long-term maintenance

Planned:

- Governance and release policy
- Localization of core docs
- Automated release only after explicit maintainer approval

Not supported in Phase 1: automatic version publication, Fish shell, custom shell interpreter.
