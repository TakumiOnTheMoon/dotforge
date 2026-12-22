" 256-color highlights from the original macOS config.
" Loaded after the platform colorscheme so it is never overwritten.
if exists('g:loaded_dotforge_vim_theme')
  finish
endif
let g:loaded_dotforge_vim_theme = 1

if &t_Co >= 256 || has('gui_running')
  highlight String ctermfg=114
  highlight Constant ctermfg=216
  highlight Comment ctermfg=109
  highlight Statement ctermfg=139
  highlight Type ctermfg=110
  highlight Identifier ctermfg=253
  highlight Normal ctermfg=252
endif
