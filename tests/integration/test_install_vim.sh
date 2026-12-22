#!/bin/sh
# Integration tests for the non-destructive Vim config installer.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-vim-install.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM
DF_HOME=$DF_TMP/home
DF_CONFIG=$DF_HOME/.config/dotforge
mkdir -p "$DF_CONFIG"
printf '" my existing vim config\nset termguicolors\n' > "$DF_HOME/.vimrc"

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install-vim.sh" --rc-file "$DF_HOME/.vimrc" --yes > /dev/null 2>&1
df_assert_eq 'vim install exit code' 0 "$?"
DF_MARKERS=$(grep -c '^" >>> dotforge-vim >>>$' "$DF_HOME/.vimrc" || :)
df_assert_eq 'one vim managed block' 1 "$DF_MARKERS"
df_assert_file_contains 'vim user config preserved' "$DF_HOME/.vimrc" 'set termguicolors'
if [ -n "$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print -quit 2> /dev/null)" ]; then
  df_assert 'vim backup created' true
else
  df_assert 'vim backup created' false
fi

DF_BACKUPS_BEFORE=$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install-vim.sh" --rc-file "$DF_HOME/.vimrc" --yes > /dev/null 2>&1
df_assert_eq 'repeat vim install exit code' 0 "$?"
DF_MARKERS=$(grep -c '^" >>> dotforge-vim >>>$' "$DF_HOME/.vimrc" || :)
df_assert_eq 'repeat vim install has one block' 1 "$DF_MARKERS"
DF_BACKUPS_AFTER=$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
df_assert_eq 'repeat vim install creates no backup' "$DF_BACKUPS_BEFORE" "$DF_BACKUPS_AFTER"

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/uninstall-vim.sh" --rc-file "$DF_HOME/.vimrc" --yes > /dev/null 2>&1
df_assert_eq 'vim uninstall exit code' 0 "$?"
DF_MARKERS=$(grep -c '^" >>> dotforge-vim >>>$' "$DF_HOME/.vimrc" || :)
df_assert_eq 'vim block removed' 0 "$DF_MARKERS"
df_assert_file_contains 'vim user config survives uninstall' "$DF_HOME/.vimrc" 'set termguicolors'

df_test_summary
