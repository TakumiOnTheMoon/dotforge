# shellcheck shell=sh
# Common aliases — platform independent, low risk, no native command override.

alias ll='ls -lah'
alias la='ls -A'
alias lr='ls -rtl'
alias lt='ls -lt'
alias ..='cd ..'
alias ...='cd ../..'

alias df-help='df_help'
alias df-aliases='df_aliases'
alias df-functions='df_functions'

df_command_register 'll|alias|all|-|list files with details (ls -lah)'
df_command_register 'la|alias|all|-|list hidden files (ls -A)'
df_command_register 'lr|alias|all|-|reverse time sort (ls -rtl)'
df_command_register 'lt|alias|all|-|time sort (ls -lt)'
df_command_register '..|alias|all|-|go up one directory'
df_command_register '...|alias|all|-|go up two directories'
df_command_register 'df-help|alias|all|-|show command catalog'
df_command_register 'df-aliases|alias|all|-|list aliases by category'
df_command_register 'df-functions|alias|all|-|list functions by category'
