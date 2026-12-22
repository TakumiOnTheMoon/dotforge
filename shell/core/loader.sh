# shellcheck shell=sh
# loader.sh — idempotent module loading with cycle protection.

DF_LOADED_MODULES=":"

df_module_loaded() {
  case $DF_LOADED_MODULES in
    *":$1:"*) return 0 ;;
    *) return 1 ;;
  esac
}

df_mark_module() {
  DF_LOADED_MODULES="$DF_LOADED_MODULES$1:"
}

# df_load_module PATH [NAME]
# Marking before sourcing prevents circular loading.
df_load_module() {
  _df_path=$1
  _df_name=${2:-$(basename "$_df_path")}
  if df_module_loaded "$_df_name"; then
    return 0
  fi
  if [ ! -f "$_df_path" ]; then
    df_msg error "module not found: $_df_path"
    return 1
  fi
  df_mark_module "$_df_name"
  . "$_df_path"
}
