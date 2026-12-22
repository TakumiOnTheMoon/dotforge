# Module Specification

## Naming

- Files: lowercase with underscores for shell modules (`detect.sh`, `common.sh`).
- Functions: `df_<area>_<action>` for internal helpers; `df_<command>` for user commands.
- Aliases: lowercase, short, no hyphen unless namespaced with `df-`.
- Registry: `NAME|CATEGORY|PLATFORMS|OPTIONAL_DEPS|DESCRIPTION`, records separated by `;`.

## Loading contract

- All shared modules are sourced through `df_load_module PATH [NAME]`.
- A module must be safe to source twice; the loader normally prevents the second load.
- Modules are marked before sourcing to avoid circular dependencies.
- Modules must not assume a fixed username, home directory or install prefix.

## Input and output

- Detection functions set documented `DF_*` variables and return 0/1.
- `df_pkg_plan ACTION` prints a human-readable plan line to stdout.
- `df_pkg_run ACTION` executes the corresponding command and returns its exit status.
- User commands print readable output and return 0 on success, 1 on runtime failure, 2 on usage error.

## Dependencies

- Declare optional tools in the registry `OPTIONAL_DEPS` field and in `df-doctor`.
- Shared modules may rely only on POSIX utilities (`command`, `printf`, `sed`, `tr`, `grep`, `awk`).
- No module may install missing dependencies.

## Platform declaration

- Platform-specific modules live under `platforms/` and are loaded from an explicit `case` in `shell/init.sh`.
- Aliases that only work on one OS live in `shell/aliases/macos.sh` or `linux.sh`.
- Package implementations live under `packages/` and are selected by `DF_PKG_MANAGER`.

## Shell compatibility

- Shared modules: POSIX `sh`; no arrays, `local`, `[[ ]]`, `${var,,}` or process substitution.
- Bash-only code: `shell/bash/` only.
- Zsh-only code: `shell/zsh/` only.
- macOS Bash 3.2 is the compatibility floor.

## Error handling

- Use `df_msg error|warn|ok|skip` for consistent messages.
- Fail safely: unknown commands produce errors, not silent success.
- Never run privileged commands at startup; privilege use is limited to explicit `df-update` steps via `df_priv`.

## Test requirements

- Each new module needs at least one unit test.
- Behavior that changes user config needs an integration test with a temporary HOME.
- Platform classification needs fixtures under `tests/fixtures/`.
- Tests must not update real packages or modify real shell configuration.
