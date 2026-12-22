#!/bin/sh
# shellcheck disable=SC2034  # consumed by sourced detect.sh / packages.sh via environment

# Unit tests for package manager helpers. No real package operation is run.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_SHELL_FOR_TEST=/bin/bash
. "$DOTFORGE_ROOT/shell/init.sh"

DF_PLAN=$(df_update --dry-run --manager apt 2>&1)
df_assert_eq 'dry-run exit code' 0 "$?"
df_assert_contains 'apt index plan' "$DF_PLAN" 'apt-get update'
df_assert_contains 'apt upgrade plan' "$DF_PLAN" 'apt-get upgrade'
df_assert_contains 'dist-upgrade not used' "$DF_PLAN" 'no dist-upgrade'
df_assert_contains 'dry-run marker' "$DF_PLAN" 'DRY-RUN'

DF_HELP=$(df_update --help 2>&1)
df_assert_contains 'update help' "$DF_HELP" 'Usage: df-update'

if df_update --dry-run --manager unsupported > /dev/null 2>&1; then
  df_assert 'unsupported manager rejected' false
else
  df_assert 'unsupported manager rejected' true
fi

# dnf/yum check-update uses exit 100 to mean "updates available".
DF_PKG_MANAGER=dnf
df_pkg_run() { return 100; }
if df_pkg_outdated; then
  df_assert 'dnf exit 100 normalized' true
else
  df_assert 'dnf exit 100 normalized' false
fi

df_test_summary
