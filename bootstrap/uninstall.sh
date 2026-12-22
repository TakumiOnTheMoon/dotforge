#!/bin/sh
# Dotforge uninstaller — removes only its own marked block.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_SHELL=
DF_RC_FILE=
DF_ASSUME_YES=

usage() {
  cat << 'EOF'
Usage: ./bootstrap/uninstall.sh [--shell bash|zsh|sh] [--rc-file PATH] [--yes] [--help]

Removes the Dotforge managed block from your shell rc file.
User configuration, local overrides and installed software are preserved.
EOF
}

while [ $# -gt 0 ]; do
  case $1 in
    --shell)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --shell requires a value\n' >&2
        exit 2
      }
      DF_SHELL=$1
      ;;
    --rc-file)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --rc-file requires a value\n' >&2
        exit 2
      }
      DF_RC_FILE=$1
      ;;
    --yes | -y) DF_ASSUME_YES=1 ;;
    --help | -h)
      usage
      exit 0
      ;;
    *)
      printf 'ERROR: unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
  shift
done

if [ -z "$DF_SHELL" ]; then
  DF_SHELL=${SHELL:-unknown}
  DF_SHELL=${DF_SHELL##*/}
fi
case $DF_SHELL in
  bash) DF_DEFAULT_RC=.bashrc ;;
  zsh) DF_DEFAULT_RC=.zshrc ;;
  sh) DF_DEFAULT_RC=.profile ;;
  *)
    printf 'ERROR: unsupported shell %s; use --shell bash|zsh|sh\n' "$DF_SHELL" >&2
    exit 2
    ;;
esac
if [ -z "$DF_RC_FILE" ]; then
  DF_RC_FILE=${HOME:-}/$DF_DEFAULT_RC
fi
[ -n "${HOME:-}" ] || {
  printf 'ERROR: HOME is not set\n' >&2
  exit 1
}

DOTFORGE_ROOT=$DF_ROOT
. "$DF_ROOT/shell/core/helpers.sh"

if [ ! -f "$DF_RC_FILE" ]; then
  printf 'Dotforge is not installed in %s (file missing).\n' "$DF_RC_FILE"
  exit 0
fi

DF_STARTS=$(grep -c '^# >>> dotforge >>>$' "$DF_RC_FILE" || :)
DF_ENDS=$(grep -c '^# <<< dotforge <<<$' "$DF_RC_FILE" || :)
if [ "$DF_STARTS" -eq 0 ] && [ "$DF_ENDS" -eq 0 ]; then
  printf 'No Dotforge block found in %s; nothing to remove.\n' "$DF_RC_FILE"
  exit 0
fi
if [ "$DF_STARTS" -ne 1 ] || [ "$DF_ENDS" -ne 1 ]; then
  printf 'ERROR: inconsistent Dotforge markers in %s; refusing to edit\n' "$DF_RC_FILE" >&2
  exit 1
fi

DF_TMP_STRIPPED=$(mktemp "${TMPDIR:-/tmp}/dotforge-stripped.XXXXXX")
trap 'rm -f "$DF_TMP_STRIPPED"' EXIT HUP INT TERM
awk '/^# >>> dotforge >>>$/{skip=1; next} /^# <<< dotforge <<<$/{skip=0; next} !skip{print}' \
  "$DF_RC_FILE" > "$DF_TMP_STRIPPED"

printf 'Dotforge uninstall preview\n'
printf '  rc file: %s\n' "$DF_RC_FILE"
printf '  local config is preserved: %s\n' "$(df_local_config_path)"
if ! df_confirm 'Remove the Dotforge managed block?'; then
  printf 'Uninstall cancelled; no files changed.\n'
  exit 1
fi

DF_BACKUP_DIR=$(df_data_dir)/backups
mkdir -p "$DF_BACKUP_DIR"
DF_BASE=$(basename -- "$DF_RC_FILE")
DF_TS=$(date '+%Y%m%d%H%M%S')
DF_BACKUP=$DF_BACKUP_DIR/$DF_BASE.$DF_TS
DF_N=1
while [ -e "$DF_BACKUP" ]; do
  DF_BACKUP=$DF_BACKUP_DIR/$DF_BASE.$DF_TS.$DF_N
  DF_N=$((DF_N + 1))
done
cp -p "$DF_RC_FILE" "$DF_BACKUP"
printf 'Backup saved to: %s\n' "$DF_BACKUP"

cat "$DF_TMP_STRIPPED" > "$DF_RC_FILE"
printf 'Dotforge block removed. Other configuration and local overrides were kept.\n'
