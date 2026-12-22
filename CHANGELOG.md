# Changelog

All notable changes to this project are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `bootstrap/setup.sh`: one-command machine setup that auto-detects OS/Shell, resolves the rc file, backs up and installs
- Vim configuration management with separate `vim/macos.vim` and `vim/linux.vim`, shared common/theme modules, local override, and non-destructive install/uninstall scripts
- Vim unit and integration tests, plus `vim -S` syntax checks in `scripts/lint.sh`
- `config/templates/*.example` as the only tracked local-config templates; machine-local configs use `local.sh` / `local.vim` under the XDG config directory and are gitignored
- `bootstrap/init-local.sh` to force first-run local config creation from templates without overwriting existing files
- `.gitignore` rules for `*.local`, `*.local.*`, `*.exp`, `*.exp.*`, `local.sh`, `local.vim` and `.env.local`
- `config/templates/vimrc.macos.slate.example`: standalone macOS Vim config template (slate / cool dark, eye-friendly, no machine-specific data)


- `scripts/github-api.sh` and `config/templates/github.env.example` for authenticated GitHub operations without committing tokens

- `.github/CODEOWNERS` and `docs/development/BRANCH-PROTECTION.md` defining protected `main`, required checks and PR governance


- AGENTS.md section 29 defining the natural-language trigger workflow
- Integration tests for the setup workflow in temporary HOME directories

### Fixed

- Fixed: machine setup now honors the detected login shell (`$SHELL`) instead of a literal shell keyword in the request; added `sh` → `~/.profile` support
- Shell detection now prefers the current interpreter (`BASH_VERSION`/`ZSH_VERSION`) over `$SHELL`, so `df-doctor` reports `bash` when running inside Bash even if the login shell is zsh
- CI checkout now uses the PR head branch explicitly, avoiding unavailable merge refs under protected-branch rules
- CI checkout upgraded to `actions/checkout@v7.0.1` to support the repository's SHA-256 Git object format and avoid checkout failures on GitHub runners
- Vim unit test now asserts the macOS/Linux module guard instead of `clipboard=unnamed`, which is unavailable in minimal CI Vim builds




### Changed

- CI lint now passes with ShellCheck 0.10.0 and shfmt 3.10.0: all shell files were formatted with the exact CI flags, and remaining ShellCheck findings were resolved with targeted explanations for intentional literal shell snippets and module-consumed variables

- AGENTS.md now requires an explicit post-change report for every task that modifies repository or machine configuration

### Planned

- Optional eza/fzf/zoxide/Topgrade integrations
- Startup performance benchmark workflow
- Full cross-platform CI matrix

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
