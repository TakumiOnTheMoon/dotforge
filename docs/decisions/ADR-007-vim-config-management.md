# ADR-007: Platform-separated Vim Configuration Management
- Status: Superseded by ADR-008 (template-only dotfile management)
- Date: 2026-12-22

## Context

The user maintains Vim configuration on multiple macOS machines, but only one host has a user-level `.vimrc`. Another host has none. macOS and Linux differ in clipboard integration and available colorschemes, so a single merged Vim file would encode platform assumptions.

## Decision

Store Vim configuration in `vim/` with:

- `common.vim` for platform-independent settings
- `macos.vim` and `linux.vim` for platform-specific settings, selected by `vim/init.vim`
- `theme.vim` loaded after the platform colorscheme
- a local override at `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.vim`
- non-destructive `bootstrap/install-vim.sh` / `uninstall-vim.sh` with marker blocks and backups

## Alternatives

- Keep editing `~/.vimrc` by hand on each machine: drift and no backup discipline.
- One universal `.vimrc`: forces macOS clipboard/color assumptions onto Linux.
- Use Neovim Lua: unnecessary for native Vim 9 users and changes the runtime requirement.

## Consequences

- Positive: macOS/Linux differences are explicit; baseline is reproducible; config is testable with `vim -Nu NONE`.
- Negative: Vim script is a separate language from the shell modules; Linux settings are designed but not yet sourced from a real Linux host.
