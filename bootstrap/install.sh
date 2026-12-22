#!/bin/sh
# shellcheck disable=SC2016  # generated shell snippets are intentionally single-quoted

# Dotforge installer — non-destructive, idempotent, no sudo, no network.
set -eu

DF_SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DF_ROOT=$(CDPATH='' cd -- "$DF_SELF_DIR/.." && pwd)
DF_SHELL=
DF_RC_FILE=
DF_PROFILE=default
DF_ASSUME_YES=

usage() {
  cat << 'EOF'
Usage: ./bootstrap/install.sh [--shell bash|zsh|sh] [--rc-file PATH]
                              [--profile default|development|server]
                              [--yes] [--help]

Installs a marked initialization block into your shell rc file.
Existing content is preserved; a backup is created before any change.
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
    --profile)
      shift
      [ $# -gt 0 ] || {
        printf 'ERROR: --profile requires a value\n' >&2
        exit 2
      }
      DF_PROFILE=$1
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
case $DF_PROFILE in
  default | development | server) ;;
  *)
    printf 'ERROR: unknown profile %s\n' "$DF_PROFILE" >&2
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

DF_CONFIG_DIR=$(df_data_dir)
DF_BACKUP_DIR=$DF_CONFIG_DIR/backups

DF_TMP_BLOCK=$(mktemp "${TMPDIR:-/tmp}/dotforge-block.XXXXXX")
DF_TMP_STRIPPED=$(mktemp "${TMPDIR:-/tmp}/dotforge-stripped.XXXXXX")
DF_TMP_NEW=$(mktemp "${TMPDIR:-/tmp}/dotforge-new.XXXXXX")
trap 'rm -f "$DF_TMP_BLOCK" "$DF_TMP_STRIPPED" "$DF_TMP_NEW"' EXIT HUP INT TERM

df_quote_double() {
  DF_Q_VALUE=$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\$/\\$/g' -e 's/`/\\`/g')
  printf '"%s"' "$DF_Q_VALUE"
}

{
  printf '%s\n' '# >>> dotforge >>>'
  printf '%s\n' '# Dotforge initialization — managed block, do not edit manually'
  printf 'export DOTFORGE_ROOT=%s\n' "$(df_quote_double "$DF_ROOT")"
  printf 'export DOTFORGE_PROFILE=%s\n' "$(df_quote_double "$DF_PROFILE")"
  printf '%s\n' '. "$DOTFORGE_ROOT/shell/init.sh"'
  printf '%s\n' '# <<< dotforge <<<'
} > "$DF_TMP_BLOCK"

if [ -f "$DF_RC_FILE" ]; then
  DF_STARTS=$(grep -c '^# >>> dotforge >>>$' "$DF_RC_FILE" || :)
  DF_ENDS=$(grep -c '^# <<< dotforge <<<$' "$DF_RC_FILE" || :)
  if [ "$DF_STARTS" -ne "$DF_ENDS" ] || [ "$DF_STARTS" -gt 1 ]; then
    printf 'ERROR: inconsistent Dotforge marker block in %s; refusing to edit\n' "$DF_RC_FILE" >&2
    exit 1
  fi
  if [ "$DF_STARTS" -eq 1 ]; then
    awk '/^# >>> dotforge >>>$/{skip=1; next} /^# <<< dotforge <<<$/{skip=0; next} !skip{print}' \
      "$DF_RC_FILE" > "$DF_TMP_STRIPPED"
  else
    cp "$DF_RC_FILE" "$DF_TMP_STRIPPED"
  fi
else
  : > "$DF_TMP_STRIPPED"
fi
cat "$DF_TMP_STRIPPED" "$DF_TMP_BLOCK" > "$DF_TMP_NEW"

printf 'Dotforge install preview\n'
printf '  root:    %s\n' "$DF_ROOT"
printf '  rc file: %s\n' "$DF_RC_FILE"
printf '  shell:   %s\n' "$DF_SHELL"
printf '  profile: %s\n' "$DF_PROFILE"
printf '  config:  %s\n' "$DF_CONFIG_DIR"
printf '%s\n' '--- managed block ---'
cat "$DF_TMP_BLOCK"

DF_ALREADY=0
if [ -f "$DF_RC_FILE" ] && grep -q '^# >>> dotforge >>>$' "$DF_RC_FILE"; then
  DF_EXISTING_BLOCK=$(awk '/^# >>> dotforge >>>$/{flag=1} flag{print} /^# <<< dotforge <<<$/{flag=0}' "$DF_RC_FILE")
  DF_GENERATED_BLOCK=$(cat "$DF_TMP_BLOCK")
  if [ "$DF_EXISTING_BLOCK" = "$DF_GENERATED_BLOCK" ]; then
    DF_ALREADY=1
  fi
fi
if [ "$DF_ALREADY" -eq 1 ]; then
  printf 'Dotforge is already installed with this configuration; nothing changed.\n'
  exit 0
fi

if ! df_confirm 'Apply this change?'; then
  printf 'Installation cancelled; no files changed.\n'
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
printf 'Dotforge installed. Open a new shell or run: . %s\n' "$DF_RC_FILE"
