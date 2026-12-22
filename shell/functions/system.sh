# shellcheck shell=sh
# System information and read-only diagnostics.

df_shell_info() {
  printf 'shell=%s version=%s\n' "$DF_SHELL_NAME" "$DF_SHELL_VERSION"
}

df_doctor_line() {
  printf '%-5s %-24s %s\n' "$1" "$2" "$3"
}

df_doctor() {
  printf 'Dotforge doctor (version %s)\n' "$(df_version)"
  df_doctor_line OK dotforge-root "$DF_ROOT"
  if [ -n "${DF_INITIALIZED:-}" ]; then
    df_doctor_line OK config-load 'initialized'
  else
    df_doctor_line ERROR config-load 'not initialized'
  fi

  case $DF_OS in
    darwin | linux) df_doctor_line OK os "$DF_OS" ;;
    *) df_doctor_line ERROR os "$DF_OS" ;;
  esac
  case $DF_DISTRO_ID in
    unknown) df_doctor_line WARN distro "$DF_DISTRO_PRETTY_NAME" ;;
    centos-legacy) df_doctor_line WARN distro "$DF_DISTRO_PRETTY_NAME (legacy, limited support)" ;;
    *) df_doctor_line OK distro "$DF_DISTRO_ID ($DF_DISTRO_PRETTY_NAME)" ;;
  esac
  case $DF_ARCH in
    arm64 | x86_64) df_doctor_line OK arch "$DF_ARCH" ;;
    *) df_doctor_line WARN arch "$DF_ARCH" ;;
  esac
  case $DF_SHELL_NAME in
    bash | zsh) df_doctor_line OK shell "$DF_SHELL_NAME $DF_SHELL_VERSION" ;;
    *) df_doctor_line WARN shell "$DF_SHELL_NAME" ;;
  esac
  case ${DF_PROFILE:-unknown} in
    default | development | server) df_doctor_line OK profile "$DF_PROFILE" ;;
    *) df_doctor_line ERROR profile "${DF_PROFILE:-unknown}" ;;
  esac

  case $(df_pkg_manager_name) in
    unknown) df_doctor_line WARN package-manager 'not detected' ;;
    *) df_doctor_line OK package-manager "$(df_pkg_manager_name)" ;;
  esac

  if [ "${DF_LOCAL_CONFIG_LOADED:-0}" -eq 1 ]; then
    df_doctor_line OK local-config "$(df_local_config_path)"
  else
    df_doctor_line SKIP local-config 'not present'
  fi

  for _df_tool in brew eza bat fzf zoxide starship chezmoi topgrade; do
    if df_has_cmd "$_df_tool"; then
      df_doctor_line OK "tool:$_df_tool" installed
    else
      df_doctor_line SKIP "tool:$_df_tool" 'not installed (optional)'
    fi
  done
  unset _df_tool

  if [ "$DF_OS" = darwin ] && [ "$DF_SHELL_NAME" = bash ]; then
    case $DF_SHELL_VERSION in
      3.*) df_doctor_line WARN compatibility 'macOS bash 3.2; shared modules are POSIX sh' ;;
    esac
  fi
  if [ "$DF_DISTRO_ID" = centos-legacy ]; then
    df_doctor_line WARN compatibility 'CentOS Linux 7/8 legacy: YUM support is experimental'
  fi
}

alias df-doctor='df_doctor'

df_command_register 'df_doctor|function|all|-|read-only environment diagnostics (alias: df-doctor)'
df_command_register 'df_shell_info|function|all|-|show current shell and version'
