#!/bin/sh
# shellcheck disable=SC2016  # Vim script passed via -c is intentionally single-quoted

# Unit tests for the platform-aware Vim configuration.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

if ! command -v vim > /dev/null 2>&1; then
  printf '  SKIP vim is not installed\n'
  df_test_summary
  exit 0
fi

DF_OUT=$(mktemp "${TMPDIR:-/tmp}/dotforge-vim-test.XXXXXX")
trap 'rm -f "$DF_OUT"' EXIT HUP INT TERM

env DF_TEST_OUT="$DF_OUT" vim -Nu NONE -n -es \
  --cmd 'let g:dotforge_vim_platform = "macos"' \
  -S "$DOTFORGE_ROOT/vim/init.vim" \
  -c 'call writefile(["TF=". &tabstop, "SW=". &shiftwidth, "ET=". &expandtab, "MACOS=". g:loaded_dotforge_vim_macos, "LOADED=". g:loaded_dotforge_vim], $DF_TEST_OUT)' \
  -c 'qa!' > /dev/null 2>&1
df_assert_eq 'vim macos load exit code' 0 "$?"
DF_MACOS_OUT=$(cat "$DF_OUT")
df_assert_contains 'vim common indent loaded' "$DF_MACOS_OUT" 'TF=4'
df_assert_contains 'vim expandtab loaded' "$DF_MACOS_OUT" 'ET=1'
df_assert_contains 'vim macos module loaded' "$DF_MACOS_OUT" 'MACOS=1'
df_assert_contains 'vim loader guard' "$DF_MACOS_OUT" 'LOADED=1'

: > "$DF_OUT"
env DF_TEST_OUT="$DF_OUT" vim -Nu NONE -n -es \
  --cmd 'let g:dotforge_vim_platform = "linux"' \
  -S "$DOTFORGE_ROOT/vim/init.vim" \
  -c 'call writefile(["TF=". &tabstop, "SW=". &shiftwidth, "ET=". &expandtab, "LINUX=". g:loaded_dotforge_vim_linux, "LOADED=". g:loaded_dotforge_vim], $DF_TEST_OUT)' \
  -c 'qa!' > /dev/null 2>&1
df_assert_eq 'vim linux load exit code' 0 "$?"
DF_LINUX_OUT=$(cat "$DF_OUT")
df_assert_contains 'vim linux common indent' "$DF_LINUX_OUT" 'TF=4'
df_assert_contains 'vim linux module loaded' "$DF_LINUX_OUT" 'LINUX=1'
df_assert_contains 'vim linux loader guard' "$DF_LINUX_OUT" 'LOADED=1'

df_test_summary
