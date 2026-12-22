# shellcheck shell=sh
# DNF adapter (CentOS Stream / RHEL / RHEL-compatible).

DF_DNF_BIN="${DF_DNF_BIN:-dnf}"

df_pkg_plan() {
  case $1 in
    index) printf 'refresh metadata and check updates: dnf check-update\n' ;;
    outdated) printf 'list available updates: dnf check-update\n' ;;
    upgrade) printf 'upgrade packages: dnf upgrade (no distribution upgrade)\n' ;;
    cleanup) printf 'remove unused packages: dnf autoremove (explicit only)\n' ;;
    list) printf 'list installed packages: dnf list installed\n' ;;
    *)
      printf 'unknown action: %s\n' "$1"
      return 1
      ;;
  esac
}

df_pkg_run() {
  case $1 in
    index) df_priv "$DF_DNF_BIN" check-update ;;
    outdated) df_priv "$DF_DNF_BIN" check-update ;;
    upgrade) df_priv "$DF_DNF_BIN" upgrade ;;
    cleanup) df_priv "$DF_DNF_BIN" autoremove ;;
    list) "$DF_DNF_BIN" list installed ;;
    *)
      df_msg error "unknown package action: $1"
      return 1
      ;;
  esac
}
