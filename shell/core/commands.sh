# shellcheck shell=sh
# commands.sh — one lightweight registry used by df-help/df-aliases/df-functions.
# Record format: NAME|CATEGORY|PLATFORMS|OPTIONAL_DEPS|DESCRIPTION
# Records are separated by ';' to avoid newline handling differences in sh.

DF_COMMAND_REGISTRY=""

df_command_register() {
  if [ -z "$DF_COMMAND_REGISTRY" ]; then
    DF_COMMAND_REGISTRY="$*"
  else
    DF_COMMAND_REGISTRY="$DF_COMMAND_REGISTRY;$*"
  fi
}

df_command_records() {
  printf '%s\n' "$DF_COMMAND_REGISTRY" | tr ';' '\n'
}
