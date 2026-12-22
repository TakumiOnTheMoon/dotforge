# shellcheck shell=sh
# Distribution marker: CentOS Stream and CentOS Linux (legacy).
# Stream and legacy CentOS are deliberately kept distinct in detection.

DF_PLATFORM=$DF_DISTRO_ID

df_platform_summary() {
  printf 'platform=%s distro=%s version=%s\n' "$DF_PLATFORM" "$DF_DISTRO_ID" "$DF_DISTRO_VERSION_ID"
}
