# shellcheck shell=sh
# Legacy YUM adapter. Only for systems where DNF is unavailable.

DF_YUM_BIN="${DF_YUM_BIN:-yum}"

df_pkg_plan() {
  case $1 in
    index) printf 'refresh metadata and check updates: yum check-update\n' ;;
    outdated) printf 'list available updates: yum check-update\n' ;;
    upgrade) printf 'upgrade packages: yum update (no distribution upgrade)\n' ;;
    cleanup) printf 'clean package cache: yum clean all (explicit only)\n' ;;
    list) printf 'list installed packages: yum list installed\n' ;;
    *)
      printf 'unknown action: %s\n' "$1"
      return 1
      ;;
  esac
}

df_pkg_run() {
  case $1 in
    index) df_priv "$DF_YUM_BIN" check-update ;;
    outdated) df_priv "$DF_YUM_BIN" check-update ;;
    upgrade) df_priv "$DF_YUM_BIN" update ;;
    cleanup) df_priv "$DF_YUM_BIN" clean all ;;
    list) "$DF_YUM_BIN" list installed ;;
    *)
      df_msg error "unknown package action: $1"
      return 1
      ;;
  esac
}
