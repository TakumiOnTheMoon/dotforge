# Vim Migration Notes

Final standalone macOS template is tracked at `config/templates/vimrc.macos.slate.example` (113 lines, slate / cool dark, no machine-specific data).


# Vim Migration Notes

## Sources

- macOS host A: existing user `~/.vimrc`, native Vim 9.1 (macOS arm64)
- macOS host B: no user-level Vim config found; only system Vim config

## Kept from the observed config

- 4-space indentation with `expandtab`; 2-space override for `sh` and `sql`
- `.hql` mapped to SQL filetype
- search: `hlsearch`, `incsearch`, `ignorecase`, `smartcase`, `<Esc><Esc>` clear
- UI: line numbers, cursor line, matching brackets, colorcolumn 120, scrolloff 5
- history 1000, `backspace=indent,eol,start`
- UTF-8, dark background, 256-color highlight palette
- Insert-mode cursor line off, Normal-mode on
- Terminal cursor-shape sequences

## Optimized

- `autocmd` rules moved into `augroup` blocks with `autocmd!` to prevent duplicates on reload.
- `<Esc><Esc>` mapping made `<silent>`.
- `set t_Co=256` removed; Vim 9 detects terminal color capability.
- `colorscheme slate` guarded with `globpath()` so a missing theme is not an error.
- Cursor-shape sequences skipped when `TERM=dumb` or in GUI Vim.
- `colorscheme` is selected in the platform file; highlights are applied in `theme.vim` afterwards, so they cannot be overwritten.
- Linux clipboard uses `unnamedplus` only when Vim has `+clipboard`.

## Split rationale

macOS uses `clipboard=unnamed` and prefers `slate`. Linux uses `desert` as a widely available fallback and conditional `unnamedplus`. These differences are concrete, so they live in `vim/macos.vim` and `vim/linux.vim` rather than being hidden in conditionals inside a single file.

## Not migrated

- No plugin manager, plugin installation or network fetch was added.
- No Neovim Lua config; native Vim 9 remains the target.
- No changes were made to either machine's `~/.vimrc` in this task.
