# Functions

Functions are available as `df_<name>` and, where noted, through a hyphenated alias.

## Discovery

| Function | Alias | Purpose |
|---|---|---|
| `df_help [category]` | `df-help` | Show command catalog; categories: `alias`, `function`, `all` |
| `df_aliases` | `df-aliases` | Show aliases only |
| `df_functions` | `df-functions` | Show functions only |
| `df_profile_info` | — | Show active profile and features |
| `df_shell_info` | — | Show shell name and version |

## Package management

| Function | Alias | Purpose |
|---|---|---|
| `df_update [--dry-run] [--cleanup] [--yes] [--manager NAME]` | `df-update` | Refresh index, list updates, upgrade packages |
| `df_outdated` | `df-outdated` | List upgradable packages |
| `df_packages` | `df-packages` | List installed packages |

See [PACKAGE-MANAGEMENT.md](PACKAGE-MANAGEMENT.md).

## Diagnostics

| Function | Alias | Purpose |
|---|---|---|
| `df_doctor` | `df-doctor` | Read-only environment report with OK/WARN/ERROR/SKIP |

## Git (read-only)

| Function | Purpose |
|---|---|
| `df_git_branch` | Print current branch |
| `df_git_changed` | Print `git status --short` |
| `df_git_log [count]` | Print recent commits (default 10) |

## Development profile

| Function | Purpose |
|---|---|
| `df_dev_info` | Print shell and development tool locations |

## Internal helpers

`df_has_cmd`, `df_priv`, `df_pkg_plan`, `df_pkg_run`, `df_load_module` and detection functions are internal APIs. See [MODULES.md](../architecture/MODULES.md) before using them in custom modules.
