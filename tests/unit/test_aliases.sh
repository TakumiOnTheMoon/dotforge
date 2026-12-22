#!/bin/sh
# shellcheck disable=SC2034  # consumed by sourced detect.sh via environment

# Unit tests for alias definitions and command discovery.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_SHELL_FOR_TEST=/bin/bash
DOTFORGE_PROFILE=default
. "$DOTFORGE_ROOT/shell/init.sh"

DF_LL=$(alias ll 2> /dev/null || :)
df_assert_contains 'll alias defined' "$DF_LL" 'ls -lah'
DF_LR=$(alias lr 2> /dev/null || :)
df_assert_contains 'lr alias defined (ls -rtl)' "$DF_LR" 'ls -rtl'
DF_GS=$(alias gs 2> /dev/null || :)
df_assert_contains 'gs alias defined' "$DF_GS" 'git status'
DF_DFUPDATE=$(alias df-update 2> /dev/null || :)
df_assert_contains 'df-update alias defined' "$DF_DFUPDATE" 'df_update'

if alias ls > /dev/null 2>&1; then
  df_assert 'native ls not overridden' false
else
  df_assert 'native ls not overridden' true
fi

DF_CATALOG=$(df_help 2>&1)
df_assert_contains 'catalog lists update command' "$DF_CATALOG" 'df_update'
DF_ALIASES=$(df_aliases 2>&1)
df_assert_contains 'alias catalog works' "$DF_ALIASES" 'll'

df_test_summary
