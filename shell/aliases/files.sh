# shellcheck shell=sh
# File/system aliases that are portable across macOS and Linux.

alias dfspace='df -h'
alias duh='du -sh'
alias cls='clear'
alias path='printf "%s\n" "$PATH" | tr ":" "\n"'

df_command_register 'dfspace|alias|all|-|show filesystem usage (df -h)'
df_command_register 'duh|alias|all|-|summarize current directory size'
df_command_register 'cls|alias|all|-|clear terminal'
df_command_register 'path|alias|all|-|print PATH one entry per line'
