# shellcheck shell=sh
# Distribution marker: RHEL and RHEL-compatible distributions.
# Compatibility is reported separately; this is not an official RHEL claim.

DF_PLATFORM=$DF_DISTRO_ID

df_platform_summary() {
  printf 'platform=%s distro=%s version=%s\n' "$DF_PLATFORM" "$DF_DISTRO_ID" "$DF_DISTRO_VERSION_ID"
}
