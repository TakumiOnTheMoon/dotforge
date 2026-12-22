#!/bin/sh
# Remove only the Dotforge Vim managed block from ~/.vimrc.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_RC_FILE=
DF_ASSUME_YES=

usage() {
  cat << 'EOF'
Usage: ./bootstrap/uninstall-vim.sh [--rc-file PATH] [--yes] [--help]

Removes only the Dotforge Vim managed block. User Vim config and
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.vim are preserved.
EOF
}

while [ $# -gt 0 ]; do
  case $1 in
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

[ -n "${HOME:-}" ] || {
  printf 'ERROR: HOME is not set\n' >&2
  exit 1
}
[ -z "$DF_RC_FILE" ] && DF_RC_FILE=$HOME/.vimrc

DOTFORGE_ROOT=$DF_ROOT
. "$DF_ROOT/shell/core/helpers.sh"

if [ ! -f "$DF_RC_FILE" ]; then
  printf 'No Dotforge Vim block found in %s (file missing).\n' "$DF_RC_FILE"
  exit 0
fi

DF_STARTS=$(grep -c '^" >>> dotforge-vim >>>$' "$DF_RC_FILE" || :)
DF_ENDS=$(grep -c '^" <<< dotforge-vim <<<$' "$DF_RC_FILE" || :)
if [ "$DF_STARTS" -eq 0 ] && [ "$DF_ENDS" -eq 0 ]; then
  printf 'No Dotforge Vim block found in %s; nothing to remove.\n' "$DF_RC_FILE"
  exit 0
fi
if [ "$DF_STARTS" -ne 1 ] || [ "$DF_ENDS" -ne 1 ]; then
  printf 'ERROR: inconsistent Dotforge Vim markers in %s; refusing to edit\n' "$DF_RC_FILE" >&2
  exit 1
fi

DF_TMP_STRIPPED=$(mktemp "${TMPDIR:-/tmp}/dotforge-vim-stripped.XXXXXX")
trap 'rm -f "$DF_TMP_STRIPPED"' EXIT HUP INT TERM
awk '/^" >>> dotforge-vim >>>$/{skip=1; next} /^" <<< dotforge-vim <<<$/{skip=0; next} !skip{print}' \
  "$DF_RC_FILE" > "$DF_TMP_STRIPPED"

printf 'Dotforge Vim uninstall preview\n'
printf '  vimrc: %s\n' "$DF_RC_FILE"
if ! df_confirm 'Remove the Dotforge Vim managed block?'; then
  printf 'Vim uninstall cancelled; no files changed.\n'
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
printf 'Dotforge Vim block removed. Other Vim configuration was preserved.\n'
