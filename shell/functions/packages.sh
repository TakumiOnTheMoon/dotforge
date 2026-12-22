# shellcheck shell=sh
# Unified package management helpers. Adapters implement df_pkg_plan/df_pkg_run.

DF_SUDO_BIN="${DF_SUDO_BIN:-sudo}"

df_priv() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    "$DF_SUDO_BIN" "$@"
  fi
}

df_pkg_use_manager() {
  DF_PKG_MANAGER=$1
  case $DF_PKG_MANAGER in
    homebrew) df_load_module "$DF_ROOT/packages/homebrew/adapter.sh" pkg-homebrew ;;
    apt) df_load_module "$DF_ROOT/packages/apt/adapter.sh" pkg-apt ;;
    dnf) df_load_module "$DF_ROOT/packages/dnf/adapter.sh" pkg-dnf ;;
    yum) df_load_module "$DF_ROOT/packages/dnf/yum.sh" pkg-yum ;;
    *) return 1 ;;
  esac
}

df_pkg_manager_name() {
  if [ "$DF_PKG_MANAGER" = unknown ]; then
    df_detect_pkg_manager || :
    df_pkg_use_manager "$DF_PKG_MANAGER" || :
  fi
  printf '%s\n' "$DF_PKG_MANAGER"
}

df_pkg_available() {
  case "$(df_pkg_manager_name)" in
    homebrew | apt | dnf | yum) return 0 ;;
    *) return 1 ;;
  esac
}

# dnf/yum check-update exits 100 when updates are available; that is not an error.
df_pkg_outdated() {
  df_pkg_run outdated
  _df_rc=$?
  case $(df_pkg_manager_name) in
    dnf | yum) [ "$_df_rc" -eq 100 ] && _df_rc=0 ;;
  esac
  _df_pkg_outdated_rc=$_df_rc
  unset _df_rc
  return "$_df_pkg_outdated_rc"
}

df_packages() {
  if ! df_pkg_available; then
    df_msg error "no supported package manager detected"
    return 1
  fi
  df_pkg_run list
}

df_outdated() {
  if ! df_pkg_available; then
    df_msg error "no supported package manager detected"
    return 1
  fi
  df_pkg_outdated
}

df_update() {
  _df_dry=0
  _df_cleanup=0
  _df_yes=0
  _df_manager=
  while [ $# -gt 0 ]; do
    case $1 in
      --help | -h)
        cat << 'EOF'
Usage: df-update [--dry-run] [--cleanup] [--yes] [--manager NAME]

  --dry-run      Print the execution plan only; no command is executed.
                 It cannot predict which packages would be upgraded.
  --cleanup      Also run the optional cleanup step (explicit only).
  --yes          Skip the interactive confirmation (for automation).
  --manager NAME Override detection: homebrew|apt|dnf|yum.
  --help         Show this help.

Updates are only performed when you run this command. Dotforge never
updates packages at shell startup.
EOF
        return 0
        ;;
      --dry-run) _df_dry=1 ;;
      --cleanup) _df_cleanup=1 ;;
      --yes | -y) _df_yes=1 ;;
      --manager)
        shift
        [ $# -gt 0 ] || {
          df_msg error '--manager requires a value'
          return 2
        }
        _df_manager=$1
        ;;
      --manager=*) _df_manager=${1#*=} ;;
      *)
        df_msg error "unknown option: $1"
        return 2
        ;;
    esac
    shift
  done

  if [ -n "$_df_manager" ]; then
    df_pkg_use_manager "$_df_manager" || {
      df_msg error "unsupported package manager: $_df_manager"
      return 2
    }
  fi

  if ! df_pkg_available; then
    df_msg error "no supported package manager detected on this platform"
    return 1
  fi

  _df_mgr=$(df_pkg_manager_name)
  printf 'Dotforge update plan (manager: %s)\n' "$_df_mgr"
  df_pkg_plan index
  df_pkg_plan outdated
  df_pkg_plan upgrade
  if [ "$_df_cleanup" -eq 1 ]; then
    df_pkg_plan cleanup
  else
    printf 'cleanup: skipped (use --cleanup to opt in)\n'
  fi

  if [ "$_df_dry" -eq 1 ]; then
    printf 'DRY-RUN: plan printed only; no command was executed.\n'
    return 0
  fi

  if [ "$_df_yes" -eq 0 ] && ! df_confirm 'Proceed with package index refresh and upgrade?'; then
    df_msg skip 'update cancelled by user'
    return 1
  fi

  df_pkg_run index || {
    df_msg error 'package index refresh failed'
    return 1
  }
  df_pkg_outdated || df_msg warn 'unable to list outdated packages; continuing'
  df_pkg_run upgrade || {
    df_msg error 'package upgrade failed'
    return 1
  }
  if [ "$_df_cleanup" -eq 1 ]; then
    df_pkg_run cleanup || df_msg warn 'cleanup failed; upgrade already completed'
  fi
  df_msg ok 'package update finished'
  return 0
}

alias df-update='df_update'
alias df-outdated='df_outdated'
alias df-packages='df_packages'

df_command_register 'df_update|function|all|-|refresh index and upgrade packages (alias: df-update)'
df_command_register 'df_outdated|function|all|-|list upgradable packages (alias: df-outdated)'
df_command_register 'df_packages|function|all|-|list installed packages (alias: df-packages)'

if [ "$DF_PKG_MANAGER" != unknown ]; then
  df_pkg_use_manager "$DF_PKG_MANAGER" || :
fi
