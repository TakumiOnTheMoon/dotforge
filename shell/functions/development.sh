# shellcheck shell=sh
# Optional developer helpers. Only loaded by the development profile.

df_dev_info() {
  printf 'profile: development\n'
  printf 'shell:   %s %s\n' "$DF_SHELL_NAME" "$DF_SHELL_VERSION"
  for _df_dev_tool in node python3 docker brew git; do
    if df_has_cmd "$_df_dev_tool"; then
      printf '%-8s %s\n' "$_df_dev_tool" "$(command -v "$_df_dev_tool")"
    else
      printf '%-8s not installed\n' "$_df_dev_tool"
    fi
  done
  unset _df_dev_tool
}

df_command_register 'df_dev_info|function|all|-|show development tool locations'
