#!/bin/sh
# shellcheck disable=SC2016  # generated shell snippets are intentionally single-quoted

# Install Dotforge Vim configuration with a non-destructive managed block.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_RC_FILE=
DF_ASSUME_YES=

usage() {
  cat << 'EOF'
Usage: ./bootstrap/install-vim.sh [--rc-file PATH] [--yes] [--help]

Adds a marked Dotforge Vim block to ~/.vimrc. Existing content is preserved.
macOS and Linux Vim settings are loaded separately by vim/init.vim.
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

DF_CONFIG_DIR=$(df_data_dir)
sh "$DF_ROOT/bootstrap/init-local.sh" --check > /dev/null 2>&1 || {
  printf 'Initializing local configs from tracked templates...\n'
  sh "$DF_ROOT/bootstrap/init-local.sh"
}

DF_BACKUP_DIR=$DF_CONFIG_DIR/backups

DF_TMP_BLOCK=$(mktemp "${TMPDIR:-/tmp}/dotforge-vim-block.XXXXXX")
DF_TMP_STRIPPED=$(mktemp "${TMPDIR:-/tmp}/dotforge-vim-stripped.XXXXXX")
DF_TMP_NEW=$(mktemp "${TMPDIR:-/tmp}/dotforge-vim-new.XXXXXX")
trap 'rm -f "$DF_TMP_BLOCK" "$DF_TMP_STRIPPED" "$DF_TMP_NEW"' EXIT HUP INT TERM

df_quote_double() {
  DF_Q_VALUE=$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\$/\\$/g' -e 's/`/\\`/g')
  printf '"%s"' "$DF_Q_VALUE"
}

{
  printf '%s\n' '" >>> dotforge-vim >>>'
  printf '%s\n' '" Dotforge Vim configuration — managed block, do not edit manually'
  printf 'source %s\n' "$(df_quote_double "$DF_ROOT/vim/init.vim")"
  printf '%s\n' '" <<< dotforge-vim <<<'
} > "$DF_TMP_BLOCK"

if [ -f "$DF_RC_FILE" ]; then
  DF_STARTS=$(grep -c '^" >>> dotforge-vim >>>$' "$DF_RC_FILE" || :)
  DF_ENDS=$(grep -c '^" <<< dotforge-vim <<<$' "$DF_RC_FILE" || :)
  if [ "$DF_STARTS" -ne "$DF_ENDS" ] || [ "$DF_STARTS" -gt 1 ]; then
    printf 'ERROR: inconsistent Dotforge Vim markers in %s; refusing to edit\n' "$DF_RC_FILE" >&2
    exit 1
  fi
  if [ "$DF_STARTS" -eq 1 ]; then
    awk '/^" >>> dotforge-vim >>>$/{skip=1; next} /^" <<< dotforge-vim <<<$/{skip=0; next} !skip{print}' \
      "$DF_RC_FILE" > "$DF_TMP_STRIPPED"
  else
    cp "$DF_RC_FILE" "$DF_TMP_STRIPPED"
  fi
else
  : > "$DF_TMP_STRIPPED"
fi
cat "$DF_TMP_STRIPPED" "$DF_TMP_BLOCK" > "$DF_TMP_NEW"

printf 'Dotforge Vim install preview\n'
printf '  root:    %s\n' "$DF_ROOT"
printf '  vimrc:   %s\n' "$DF_RC_FILE"
printf '  config:  %s\n' "$DF_CONFIG_DIR"
printf '%s\n' '--- managed block ---'
cat "$DF_TMP_BLOCK"

DF_ALREADY=0
if [ -f "$DF_RC_FILE" ] && grep -q '^" >>> dotforge-vim >>>$' "$DF_RC_FILE"; then
  DF_EXISTING_BLOCK=$(awk '/^" >>> dotforge-vim >>>$/{flag=1} flag{print} /^" <<< dotforge-vim <<<$/{flag=0}' "$DF_RC_FILE")
  DF_GENERATED_BLOCK=$(cat "$DF_TMP_BLOCK")
  if [ "$DF_EXISTING_BLOCK" = "$DF_GENERATED_BLOCK" ]; then
    DF_ALREADY=1
  fi
fi
if [ "$DF_ALREADY" -eq 1 ]; then
  printf 'Dotforge Vim config is already installed with this configuration; nothing changed.\n'
  exit 0
fi

if ! df_confirm 'Apply this Vim configuration change?'; then
  printf 'Vim config installation cancelled; no files changed.\n'
  exit 1
fi

mkdir -p "$(dirname -- "$DF_RC_FILE")" "$DF_BACKUP_DIR"
if [ -f "$DF_RC_FILE" ]; then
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
fi

cat "$DF_TMP_NEW" > "$DF_RC_FILE"
printf 'Dotforge Vim config installed. Verify with: vim --clean -S %s/vim/init.vim\n' "$DF_ROOT"
