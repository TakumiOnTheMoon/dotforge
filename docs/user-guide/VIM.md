# Vim Configuration

Dotforge manages Vim configuration separately from shell configuration.

## Observed baselines

| Machine | User Vim config | Action |
|---|---|---|
| macOS host A | existing user `~/.vimrc` | used as migration baseline |
| macOS host B | no user `~/.vimrc` (only system Vim config) | no user config to merge |

Both observed hosts use macOS system Vim 9.1. Since one host had no user config, the shared baseline comes from the host that had one.

## Files

| File | Purpose |
|---|---|
| `vim/init.vim` | loader: detects platform, sources common + platform + theme + local |
| `vim/common.vim` | shared settings (indent, search, UI, autocmds) |
| `vim/macos.vim` | macOS-only: `slate` colorscheme, `clipboard=unnamed` |
| `vim/linux.vim` | Linux-only: `desert` fallback, `clipboard=unnamedplus` only with `+clipboard` |
| `vim/theme.vim` | 256-color highlights applied after the platform colorscheme |

macOS and Linux are deliberately separate files; a `g:dotforge_vim_platform` override exists for tests.
| `config/templates/vimrc.macos.slate.example` | standalone macOS `~/.vimrc` template (slate / cool dark, no machine-specific data) |



## Install

```sh
./bootstrap/install-vim.sh
```

The installer:

- backs up existing `~/.vimrc` under `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/backups/`
- writes only a marked block:

```vim
" >>> dotforge-vim >>>
" Dotforge Vim configuration — managed block, do not edit manually
source "/path/to/dotforge/vim/init.vim"
" <<< dotforge-vim <<<
```

- is idempotent: same configuration means no write and no new backup
- uses `--yes` for automation; never uses sudo

Verify:

```sh
vim --clean -S "$HOME/Developer/dotforge/vim/init.vim"
```

## Standalone macOS vimrc template

For users who prefer a single self-contained `~/.vimrc` instead of the Dotforge loader:

```sh
cp config/templates/vimrc.macos.slate.example ~/.vimrc
```

Back up the existing file first. The template contains no machine names, accounts, IPs or secrets.


## Local override

Machine-specific Vim settings live outside Git:

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.vim
```

`./bootstrap/init-local.sh` creates it from `config/templates/local.vim.example` on first run. It is loaded last and may override any Dotforge setting. Do not put secrets there.

## Uninstall

```sh
./bootstrap/uninstall-vim.sh
```

Only the managed block is removed; user Vim config and `local.vim` are preserved.

## Behavioral changes from the observed config

- `autocmd`s are grouped to avoid duplicates when reloading.
- `<Esc><Esc>` mapping is `<silent>`.
- `set t_Co=256` was removed; modern Vim detects terminal colors.
- `colorscheme slate` is guarded so a missing colorscheme does not error.
- Terminal cursor-shape sequences are skipped when `TERM=dumb` or in GUI Vim.
- Linux clipboard is only set when Vim has `+clipboard`.

No default mapping was added for force quit, file writing or shell commands.
