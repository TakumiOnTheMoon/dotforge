# shellcheck shell=sh
# Platform marker: Darwin.

DF_PLATFORM=darwin

df_platform_summary() {
  printf 'platform=%s os=%s\n' "$DF_PLATFORM" "$DF_OS"
}
