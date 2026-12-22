#!/bin/sh
# shellcheck disable=SC2016  # shell code passed to bash/zsh -c is intentionally single-quoted

# Read-only environment diagnostics. Does not modify the user's shell config.
set -eu

DF_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
DF_SHELL_BIN=bash
case ${SHELL:-unknown} in
  */zsh | zsh) DF_SHELL_BIN=zsh ;;
esac

DOTFORGE_ROOT=$DF_ROOT "$DF_SHELL_BIN" -c '. "$DOTFORGE_ROOT/shell/init.sh"; df_doctor'
