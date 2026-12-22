#!/bin/sh
# Initialize machine-local Dotforge configs from tracked templates.
# Tracked templates are generic; local files are never committed.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_CHECK_ONLY=0

usage() {
  cat << 'EOF'
Usage: ./bootstrap/init-local.sh [--check] [--help]

Creates ${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh and local.vim
from config/templates/*.example if they do not exist.
Never overwrites existing local files.

  --check   Only verify that local files exist; exit 1 if any is missing.
EOF
}

while [ $# -gt 0 ]; do
  case $1 in
    --check) DF_CHECK_ONLY=1 ;;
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

DF_CONFIG_DIR=${DOTFORGE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/dotforge}
DF_TEMPLATES=$DF_ROOT/config/templates

DF_MISSING=0
for DF_NAME in local.sh local.vim; do
  DF_TEMPLATE=$DF_TEMPLATES/$DF_NAME.example
  DF_TARGET=$DF_CONFIG_DIR/$DF_NAME
  if [ ! -f "$DF_TEMPLATE" ]; then
    printf 'ERROR: missing tracked template: %s\n' "$DF_TEMPLATE" >&2
    exit 1
  fi
  if [ -f "$DF_TARGET" ]; then
    printf 'OK   local config present: %s\n' "$DF_TARGET"
    continue
  fi
  if [ "$DF_CHECK_ONLY" -eq 1 ]; then
    printf 'MISSING local config: %s\n' "$DF_TARGET" >&2
    printf 'Run: cp %s %s\n' "$DF_TEMPLATE" "$DF_TARGET" >&2
    DF_MISSING=1
    continue
  fi
  mkdir -p "$DF_CONFIG_DIR"
  cp "$DF_TEMPLATE" "$DF_TARGET"
  printf 'CREATED local config: %s\n' "$DF_TARGET"
done

if [ "$DF_MISSING" -eq 1 ]; then
  printf 'ERROR: local config initialization required before installation.\n' >&2
  exit 1
fi

printf 'Local config convention: tracked templates are *.example; local files are never committed.\n'
