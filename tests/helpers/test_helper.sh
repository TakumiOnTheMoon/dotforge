#!/bin/sh
# shellcheck disable=SC2034  # consumed by test scripts via source

# Portable test harness (no external dependency such as Bats).
DF_TEST_NAME=${DF_TEST_NAME:-$(basename "$0")}
DF_TEST_PASS=0
DF_TEST_FAIL=0

df_test_init() {
  DOTFORGE_ROOT=${DOTFORGE_ROOT:-$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)}
  export DOTFORGE_ROOT
  DF_TEST_FIXTURES=$DOTFORGE_ROOT/tests/fixtures
  df_test_start
}

df_test_start() {
  printf '== %s ==\n' "$DF_TEST_NAME"
}

df_assert() {
  DF_ASSERT_DESC=$1
  shift
  if "$@"; then
    DF_TEST_PASS=$((DF_TEST_PASS + 1))
    printf '  ok   %s\n' "$DF_ASSERT_DESC"
  else
    DF_TEST_FAIL=$((DF_TEST_FAIL + 1))
    printf '  FAIL %s\n' "$DF_ASSERT_DESC"
  fi
}

df_assert_eq() {
  DF_ASSERT_DESC=$1
  DF_EXPECTED=$2
  DF_ACTUAL=$3
  if [ "$DF_EXPECTED" = "$DF_ACTUAL" ]; then
    DF_TEST_PASS=$((DF_TEST_PASS + 1))
    printf '  ok   %s\n' "$DF_ASSERT_DESC"
  else
    DF_TEST_FAIL=$((DF_TEST_FAIL + 1))
    printf '  FAIL %s (expected=%s actual=%s)\n' "$DF_ASSERT_DESC" "$DF_EXPECTED" "$DF_ACTUAL"
  fi
}

df_assert_contains() {
  DF_ASSERT_DESC=$1
  DF_HAYSTACK=$2
  DF_NEEDLE=$3
  case $DF_HAYSTACK in
    *"$DF_NEEDLE"*)
      DF_TEST_PASS=$((DF_TEST_PASS + 1))
      printf '  ok   %s\n' "$DF_ASSERT_DESC"
      ;;
    *)
      DF_TEST_FAIL=$((DF_TEST_FAIL + 1))
      printf '  FAIL %s (missing: %s)\n' "$DF_ASSERT_DESC" "$DF_NEEDLE"
      ;;
  esac
}

df_assert_file_contains() {
  DF_ASSERT_DESC=$1
  DF_FILE=$2
  DF_NEEDLE=$3
  if grep -q -- "$DF_NEEDLE" "$DF_FILE" 2> /dev/null; then
    DF_TEST_PASS=$((DF_TEST_PASS + 1))
    printf '  ok   %s\n' "$DF_ASSERT_DESC"
  else
    DF_TEST_FAIL=$((DF_TEST_FAIL + 1))
    printf '  FAIL %s (file: %s, needle: %s)\n' "$DF_ASSERT_DESC" "$DF_FILE" "$DF_NEEDLE"
  fi
}

df_test_summary() {
  printf '  result: %s passed, %s failed\n' "$DF_TEST_PASS" "$DF_TEST_FAIL"
  [ "$DF_TEST_FAIL" -eq 0 ] || exit 1
}
