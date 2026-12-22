#!/bin/sh
# shellcheck disable=SC2016  # shell code passed to sh -c is intentionally single-quoted

# Unit tests for profiles and local overrides.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-profile.XXXXXX")
mkdir -p "$DF_TMP/config"
printf 'DF_LOCAL_MARKER=loaded\n' > "$DF_TMP/config/local.sh"
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM

DF_DEV_OUT=$(env DOTFORGE_PROFILE=development DOTFORGE_CONFIG_DIR="$DF_TMP/config" \
  DF_SHELL_FOR_TEST=/bin/bash sh -c '
    . "$DOTFORGE_ROOT/shell/init.sh"
    df_profile_info
    printf "local=%s\n" "${DF_LOCAL_MARKER:-none}"
    if command -v df_dev_info >/dev/null 2>&1; then printf "dev=yes\n"; else printf "dev=no\n"; fi
  ' 2>&1)
df_assert_contains 'development profile active' "$DF_DEV_OUT" 'profile=development'
df_assert_contains 'development helper loaded' "$DF_DEV_OUT" 'dev=yes'
df_assert_contains 'local override loaded' "$DF_DEV_OUT" 'local=loaded'

DF_SERVER_OUT=$(env DOTFORGE_PROFILE=server DOTFORGE_CONFIG_DIR="$DF_TMP/config" \
  DF_SHELL_FOR_TEST=/bin/bash sh -c '
    . "$DOTFORGE_ROOT/shell/init.sh"
    df_profile_info
    if command -v df_dev_info >/dev/null 2>&1; then printf "dev=yes\n"; else printf "dev=no\n"; fi
  ' 2>&1)
df_assert_contains 'server profile active' "$DF_SERVER_OUT" 'profile=server'
df_assert_contains 'server skips dev helpers' "$DF_SERVER_OUT" 'dev=no'

df_test_summary
