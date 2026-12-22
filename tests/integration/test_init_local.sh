#!/bin/sh
# Integration tests for local config initialization from tracked templates.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-init-local.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM
DF_HOME=$DF_TMP/home
DF_CONFIG=$DF_HOME/.config/dotforge
mkdir -p "$DF_HOME"

if env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/init-local.sh" --check > /dev/null 2>&1; then
  df_assert 'check fails before initialization' false
else
  df_assert 'check fails before initialization' true
fi

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/init-local.sh" > /dev/null 2>&1
df_assert_eq 'initialization exit code' 0 "$?"
if [ -f "$DF_CONFIG/local.sh" ] && [ -f "$DF_CONFIG/local.vim" ]; then
  df_assert 'both local configs created' true
else
  df_assert 'both local configs created' false
fi

printf '# custom marker\n' >> "$DF_CONFIG/local.sh"
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/init-local.sh" > /dev/null 2>&1
df_assert_eq 'repeat initialization exit code' 0 "$?"
df_assert_file_contains 'existing local config not overwritten' "$DF_CONFIG/local.sh" 'custom marker'

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/init-local.sh" --check > /dev/null 2>&1
df_assert_eq 'check passes after initialization' 0 "$?"

if grep -q -F "$HOME" \
  "$DOTFORGE_ROOT/config/templates/local.sh.example" \
  "$DOTFORGE_ROOT/config/templates/local.vim.example" 2> /dev/null ||
  grep -q -E '([0-9]{1,3}\.){3}[0-9]{1,3}|[A-Za-z0-9-]+\.(local|internal)$' \
    "$DOTFORGE_ROOT/config/templates/local.sh.example" \
    "$DOTFORGE_ROOT/config/templates/local.vim.example" 2> /dev/null; then
  df_assert 'templates contain no machine-specific values' false
else
  df_assert 'templates contain no machine-specific values' true
fi

df_test_summary
