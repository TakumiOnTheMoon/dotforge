#!/bin/sh
# Run all portable shell tests.
set -eu

DF_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DF_ROOT"
export DOTFORGE_ROOT="$DF_ROOT"

DF_FAIL=0
for DF_TEST in tests/unit/*.sh tests/integration/*.sh; do
  [ -f "$DF_TEST" ] || continue
  printf '\n### %s\n' "$DF_TEST"
  sh "$DF_TEST" || DF_FAIL=1
done

[ "$DF_FAIL" -eq 0 ] || {
  printf 'tests failed\n' >&2
  exit 1
}
printf '\nall tests passed\n'
