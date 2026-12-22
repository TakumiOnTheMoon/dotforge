# shellcheck shell=sh
# helpers.sh — portable helpers shared by all Dotforge modules.
# Must stay POSIX sh compatible (no arrays, no local, no bashisms).

df_has_cmd() {
  command -v "$1" > /dev/null 2>&1
}

df_is_true() {
  case "$1" in
    1 | true | TRUE | yes | YES | on | ON) return 0 ;;
    *) return 1 ;;
  esac
}

df_path_has() {
  case ":$PATH:" in
    *":$1:"*) return 0 ;;
    *) return 1 ;;
  esac
}

# XDG Base Directory compatible config location.
df_data_dir() {
  printf '%s\n' "${DOTFORGE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/dotforge}"
}

df_local_config_path() {
  printf '%s\n' "$(df_data_dir)/local.sh"
}

df_repo_root() {
  printf '%s\n' "${DOTFORGE_ROOT:-}"
}

df_version() {
  if [ -z "${DF_VERSION:-}" ]; then
    DF_VERSION=$(cat "$(df_repo_root)/VERSION" 2> /dev/null || printf 'unknown')
  fi
  printf '%s\n' "$DF_VERSION"
}

df_msg() {
  _df_level=$1
  shift
  case $_df_level in
    error) printf '[dotforge] ERROR: %s\n' "$*" >&2 ;;
    warn) printf '[dotforge] WARN: %s\n' "$*" >&2 ;;
    ok) printf '[dotforge] OK: %s\n' "$*" ;;
    skip) printf '[dotforge] SKIP: %s\n' "$*" ;;
    *) printf '[dotforge] %s\n' "$*" ;;
  esac
  unset _df_level
}

# Confirmation for interactive actions. DF_ASSUME_YES=1 is only used by tests
# and by explicit non-interactive automation.
df_confirm() {
  [ "${DF_ASSUME_YES:-}" = 1 ] && return 0
  [ -n "${DF_ASSUME_YES:-}" ] && [ "$DF_ASSUME_YES" != 0 ] && return 1
  printf '%s [y/N] ' "$1"
  if [ ! -t 0 ]; then
    printf '\n'
    return 1
  fi
  read -r _df_answer || return 1
  case $_df_answer in
    y | Y | yes | YES | Yes) return 0 ;;
    *) return 1 ;;
  esac
}
