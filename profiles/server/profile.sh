# shellcheck shell=sh
# shellcheck disable=SC2034  # consumed by df_profile_info in functions/common.sh

# Profile: server — low dependency, no auto install/upgrade, no dev helpers.
# It never escalates privileges or changes behavior based on root/SSH.

DF_PROFILE_FEATURES='common-aliases,common-functions,package-helpers'
