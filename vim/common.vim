" Dotforge shared Vim settings. Safe on macOS and Linux Vim 9.
if exists('g:loaded_dotforge_vim_common')
  finish
endif
let g:loaded_dotforge_vim_common = 1

set encoding=utf-8
set background=dark
syntax on
filetype plugin indent on

set number
set cursorline
set showmatch
set colorcolumn=120
set ruler
set wildmenu
set laststatus=2

set hlsearch
set incsearch
set ignorecase
set smartcase
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>

set autoindent
set smartindent
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set backspace=indent,eol,start
set history=1000
set scrolloff=5

augroup dotforge_filetypes
  autocmd!
  autocmd FileType sh,sql setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
  autocmd BufNewFile,BufRead *.hql setlocal filetype=sql
augroup END

augroup dotforge_cursorline
  autocmd!
  autocmd InsertEnter * setlocal nocursorline
  autocmd InsertLeave * setlocal cursorline
augroup END

if !has('gui_running') && &term !=# 'dumb'
  let &t_SI = "\<Esc>[5 q"
  let &t_SR = "\<Esc>[4 q"
  let &t_EI = "\<Esc>[1 q"
endif
