#!/bin/sh
# Generic managed-block template installer for Vim and Zsh colors.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_TARGET=
DF_RC_FILE=
DF_ASSUME_YES=
DF_REMOVE=0

usage() {
  cat << 'EOF'
Usage: ./bootstrap/apply-template.sh --target vim|vim-linux|zsh-colors [--rc-file PATH] [--yes] [--remove] [--help]

Applies a public template into the user's rc file using a managed block.
Existing rc content is preserved and backed up before any change.
EOF
}

while [ $# -gt 0 ]; do
  case $1 in
    --target)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --target requires a value\n' >&2
        exit 2
      }
      DF_TARGET=$1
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
    --remove) DF_REMOVE=1 ;;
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

case $DF_TARGET in
  vim | vim-linux)
    if [ "$DF_TARGET" = vim ]; then
      DF_TEMPLATE=$DF_ROOT/config/templates/vimrc.macos.slate.example
    else
      DF_TEMPLATE=$DF_ROOT/config/templates/vimrc.linux.example
    fi
    DF_START='" >>> dotforge-vim >>>'
    DF_END='" <<< dotforge-vim <<<'
    DF_COMMENT='" Dotforge Vim managed block, do not edit manually'
    [ -z "$DF_RC_FILE" ] && DF_RC_FILE=$HOME/.vimrc
    ;;
  zsh-colors)
    DF_TEMPLATE=$DF_ROOT/config/templates/zsh-colors.example
    DF_START='# >>> dotforge-colors >>>'
    DF_END='# <<< dotforge-colors <<<'
    DF_COMMENT='# Dotforge Zsh colors managed block, do not edit manually'
    [ -z "$DF_RC_FILE" ] && DF_RC_FILE=$HOME/.zshrc
    ;;
  *)
    printf 'ERROR: --target must be vim, vim-linux or zsh-colors\n' >&2
    exit 2
    ;;
esac

DOTFORGE_ROOT=$DF_ROOT
. "$DF_ROOT/shell/core/helpers.sh"

DF_BACKUP_DIR=$HOME/.dotforge-backups
DF_TMP_BLOCK=$(mktemp "${TMPDIR:-/tmp}/dotforge-tpl-block.XXXXXX")
DF_TMP_STRIPPED=$(mktemp "${TMPDIR:-/tmp}/dotforge-tpl-stripped.XXXXXX")
DF_TMP_NEW=$(mktemp "${TMPDIR:-/tmp}/dotforge-tpl-new.XXXXXX")
DF_TMP_EXISTING=$(mktemp "${TMPDIR:-/tmp}/dotforge-tpl-existing.XXXXXX")
trap 'rm -f "$DF_TMP_BLOCK" "$DF_TMP_STRIPPED" "$DF_TMP_NEW" "$DF_TMP_EXISTING"' EXIT HUP INT TERM

if [ "$DF_REMOVE" -eq 0 ] && [ ! -f "$DF_TEMPLATE" ]; then
  printf 'ERROR: missing template: %s\n' "$DF_TEMPLATE" >&2
  exit 1
fi

if [ "$DF_REMOVE" -eq 0 ]; then
  {
    printf '%s\n' "$DF_START"
    printf '%s\n' "$DF_COMMENT"
    cat "$DF_TEMPLATE"
    printf '%s\n' "$DF_END"
  } > "$DF_TMP_BLOCK"
fi

if [ -f "$DF_RC_FILE" ]; then
  DF_STARTS=$(grep -c -F -x -- "$DF_START" "$DF_RC_FILE" || :)
  DF_ENDS=$(grep -c -F -x -- "$DF_END" "$DF_RC_FILE" || :)
  DF_STARTS=${DF_STARTS:-0}
  DF_ENDS=${DF_ENDS:-0}
  if [ "$DF_STARTS" -ne "$DF_ENDS" ] || [ "$DF_STARTS" -gt 1 ]; then
    printf 'ERROR: inconsistent managed markers in %s; refusing to edit\n' "$DF_RC_FILE" >&2
    exit 1
  fi
  awk -v s="$DF_START" -v e="$DF_END" '$0 == s { skip=1; next } $0 == e { skip=0; next } !skip { print }' \
    "$DF_RC_FILE" > "$DF_TMP_STRIPPED"
  awk -v s="$DF_START" -v e="$DF_END" '$0 == s { flag=1 } flag { print } $0 == e { flag=0 }' \
    "$DF_RC_FILE" > "$DF_TMP_EXISTING"
else
  : > "$DF_TMP_STRIPPED"
  : > "$DF_TMP_EXISTING"
fi

if [ "$DF_REMOVE" -eq 1 ]; then
  if [ ! -f "$DF_RC_FILE" ] || [ "$DF_STARTS" -eq 0 ]; then
    printf 'No Dotforge managed block found in %s; nothing to remove.\n' "$DF_RC_FILE"
    exit 0
  fi
  cp "$DF_TMP_STRIPPED" "$DF_TMP_NEW"
else
  cat "$DF_TMP_STRIPPED" "$DF_TMP_BLOCK" > "$DF_TMP_NEW"
  DF_EXISTING_BLOCK=$(cat "$DF_TMP_EXISTING")
  DF_GENERATED_BLOCK=$(cat "$DF_TMP_BLOCK")
  if [ "$DF_STARTS" -eq 1 ] && [ "$DF_EXISTING_BLOCK" = "$DF_GENERATED_BLOCK" ]; then
    printf 'Dotforge %s template is already installed with this configuration; nothing changed.\n' "$DF_TARGET"
    exit 0
  fi
fi

printf 'Dotforge template %s\n' "$DF_TARGET"
printf '  target: %s\n' "$DF_RC_FILE"
if [ "$DF_REMOVE" -eq 0 ]; then
  printf '  template: %s\n' "$DF_TEMPLATE"
fi
printf '  backups: %s\n' "$DF_BACKUP_DIR"

if [ "$DF_REMOVE" -eq 1 ]; then
  if ! df_confirm 'Remove the managed block?'; then
    printf 'Cancelled; no files changed.\n'
    exit 1
  fi
else
  if ! df_confirm 'Apply this template?'; then
    printf 'Cancelled; no files changed.\n'
    exit 1
  fi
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
if [ "$DF_REMOVE" -eq 1 ]; then
  printf 'Managed block removed; other content preserved.\n'
else
  printf 'Template applied.\n'
fi
