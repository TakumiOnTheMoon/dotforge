#!/bin/sh
# shellcheck disable=SC2016  # Vim script passed via -c is intentionally single-quoted

# Unit tests for the public macOS Vim template.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

if ! command -v vim > /dev/null 2>&1; then
  printf '  SKIP vim is not installed\n'
  df_test_summary
  exit 0
fi

DF_TEMPLATE=$DOTFORGE_ROOT/config/templates/vimrc.macos.slate.example
DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-vim-unit.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM

printf '#!/bin/sh\necho hello\n' > "$DF_TMP/sample.sh"
printf 'def main():\n    return 1\n' > "$DF_TMP/sample.py"
printf 'key: value\n' > "$DF_TMP/sample.yaml"
printf '# title\n' > "$DF_TMP/sample.md"

DF_OUT=$DF_TMP/out.txt
env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es \
  -c "redir! > $DF_TMP/messages.txt" \
  -c 'messages' \
  -c 'redir END' \
  -c 'qa!' > /dev/null 2>&1
df_assert_eq 'vim template load exit code' 0 "$?"
df_assert_eq 'vim template messages empty' 0 "$(wc -c < "$DF_TMP/messages.txt" | tr -d ' ')"

for DF_SAMPLE in sample.sh sample.py sample.yaml sample.md; do
  env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es "$DF_TMP/$DF_SAMPLE" \
    -c 'call writefile([&filetype, &tabstop, &shiftwidth, &expandtab, &undofile, &clipboard, execute("colorscheme"), &termguicolors], $DF_TEST_OUT)' \
    -c 'qa!' > /dev/null 2>&1
  DF_FIELDS=$(tr '\n' ' ' < "$DF_OUT")
  case $DF_SAMPLE in
    sample.sh)
      df_assert_contains 'sh filetype and indent' "$DF_FIELDS" 'sh 2 2 1'
      ;;
    sample.py)
      df_assert_contains 'python filetype and indent' "$DF_FIELDS" 'python 4 4 1'
      ;;
    sample.yaml)
      df_assert_contains 'yaml filetype and indent' "$DF_FIELDS" 'yaml 2 2 1'
      ;;
    sample.md)
      df_assert_contains 'markdown filetype and indent' "$DF_FIELDS" 'markdown 2 2 1'
      ;;
  esac
  df_assert_contains 'persistent undo enabled' "$DF_FIELDS" '1 unnamed slate 1'
done

env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es \
  -c "redir! > $DF_OUT" \
  -c 'verbose map' \
  -c 'redir END' \
  -c 'qa!' > /dev/null 2>&1
df_assert_contains 'leader clear search map' "$(cat "$DF_OUT")" ',<Space>'
df_assert_contains 'leader buffers map' "$(cat "$DF_OUT")" ',b'
df_assert_contains 'leader split maps' "$(cat "$DF_OUT")" ',v'

df_test_summary
