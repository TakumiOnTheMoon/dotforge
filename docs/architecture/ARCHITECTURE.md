# Architecture

## 0. Deviations from the suggested structure

The recommended layout was followed with these deliberate additions/omissions:

- `bootstrap/lib/` was not created: no shared installer code exists yet, and empty placeholder directories are discouraged.
- `shell/core/commands.sh` was added: one command registry is the single source of truth for `df-help`, `df-aliases` and `df-functions`, avoiding duplicated command lists.
- `shell/bash/config.sh` and `shell/zsh/config.sh` were added: they implement the explicit shell-specific loading step without duplicating shared modules.
- `shell/functions/development.sh` was added: the development profile needs at least one real module to justify its existence.
- `packages/dnf/yum.sh` holds the legacy YUM adapter: YUM is a legacy fallback for the same RPM family and does not warrant a new top-level directory.
- `VERSION`, `Makefile` and `scripts/check.sh` were added: version source of truth, simple developer entry points, and combined verification.
- `docs/development/`, `docs/releases/` and six ADRs were added to satisfy the documentation and decision-recording requirements.
- `.github/workflows/release.yml` was intentionally not enabled: release requires explicit approval (see [RELEASE-PROCESS.md](../releases/RELEASE-PROCESS.md)).


## 1. Overview

Dotforge is a set of POSIX `sh` modules sourced by Bash or Zsh startup files. There is no daemon, no interpreter and no mandatory third-party dependency. The repository is the single source of truth; the user's shell rc file contains only a small marked block that points back to the repository.

```mermaid
flowchart LR
  RC[~/.bashrc or ~/.zshrc] --> INIT[shell/init.sh]
  INIT --> CORE[core: helpers, commands, detect, loader]
  INIT --> ALIASES[aliases: common, files, git, OS-specific]
  INIT --> FUNCS[functions: common, packages, system, git]
  INIT --> PLATFORM[platforms: darwin / linux / distro]
  INIT --> SHELL[shell/bash or shell/zsh config]
  INIT --> PROFILE[profiles: default / development / server]
  INIT --> LOCAL[local.sh outside Git]
  FUNCS --> ADAPTERS[packages: homebrew / apt / dnf / yum]
```

## 2. Module boundaries

| Layer | Responsibility | Must not do |
|---|---|---|
| `shell/core/` | detection, helpers, loader, command registry | platform-specific commands, updates |
| `shell/aliases/` | alias definitions and registry entries | mutate files, invoke sudo |
| `shell/functions/` | user-facing commands | auto-run at startup |
| `platforms/` | platform markers and summaries | package implementations |
| `packages/` | adapter-specific plans/execution | modify shell startup behavior |
| `profiles/` | declare feature sets, load extra modules | auto-switch based on root/SSH |
| `bootstrap/` | install/uninstall with backups | overwrite user config silently |
| `config/examples/` | fictional examples | contain real secrets |

## 3. Dependencies

- Core helpers → command registry → detection → loader → everything else.
- `functions/packages.sh` loads exactly one adapter based on `DF_PKG_MANAGER`.
- Profiles may load extra modules through `df_load_module`, which deduplicates by name.
- Local overrides are loaded last and may replace any alias or function.

## 4. Configuration loading flow

```mermaid
flowchart TD
  A[source init.sh] --> B[helpers / commands / detect]
  B --> C[common aliases + functions]
  C --> D[OS modules]
  D --> E[distribution modules]
  E --> F[shell-specific config]
  F --> G[explicit profile]
  G --> H[local.sh override]
  H --> I[ready: DF_INITIALIZED=1]
```

Ordering rules:

1. A guard variable (`DF_INITIALIZED`) prevents double initialization.
2. `DF_LOADED_MODULES` is a colon-delimited list; modules are marked before sourcing to break cycles.
3. Profile is always `DOTFORGE_PROFILE` or `default`. Root, SSH and hostname are never consulted.
4. Local config path is `${DOTFORGE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/dotforge}/local.sh`.

## 5. Platform adaptation

Detection is read-only:

