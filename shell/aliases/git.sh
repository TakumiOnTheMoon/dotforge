# shellcheck shell=sh
# Read-only Git shortcuts. No force push, reset --hard or bulk deletion.

alias gs='git status'
alias gd='git diff'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'
alias gshow='git show'

df_command_register 'gs|alias|all|git|git status'
df_command_register 'gd|alias|all|git|git diff'
df_command_register 'gb|alias|all|git|git branch'
df_command_register 'glog|alias|all|git|git log graph'
df_command_register 'gshow|alias|all|git|git show'
