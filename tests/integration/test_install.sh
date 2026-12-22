#!/bin/sh
# Integration tests for installer/uninstaller in temporary HOME directories.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-install.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM
DF_HOME=$DF_TMP/home
DF_CONFIG=$DF_HOME/.config/dotforge
mkdir -p "$DF_CONFIG"
printf '# my existing config\nexport KEEP_ME=1\n' > "$DF_HOME/.bashrc"
printf 'DF_LOCAL_MARKER=1\n' > "$DF_CONFIG/local.sh"

if env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install.sh" --shell bash --rc-file "$DF_HOME/.bashrc" \
  --profile development --yes > /dev/null 2>&1; then
  df_assert 'fresh install succeeded' true
else
  df_assert 'fresh install succeeded' false
fi

DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.bashrc" || :)
df_assert_eq 'one managed block' 1 "$DF_MARKERS"
df_assert_file_contains 'user config preserved' "$DF_HOME/.bashrc" 'KEEP_ME=1'
df_assert_file_contains 'profile in block' "$DF_HOME/.bashrc" 'DOTFORGE_PROFILE="development"'
if [ -d "$DF_CONFIG/backups" ] && [ -n "$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print -quit 2> /dev/null)" ]; then
  df_assert 'backup created' true
else
  df_assert 'backup created' false
fi

DF_BACKUPS_BEFORE=$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install.sh" --shell bash --rc-file "$DF_HOME/.bashrc" \
  --profile development --yes > /dev/null 2>&1
df_assert_eq 'repeat install exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.bashrc" || :)
df_assert_eq 'repeat install has no duplicate block' 1 "$DF_MARKERS"
DF_BACKUPS_AFTER=$(find "$DF_CONFIG/backups" -mindepth 1 -maxdepth 1 -print 2> /dev/null | wc -l | tr -d ' ')
df_assert_eq 'repeat install created no backup' "$DF_BACKUPS_BEFORE" "$DF_BACKUPS_AFTER"

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/uninstall.sh" --shell bash --rc-file "$DF_HOME/.bashrc" --yes > /dev/null 2>&1
df_assert_eq 'uninstall exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.bashrc" || :)
df_assert_eq 'managed block removed' 0 "$DF_MARKERS"
df_assert_file_contains 'user config survives uninstall' "$DF_HOME/.bashrc" 'KEEP_ME=1'
if [ -f "$DF_CONFIG/local.sh" ]; then
  df_assert 'local config preserved' true
else
  df_assert 'local config preserved' false
fi

env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install.sh" --shell bash --rc-file "$DF_HOME/.bashrc" --yes > /dev/null 2>&1
df_assert_eq 'reinstall after uninstall' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.bashrc" || :)
df_assert_eq 'reinstall has one block' 1 "$DF_MARKERS"

# Non-interactive install without --yes must fail safely.
printf '# untouched\n' > "$DF_HOME/.zshrc"
if env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_CONFIG" \
  sh "$DOTFORGE_ROOT/bootstrap/install.sh" --shell zsh --rc-file "$DF_HOME/.zshrc" \
  < /dev/null > /dev/null 2>&1; then
  df_assert 'non-interactive without --yes refused' false
else
  df_assert 'non-interactive without --yes refused' true
fi
df_assert_file_contains 'no change after refusal' "$DF_HOME/.zshrc" 'untouched'

# Paths containing spaces.
DF_SPACE_HOME=$DF_TMP/home\ with\ space
mkdir -p "$DF_SPACE_HOME"
env HOME="$DF_SPACE_HOME" DOTFORGE_CONFIG_DIR="$DF_SPACE_HOME/.config/dotforge" \
  sh "$DOTFORGE_ROOT/bootstrap/install.sh" --shell zsh --rc-file "$DF_SPACE_HOME/.zshrc" --yes > /dev/null 2>&1
df_assert_eq 'install in path with spaces' 0 "$?"
env HOME="$DF_SPACE_HOME" DOTFORGE_CONFIG_DIR="$DF_SPACE_HOME/.config/dotforge" \
  sh "$DOTFORGE_ROOT/bootstrap/uninstall.sh" --shell zsh --rc-file "$DF_SPACE_HOME/.zshrc" --yes > /dev/null 2>&1
df_assert_eq 'uninstall in path with spaces' 0 "$?"

df_test_summary
