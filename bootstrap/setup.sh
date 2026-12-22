#!/bin/sh
# shellcheck disable=SC2016  # generated shell snippets are intentionally single-quoted

# Dotforge one-command machine setup.
# Detects OS/Shell, resolves the rc file, and delegates to the non-destructive
# installer. The trigger phrase itself is treated as authorization for backup
# and install; no sudo, no network, no package operation.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_UNAME_BIN=${DF_UNAME_BIN:-uname}
DF_PROFILE=default
DF_DRY_RUN=0
DF_RC_FILE=

usage() {
  cat << 'EOF'
Usage: ./bootstrap/setup.sh [--dry-run] [--profile NAME] [--rc-file PATH] [--help]

Automatically detects OS and shell, resolves the user's shell rc file,
prints a preview, backs up any existing rc file, and installs Dotforge.

The trigger phrase "帮我配置我当前机器的sh配置" is treated as consent for
this backup + install flow. No sudo and no package update are performed.
EOF
}

while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) DF_DRY_RUN=1 ;;
    --profile)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --profile requires a value\n' >&2
        exit 2
      }
      DF_PROFILE=$1
      ;;
    --rc-file)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --rc-file requires a value\n' >&2
        exit 2
      }
      DF_RC_FILE=$1
      ;;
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

case $DF_PROFILE in
  default | development | server) ;;
  *)
    printf 'ERROR: unknown profile: %s\n' "$DF_PROFILE" >&2
    exit 2
    ;;
esac

[ -n "${HOME:-}" ] || {
  printf 'ERROR: HOME is not set\n' >&2
  exit 1
}

DF_OS=$("$DF_UNAME_BIN" -s 2> /dev/null || printf 'unknown')
case $DF_OS in
  Darwin) DF_OS_LABEL=macOS ;;
  Linux) DF_OS_LABEL=Linux ;;
  *)
    printf 'ERROR: unsupported OS: %s\n' "$DF_OS" >&2
    exit 1
    ;;
esac

DF_SHELL=
if [ -n "${SHELL:-}" ]; then
  DF_SHELL=${SHELL##*/}
fi
case $DF_SHELL in
  bash | zsh | sh) ;;
  *)
    case $DF_OS in
      Darwin) DF_SHELL=zsh ;;
      Linux) DF_SHELL=bash ;;
      *) DF_SHELL= ;;
    esac
    ;;
esac
[ -n "$DF_SHELL" ] || {
  printf 'ERROR: cannot determine shell\n' >&2
  exit 1
}

if [ -z "$DF_RC_FILE" ]; then
  case $DF_SHELL in
    zsh) DF_RC_FILE=$HOME/.zshrc ;;
    bash) DF_RC_FILE=$HOME/.bashrc ;;
    sh) DF_RC_FILE=$HOME/.profile ;;
  esac
fi

DF_CONFIG_DIR=${DOTFORGE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/dotforge}

printf 'Dotforge machine setup\n'
printf '  OS:         %s (%s)\n' "$DF_OS_LABEL" "$DF_OS"
printf '  Shell:      %s\n' "$DF_SHELL"
printf '  RC file:    %s\n' "$DF_RC_FILE"
printf '  Profile:    %s\n' "$DF_PROFILE"
printf '  Backups:    %s/backups/\n' "$DF_CONFIG_DIR"

if [ "$DF_DRY_RUN" -eq 1 ]; then
  printf 'DRY-RUN: no file changed; call without --dry-run to apply.\n'
  exit 0
fi

sh "$DF_ROOT/bootstrap/init-local.sh" --check > /dev/null 2>&1 || {
  printf 'Initializing local configs from tracked templates...\n'
  sh "$DF_ROOT/bootstrap/init-local.sh"
}

sh "$DF_ROOT/bootstrap/install.sh" \
  --shell "$DF_SHELL" \
  --rc-file "$DF_RC_FILE" \
  --profile "$DF_PROFILE" \
  --yes

printf '\nSetup complete. Verify with:\n'
printf '  exec "$SHELL" -l\n'
printf '  df-doctor\n'
printf '  df-update --dry-run\n'
