# shellcheck shell=sh
# Homebrew package adapter (macOS; also usable if brew exists on Linux).

df_pkg_plan() {
  case $1 in
    index) printf 'refresh Homebrew index: brew update\n' ;;
    outdated) printf 'list upgradable formulae: brew outdated\n' ;;
    upgrade) printf 'upgrade formulae: brew upgrade\n' ;;
    cleanup) printf 'clean old downloads: brew cleanup (explicit only)\n' ;;
    list) printf 'list installed formulae: brew list --formula\n' ;;
    *)
      printf 'unknown action: %s\n' "$1"
      return 1
      ;;
  esac
}

df_pkg_run() {
  case $1 in
    index) brew update ;;
    outdated) brew outdated ;;
    upgrade) brew upgrade ;;
    cleanup) brew cleanup ;;
    list) brew list --formula ;;
    *)
      df_msg error "unknown package action: $1"
      return 1
      ;;
  esac
}
