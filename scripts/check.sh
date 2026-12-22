#!/bin/sh
# shellcheck disable=SC2016  # shell code passed to bash -c is intentionally single-quoted

# Extra repository sanity checks beyond lint and tests.
set -eu

DF_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DF_ROOT"

printf '== version file ==\n'
DF_VERSION=$(cat VERSION)
case $DF_VERSION in
  [0-9]*.[0-9]*.[0-9]*) printf 'version=%s\n' "$DF_VERSION" ;;
  *)
    printf 'ERROR: invalid version format\n' >&2
    exit 1
    ;;
esac

printf '== startup smoke in bash and zsh ==\n'
for DF_BIN in bash zsh; do
  if command -v "$DF_BIN" > /dev/null 2>&1; then
    DOTFORGE_ROOT=$DF_ROOT "$DF_BIN" -c '. "$DOTFORGE_ROOT/shell/init.sh"; df_doctor >/dev/null' || exit 1
    printf '%s OK\n' "$DF_BIN"
  else
    printf 'SKIP: %s not installed\n' "$DF_BIN"
  fi
done

printf '== secret pattern scan ==\n'
if grep -R -n -E 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|api[_-]?key[[:space:]]*=[[:space:]]*["'"'"'][A-Za-z0-9]{16,}' \
  --include='*.sh' --include='*.md' --include='*.yml' --include='*.yaml' . > /dev/null 2>&1; then
  printf 'ERROR: possible secret in repository\n' >&2
  exit 1
fi
printf 'no obvious secrets found\n'
printf 'check passed\n'