- `uname -s` → `darwin` / `linux`.
- `/etc/os-release` → `ID`, `VERSION_ID`, `PRETTY_NAME`, `ID_LIKE`.
- `uname -m` → `arm64` / `x86_64`.
- `$SHELL` → shell name/version (overridable in tests).
- `command -v` → available package manager.

CentOS Stream is identified from `PRETTY_NAME` / `ID=centos-stream`; CentOS Linux 7/8 is labeled `centos-legacy`; RHEL-compatible systems are labeled `rhel-compatible` and never claimed as official RHEL.

## 6. Package management flow

```mermaid
flowchart TD
  U[df-update] --> P[print plan via adapter]
  P --> D{--dry-run?}
  D -- yes --> R[return 0, no command executed]
  D -- no --> C[confirm]
  C --> I[df_pkg_run index]
  I --> O[df_pkg_outdated]
  O --> G[df_pkg_run upgrade]
  G --> K{--cleanup?}
  K -- yes --> CL[df_pkg_run cleanup]
  K -- no --> E[done]
```

Dry-run prints the plan only. It cannot reliably predict which packages will be upgraded, and the documentation says so explicitly.

## 7. Installation flow

`bootstrap/setup.sh` is a thin wrapper for the natural-language trigger “帮我配置我当前机器的sh配置”. It detects OS/Shell, resolves the rc file, prints a preview and delegates to `bootstrap/install.sh --yes`. The installer itself performs the backup and block replacement shown below.

```mermaid
flowchart TD
  A[install.sh] --> B[detect shell and rc file]
  B --> C[build managed block]
  C --> D[strip existing block if present]
  D --> E[preview + confirm]
  E --> F[backup rc file]
  F --> G[write block]
  G --> H[done]
```

- Markers: `# >>> dotforge >>>` / `# <<< dotforge <<<`.
- Idempotency: generated file is compared with existing file; identical content means no write and no backup.
- Backups never overwrite: timestamp plus numeric suffix.
- No `sudo`, no network, no changes to local config.

## 8. Extension mechanism

- Add a module file and register it with `df_load_module`.
- Add commands to the registry with `df_command_register`.
- Add package behavior by implementing `df_pkg_plan` and `df_pkg_run` in an adapter.
- Users extend behavior in `local.sh`, which is loaded last.

## 9. Error handling

- Missing module: error message and non-zero return from `df_load_module`.
- Unknown option: exit 2; unsupported platform/package manager: exit 1.
- dnf/yum `check-update` exit 100 is normalized to "updates available", not failure.
- Inconsistent installer markers stop the installer before any edit.

## 10. Performance design

- No network calls, updates or large scans at startup.
- Exactly one package adapter is sourced.
- Detection uses a handful of cheap commands; no dependency on external parsing tools beyond `sed`/`tr` where needed.
- Discovery commands read an in-memory registry string.
- Baseline measurement method is documented in [TEST-ENVIRONMENT.md](../testing/TEST-ENVIRONMENT.md); no fabricated numbers are published.

## 11. Compatibility strategy

Shared modules use POSIX `sh` syntax so Bash 3.2 and Zsh 5.x can source the same files. Platform differences are isolated in detection and package adapters. See [COMPATIBILITY.md](COMPATIBILITY.md).

## 12. Vim configuration management

Vim config is a separate track from shell config:

```mermaid
flowchart TD
  VIMRC[~/.vimrc managed block] --> INIT[vim/init.vim]
  INIT --> COMMON[vim/common.vim]
  INIT --> PLATFORM{macOS or Linux}
  PLATFORM --> MAC[vim/macos.vim]
  PLATFORM --> LIN[vim/linux.vim]
  INIT --> THEME[vim/theme.vim]
  INIT --> LOCAL[local.vim outside Git]
```

- `vim/common.vim` is platform-neutral; `vim/macos.vim` and `vim/linux.vim` are deliberately separate.
- `vim/theme.vim` is sourced after the platform colorscheme so highlight overrides are not lost.
- `bootstrap/install-vim.sh` / `uninstall-vim.sh` use the same non-destructive marker/backup discipline as shell config.
- Linux settings are designed but not yet sourced from a real Linux host; see [COMPATIBILITY.md](COMPATIBILITY.md).
