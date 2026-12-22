#!/bin/sh
# Unit tests for the module loader.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

. "$DOTFORGE_ROOT/shell/core/helpers.sh"
. "$DOTFORGE_ROOT/shell/core/loader.sh"

DF_COUNTER_FILE=$(mktemp "${TMPDIR:-/tmp}/dotforge-counter.XXXXXX")
: > "$DF_COUNTER_FILE"
trap 'rm -f "$DF_COUNTER_FILE"' EXIT HUP INT TERM

df_load_module "$DF_TEST_FIXTURES/module-counter.sh" counter
df_load_module "$DF_TEST_FIXTURES/module-counter.sh" counter
DF_COUNT=$(cat "$DF_COUNTER_FILE")
df_assert_eq 'module loaded once' 1 "$DF_COUNT"

if df_module_loaded counter; then
  df_assert 'loaded marker present' true
else
  df_assert 'loaded marker present' false
fi

if df_module_loaded never-loaded; then
  df_assert 'unknown module marker absent' false
else
  df_assert 'unknown module marker absent' true
fi

df_load_module "$DF_TEST_FIXTURES/does-not-exist.sh" missing >/dev/null 2>&1
if [ $? -ne 0 ]; then
  df_assert 'missing module returns non-zero' true
else
  df_assert 'missing module returns non-zero' false
fi

df_test_summary
