# shellcheck shell=sh
# shellcheck disable=SC2034  # consumed by df_profile_info in functions/common.sh

# Profile: development — default features plus developer helpers.

DF_PROFILE_FEATURES='common-aliases,common-functions,package-helpers,development'
df_load_module "$DF_ROOT/shell/functions/development.sh" functions-development
