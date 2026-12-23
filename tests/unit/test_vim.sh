#!/bin/sh
# shellcheck disable=SC2016  # Vim script passed via -c is intentionally single-quoted

# Unit tests for the public macOS and Linux Vim templates.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

if ! command -v vim > /dev/null 2>&1; then
  printf '  SKIP vim is not installed\n'
  df_test_summary
  exit 0
fi

DF_TMP=$(mktemp -d "${TMPDIR:-/tmp}/dotforge-vim-unit.XXXXXX")
trap 'rm -rf "$DF_TMP"' EXIT HUP INT TERM

printf '#!/bin/sh\necho hello\n' > "$DF_TMP/sample.sh"
printf 'def main():\n    return 1\n' > "$DF_TMP/sample.py"
printf 'key: value\n' > "$DF_TMP/sample.yaml"
printf '# title\n' > "$DF_TMP/sample.md"

DF_OUT=$DF_TMP/out.txt

for DF_TPL in vimrc.macos.slate.example vimrc.linux.example; do
  DF_TEMPLATE=$DOTFORGE_ROOT/config/templates/$DF_TPL

  env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es \
    -c "redir! > $DF_TMP/messages.txt" \
    -c 'messages' \
    -c 'redir END' \
    -c 'qa!' > /dev/null 2>&1
  df_assert_eq "$DF_TPL load exit code" 0 "$?"
  if grep -Eq 'E[0-9]{3}|Error detected|error:' "$DF_TMP/messages.txt"; then
    sed -n '1,10p' "$DF_TMP/messages.txt"
    df_assert "$DF_TPL has no error messages" false
  else
    df_assert "$DF_TPL has no error messages" true
  fi

  for DF_SAMPLE in sample.sh sample.py sample.yaml sample.md; do
    env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es "$DF_TMP/$DF_SAMPLE" \
      -c 'call writefile(["FT=". &filetype, "TS=". &tabstop, "SW=". &shiftwidth, "ET=". &expandtab, "UNDO=". &undofile, "COLORS=". execute("colorscheme")], $DF_TEST_OUT)' \
      -c 'qa!' > /dev/null 2>&1
    DF_FIELDS=$(tr '\n' ' ' < "$DF_OUT")
    case $DF_SAMPLE in
      sample.sh)
        df_assert_contains "$DF_TPL sh indent" "$DF_FIELDS" 'FT=sh TS=2 SW=2 ET=1'
        ;;
      sample.py)
        df_assert_contains "$DF_TPL python indent" "$DF_FIELDS" 'FT=python TS=4 SW=4 ET=1'
        ;;
      sample.yaml)
        df_assert_contains "$DF_TPL yaml indent" "$DF_FIELDS" 'FT=yaml TS=2 SW=2 ET=1'
        ;;
      sample.md)
        df_assert_contains "$DF_TPL markdown indent" "$DF_FIELDS" 'FT=markdown TS=2 SW=2 ET=1'
        ;;
    esac
    df_assert_contains "$DF_TPL persistent undo" "$DF_FIELDS" 'UNDO=1'
    case $DF_TPL in
      vimrc.macos.slate.example)
        case $DF_FIELDS in
          *'COLORS=slate'* | *'COLORS=habamax'* | *'COLORS=desert'*)
            df_assert "$DF_TPL dark colorscheme" true
            ;;
          *)
            df_assert "$DF_TPL dark colorscheme" false
            ;;
        esac
        ;;
      vimrc.linux.example)
        case $DF_FIELDS in
          *'COLORS=habamax'* | *'COLORS=desert'*)
            df_assert "$DF_TPL dark colorscheme" true
            ;;
          *)
            df_assert "$DF_TPL dark colorscheme" false
            ;;
        esac
        ;;
    esac
  done

  env DF_TEST_OUT="$DF_OUT" vim -Nu "$DF_TEMPLATE" -i NONE -es \
    -c "redir! > $DF_OUT" \
    -c 'verbose map' \
    -c 'redir END' \
    -c 'qa!' > /dev/null 2>&1
  df_assert_contains "$DF_TPL clear search map" "$(cat "$DF_OUT")" ',<Space>'
  df_assert_contains "$DF_TPL buffers map" "$(cat "$DF_OUT")" ',b'
  df_assert_contains "$DF_TPL split maps" "$(cat "$DF_OUT")" ',v'
done

df_test_summary
