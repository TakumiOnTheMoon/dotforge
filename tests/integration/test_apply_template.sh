#!/bin/sh
# Integration tests for the generic managed-block template installer.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-apply-template.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM
DF_HOME=$DF_TMP/home
mkdir -p "$DF_HOME"

printf '# existing zsh config\n' > "$DF_HOME/.zshrc"
printf '" existing vim config\n' > "$DF_HOME/.vimrc"

env HOME="$DF_HOME" sh "$DOTFORGE_ROOT/bootstrap/apply-template.sh" \
  --target zsh-colors --rc-file "$DF_HOME/.zshrc" --yes > /dev/null 2>&1
df_assert_eq 'zsh-colors apply exit code' 0 "$?"
df_assert_file_contains 'zsh user config preserved' "$DF_HOME/.zshrc" 'existing zsh config'
df_assert_file_contains 'zsh CLICOLOR applied' "$DF_HOME/.zshrc" 'export CLICOLOR=1'
DF_MARKERS=$(grep -c -F -x '# >>> dotforge-colors >>>' "$DF_HOME/.zshrc" || :)
df_assert_eq 'zsh one managed block' 1 "$DF_MARKERS"
if [ -n "$(find "$DF_HOME/.dotforge-backups" -mindepth 1 -maxdepth 1 -print -quit 2> /dev/null)" ]; then
  df_assert 'zsh backup created' true
else
  df_assert 'zsh backup created' false
fi

DF_BACKUPS_BEFORE=$(find "$DF_HOME/.dotforge-backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
env HOME="$DF_HOME" sh "$DOTFORGE_ROOT/bootstrap/apply-template.sh" \
  --target zsh-colors --rc-file "$DF_HOME/.zshrc" --yes > /dev/null 2>&1
df_assert_eq 'zsh-colors repeat exit code' 0 "$?"
DF_BACKUPS_AFTER=$(find "$DF_HOME/.dotforge-backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
df_assert_eq 'zsh-colors repeat creates no backup' "$DF_BACKUPS_BEFORE" "$DF_BACKUPS_AFTER"

env HOME="$DF_HOME" sh "$DOTFORGE_ROOT/bootstrap/apply-template.sh" \
  --target vim --rc-file "$DF_HOME/.vimrc" --yes > /dev/null 2>&1
df_assert_eq 'vim apply exit code' 0 "$?"
df_assert_file_contains 'vim user config preserved' "$DF_HOME/.vimrc" 'existing vim config'
df_assert_file_contains 'vim template applied' "$DF_HOME/.vimrc" 'colorscheme slate'
DF_MARKERS=$(grep -c -F -x '" >>> dotforge-vim >>>' "$DF_HOME/.vimrc" || :)
df_assert_eq 'vim one managed block' 1 "$DF_MARKERS"

env HOME="$DF_HOME" sh "$DOTFORGE_ROOT/bootstrap/apply-template.sh" \
  --target zsh-colors --rc-file "$DF_HOME/.zshrc" --yes --remove > /dev/null 2>&1
df_assert_eq 'zsh-colors remove exit code' 0 "$?"
DF_MARKERS=$(grep -c -F -x '# >>> dotforge-colors >>>' "$DF_HOME/.zshrc" || :)
df_assert_eq 'zsh managed block removed' 0 "$DF_MARKERS"
df_assert_file_contains 'zsh user config survives removal' "$DF_HOME/.zshrc" 'existing zsh config'

env HOME="$DF_HOME" sh "$DOTFORGE_ROOT/bootstrap/apply-template.sh" \
  --target vim-linux --rc-file "$DF_HOME/.vimrc" --yes > /dev/null 2>&1
df_assert_eq 'vim-linux apply exit code' 0 "$?"
df_assert_file_contains 'vim-linux template applied' "$DF_HOME/.vimrc" 'Linux 版'
DF_MARKERS=$(grep -c -F -x '" >>> dotforge-vim >>>' "$DF_HOME/.vimrc" || :)
df_assert_eq 'vim-linux keeps one managed block' 1 "$DF_MARKERS"

df_test_summary
