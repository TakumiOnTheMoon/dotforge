" macOS-specific Vim settings.
if exists('g:loaded_dotforge_vim_macos')
  finish
endif
let g:loaded_dotforge_vim_macos = 1

" slate ships with macOS system Vim; fall back quietly if unavailable.
if !empty(globpath(&runtimepath, 'colors/slate.vim'))
  colorscheme slate
endif

" macOS system clipboard works with 'unnamed' in terminal Vim.
set clipboard=unnamed
