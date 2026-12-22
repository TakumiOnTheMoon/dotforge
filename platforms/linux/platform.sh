# shellcheck shell=sh
# Platform marker: Linux.

DF_PLATFORM=linux

df_platform_summary() {
  printf 'platform=%s distro=%s\n' "$DF_PLATFORM" "$DF_DISTRO_ID"
}
