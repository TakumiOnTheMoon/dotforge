" Dotforge Vim loader. Source this file from ~/.vimrc.
if exists('g:loaded_dotforge_vim')
  finish
endif
let g:loaded_dotforge_vim = 1

let s:root = fnamemodify(expand('<sfile>:p'), ':h:h')

" Tests may force a platform with: let g:dotforge_vim_platform = 'linux'
let s:platform = get(g:, 'dotforge_vim_platform', '')
if s:platform ==# ''
  if has('macunix') || has('mac')
    let s:platform = 'macos'
  elseif has('unix')
    let s:platform = 'linux'
  else
    let s:platform = 'unsupported'
  endif
endif

execute 'source ' . fnameescape(s:root . '/vim/common.vim')

if s:platform ==# 'macos'
  execute 'source ' . fnameescape(s:root . '/vim/macos.vim')
elseif s:platform ==# 'linux'
  execute 'source ' . fnameescape(s:root . '/vim/linux.vim')
else
  echohl WarningMsg
  echomsg '[dotforge] unsupported Vim platform; common settings only'
  echohl None
endif

execute 'source ' . fnameescape(s:root . '/vim/theme.vim')

let s:config_dir = get(g:, 'dotforge_vim_config_dir', '')
if s:config_dir ==# ''
  if $XDG_CONFIG_HOME !=# ''
    let s:config_dir = $XDG_CONFIG_HOME . '/dotforge'
  else
    let s:config_dir = $HOME . '/.config/dotforge'
  endif
endif
let s:local = s:config_dir . '/local.vim'
if filereadable(s:local)
  execute 'source ' . fnameescape(s:local)
endif

unlet s:root s:platform s:config_dir s:local
