# shellcheck shell=sh
# Read-only Git helpers. Mutating operations are intentionally omitted.

df_git_branch() {
  git rev-parse --abbrev-ref HEAD
}

df_git_changed() {
  git status --short
}

df_git_log() {
  git log --oneline --decorate -n "${1:-10}"
}

df_command_register 'df_git_branch|function|all|git|print current branch'
df_command_register 'df_git_changed|function|all|git|show working tree changes'
df_command_register 'df_git_log|function|all|git|show recent commits (count optional)'
