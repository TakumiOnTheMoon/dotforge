#!/bin/sh
# Integration tests for the one-command machine setup workflow.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-setup.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM

# macOS-like: Darwin + zsh -> ~/.zshrc
DF_HOME=$DF_TMP/macos
mkdir -p "$DF_HOME/.config/dotforge"
printf '# keep my zsh config\n' > "$DF_HOME/.zshrc"
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_HOME/.config/dotforge" \
  SHELL=/bin/zsh DF_UNAME_BIN="$DF_TEST_FIXTURES/uname-darwin.sh" \
  sh "$DOTFORGE_ROOT/bootstrap/setup.sh" > /dev/null 2>&1
df_assert_eq 'macos setup exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.zshrc" || :)
df_assert_eq 'macos setup wrote zshrc block' 1 "$DF_MARKERS"
df_assert_file_contains 'macos setup preserved user config' "$DF_HOME/.zshrc" 'keep my zsh config'
if [ -n "$(find "$DF_HOME/.config/dotforge/backups" -mindepth 1 -maxdepth 1 -print -quit 2> /dev/null)" ]; then
  df_assert 'macos setup created backup' true
else
  df_assert 'macos setup created backup' false
fi

# Linux-like: Linux + bash -> ~/.bashrc
DF_HOME=$DF_TMP/linux
mkdir -p "$DF_HOME/.config/dotforge"
printf '# keep my bash config\n' > "$DF_HOME/.bashrc"
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_HOME/.config/dotforge" \
  SHELL=/bin/bash DF_UNAME_BIN="$DF_TEST_FIXTURES/uname-linux.sh" \
  sh "$DOTFORGE_ROOT/bootstrap/setup.sh" > /dev/null 2>&1
df_assert_eq 'linux setup exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.bashrc" || :)
df_assert_eq 'linux setup wrote bashrc block' 1 "$DF_MARKERS"
df_assert_file_contains 'linux setup preserved user config' "$DF_HOME/.bashrc" 'keep my bash config'

# Dry-run must not change anything.
DF_HOME=$DF_TMP/dryrun
mkdir -p "$DF_HOME"
printf '# untouched\n' > "$DF_HOME/.zshrc"
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_HOME/.config/dotforge" \
  SHELL=/bin/zsh DF_UNAME_BIN="$DF_TEST_FIXTURES/uname-darwin.sh" \
  sh "$DOTFORGE_ROOT/bootstrap/setup.sh" --dry-run > /dev/null 2>&1
df_assert_eq 'dry-run exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.zshrc" || :)
df_assert_eq 'dry-run wrote no block' 0 "$DF_MARKERS"

# sh login shell -> ~/.profile
DF_HOME=$DF_TMP/sh
mkdir -p "$DF_HOME/.config/dotforge"
printf '# keep my profile\n' > "$DF_HOME/.profile"
env HOME="$DF_HOME" DOTFORGE_CONFIG_DIR="$DF_HOME/.config/dotforge" \
  SHELL=/bin/sh DF_UNAME_BIN="$DF_TEST_FIXTURES/uname-darwin.sh" \
  sh "$DOTFORGE_ROOT/bootstrap/setup.sh" > /dev/null 2>&1
df_assert_eq 'sh setup exit code' 0 "$?"
DF_MARKERS=$(grep -c '^# >>> dotforge >>>$' "$DF_HOME/.profile" || :)
df_assert_eq 'sh setup wrote profile block' 1 "$DF_MARKERS"

# Unsupported OS fails safely.
DF_HOME=$DF_TMP/unsupported
mkdir -p "$DF_HOME"
printf '#!/bin/sh\nprintf "Unsupported\\n"\n' > "$DF_TMP/uname-unsupported"
chmod +x "$DF_TMP/uname-unsupported"
if env HOME="$DF_HOME" DF_UNAME_BIN="$DF_TMP/uname-unsupported" \
  SHELL=/bin/zsh sh "$DOTFORGE_ROOT/bootstrap/setup.sh" > /dev/null 2>&1; then
  df_assert 'unsupported OS refused' false
else
  df_assert 'unsupported OS refused' true
fi

df_test_summary
