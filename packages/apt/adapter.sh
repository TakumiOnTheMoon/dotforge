# shellcheck shell=sh
# shellcheck disable=SC2016  # dpkg-query format string is intentionally literal

# APT adapter (Ubuntu/Debian). No dist-upgrade, no automatic autoremove.

DF_APT_BIN="${DF_APT_BIN:-apt}"
DF_APT_GET_BIN="${DF_APT_GET_BIN:-apt-get}"
DF_DPKG_QUERY_BIN="${DF_DPKG_QUERY_BIN:-dpkg-query}"

df_pkg_plan() {
  case $1 in
    index) printf 'refresh package index: apt-get update\n' ;;
    outdated) printf 'list upgradable packages: apt list --upgradable\n' ;;
    upgrade) printf 'upgrade installed packages: apt-get upgrade (no dist-upgrade)\n' ;;
    cleanup) printf 'remove unused packages: apt-get autoremove (explicit only)\n' ;;
    list) printf 'list installed packages: dpkg-query\n' ;;
    *)
      printf 'unknown action: %s\n' "$1"
      return 1
      ;;
  esac
}

df_pkg_run() {
  case $1 in
    index) df_priv "$DF_APT_GET_BIN" update ;;
    outdated) "$DF_APT_BIN" list --upgradable ;;
    upgrade) df_priv "$DF_APT_GET_BIN" upgrade ;;
    cleanup) df_priv "$DF_APT_GET_BIN" autoremove ;;
    list) "$DF_DPKG_QUERY_BIN" -W -f='${Package} ${Version}\n' ;;
    *)
      df_msg error "unknown package action: $1"
      return 1
      ;;
  esac
}
