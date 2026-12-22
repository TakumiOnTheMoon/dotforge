# shellcheck shell=sh
# Distribution marker: Ubuntu.

DF_PLATFORM=ubuntu

df_platform_summary() {
  printf 'platform=%s distro=%s version=%s\n' "$DF_PLATFORM" "$DF_DISTRO_ID" "$DF_DISTRO_VERSION_ID"
}
