# shellcheck shell=sh
# Discovery commands backed by the single command registry.

df_help() {
  _df_filter=${1:-all}
  printf '%-16s %-10s %-18s %-16s %s\n' COMMAND CATEGORY PLATFORMS DEPS DESCRIPTION
  printf '%-16s %-10s %-18s %-16s %s\n' ------- -------- ---------- ---- -----------
  df_command_records | while IFS='|' read -r _df_name _df_cat _df_plat _df_deps _df_desc; do
    [ -z "$_df_name" ] && continue
    if [ "$_df_filter" != all ] && [ "$_df_cat" != "$_df_filter" ]; then
      continue
    fi
    printf '%-16s %-10s %-18s %-16s %s\n' "$_df_name" "$_df_cat" "$_df_plat" "$_df_deps" "$_df_desc"
  done
  unset _df_filter
}

df_aliases() {
  df_help alias
}

df_functions() {
  df_help function
}

df_profile_info() {
  printf 'profile=%s features=%s\n' "${DF_PROFILE:-unknown}" "${DF_PROFILE_FEATURES:-none}"
}


df_command_register 'df_profile_info|function|all|-|show active profile and features'

df_command_register 'df_help|function|all|-|show command catalog (alias: df-help)'
df_command_register 'df_aliases|function|all|-|list aliases (alias: df-aliases)'
df_command_register 'df_functions|function|all|-|list functions (alias: df-functions)'
