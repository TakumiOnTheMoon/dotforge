# Changelog

All notable changes to this project are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `config/templates/vimrc.linux.example`: Linux Vim template with `habamax`/`desert` fallback and conditional `unnamedplus`; `apply-template.sh --target vim-linux` support

- `bootstrap/setup.sh`: one-command machine setup that auto-detects OS/Shell, resolves the rc file, backs up and installs
- `bootstrap/init-local.sh` to force first-run local config creation from templates without overwriting existing files
- `bootstrap/apply-template.sh`: generic managed-block installer for `vim` and `zsh-colors` with timestamped backups and idempotency
- `config/templates/*.example` as the only tracked dotfile templates; machine-local configs stay outside Git and are gitignored
- `config/templates/vimrc.macos.slate.example`: final macOS Vim config template (slate / cool dark, eye-friendly)
- `config/templates/zsh-colors.example`: macOS Terminal color and prompt template
- `scripts/github-api.sh` and `config/templates/github.env.example` for authenticated GitHub operations without committing tokens
- `.github/CODEOWNERS` and `docs/development/BRANCH-PROTECTION.md` defining protected `main` and required checks
- Unit and integration tests for setup, local initialization, template application and the Vim template
- `docs/architecture/REPOSITORY-STRUCTURE.md` defining the top-level directory contract, extension rules and the no-tool-directory policy


### Changed

- Refactored from top-level `vim/` runtime loader to template-only dotfile management (ADR-008 supersedes ADR-007)
- Slimmed `AGENTS.md` to red lines, workflow, local/template rules and documentation index; detailed rules live in `docs/`

- Branch protection switched to personal-developer mode: PR required, status checks required, no human approval / Code Owner review gate
- Removed Restrict updates from ruleset so PR merges work while Require pull request before merging still blocks direct pushes
- Public docs and templates generalized to remove machine names, user names, internal IPs, MACs and real home paths
- CI checkout uses PR head branch and `actions/checkout@v7.0.1` for SHA-256 Git repositories
- Installers use POSIX shell comparison for idempotency, avoiding `cmp` dependency in lightweight Linux containers
- macOS CI job uses `macos-latest` instead of unavailable `macos-14`
- Branch taxonomy documented: keep only `main`, one current development branch, and occasional major-version branches; delete verified/deployed branches after merging
- GitHub API helper reads `GH_TOKEN` from `~/.config/github.env` or environment without printing it

### Fixed

- Machine setup honors the detected login shell (`$SHELL`) instead of a literal shell keyword in the request; added `sh` to `~/.profile` support
- Shell detection prefers the current interpreter (`BASH_VERSION` / `ZSH_VERSION`) over `$SHELL`
- CI lint passes with ShellCheck 0.10.0 and shfmt 3.10.0 using the exact CI flags
- Vim unit test exits cleanly after skipping when Vim is unavailable in lightweight Linux CI containers

### Planned

- Optional eza/fzf/zoxide/Topgrade integrations
- Startup performance benchmark workflow

## [0.1.0] - 2026-12-22

### Added

- Repository base files including `AGENTS.md`, MIT license (retained), docs and version source of truth

- Modular Bash/Zsh loader with duplicate-load and cycle protection (`shell/core/`)
- Platform detection for Darwin, Linux, Ubuntu, CentOS Stream, CentOS Linux and RHEL families
- Common aliases (including `lr` for `ls -rtl`), Git read-only aliases, macOS and Linux aliases
- Package manager detection and adapters for Homebrew, APT, DNF and legacy YUM
- `df-update`, `df-outdated`, `df-packages` with `--help`, `--dry-run` and explicit `--cleanup`
- Three explicit profiles: `default`, `development`, `server`
- XDG-compatible local override at `~/.config/dotforge/local.sh`
- `df-doctor`, `df-help`, `df-aliases`, `df-functions` backed by one command registry
- Non-destructive `bootstrap/install.sh` and `bootstrap/uninstall.sh` with marker blocks and backups
- `scripts/lint.sh`, `scripts/test.sh`, `scripts/doctor.sh`, `scripts/check.sh` and Makefile
- Portable unit and integration tests with a dependency-free harness
- Product, architecture, compatibility, user-guide and testing documentation
- ADRs 001-006, GitHub issue/PR templates, Dependabot config and lint/test workflows
