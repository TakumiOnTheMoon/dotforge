" Linux-specific Vim settings. Kept separate from macOS deliberately.
if exists('g:loaded_dotforge_vim_linux')
  finish
endif
let g:loaded_dotforge_vim_linux = 1

" Many Linux distributions do not ship slate; desert is widely available.
if !empty(globpath(&runtimepath, 'colors/desert.vim'))
  colorscheme desert
endif

" 'unnamedplus' requires Vim compiled with +clipboard; never force it.
if has('clipboard')
  set clipboard=unnamedplus
endif
