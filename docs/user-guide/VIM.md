# Vim Configuration

Dotforge manages Vim configuration as a **public template + local managed block**, not as a runtime plugin framework.

## Single source of truth

- `config/templates/vimrc.macos.slate.example`: final macOS Vim config (slate / cool dark, eye-friendly)
- `config/templates/vimrc.linux.example`: Linux Vim config (`habamax`/`desert` fallback, conditional `unnamedplus`)
- `~/.vimrc`: local file with a Dotforge managed block; never committed
- `~/.config/dotforge/local.vim`: optional local overrides; never committed

Linux Vim config should be a separate template (`config/templates/vimrc.linux.example`); macOS and Linux are never merged into one file.

## Apply

```sh
./bootstrap/apply-template.sh --target vim          # macOS
./bootstrap/apply-template.sh --target vim-linux    # Linux
./bootstrap/apply-template.sh --target vim --yes
./bootstrap/apply-template.sh --target vim-linux --yes
```

The installer:

- backs up `~/.vimrc` to `~/.dotforge-backups/`
- writes a managed block:

```vim
" >>> dotforge-vim >>>
...template content...
" <<< dotforge-vim <<<
```

- is idempotent: same template means no write and no new backup

## Remove

```sh
./bootstrap/apply-template.sh --target vim --remove
```

Only the managed block is removed; other Vim config and `local.vim` are preserved.

## Verify

```sh
vim -Nu config/templates/vimrc.macos.slate.example -i NONE -es -c 'messages' -c 'qa!'
```

Visual checks (must be done by eye in Terminal.app): colors, cursor shapes, status line, search highlight, Chinese display.

## Keymap cheat sheet

| Key | Action |
|---|---|
| `Esc Esc` | clear search highlight |
| `,<Space>` | clear search highlight |
| `,b` | list buffers |
| `,s` | horizontal split |
| `,v` | vertical split |
| `,f` | `:find ` |
| `,g` | `:grep! ` |

Native Vim keys are preserved.
