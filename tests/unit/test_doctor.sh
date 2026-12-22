#!/bin/sh
# shellcheck disable=SC2034  # consumed by sourced detect.sh via environment

# Unit tests for read-only doctor output.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

DF_SHELL_FOR_TEST=/bin/bash
. "$DOTFORGE_ROOT/shell/init.sh"

DF_DOCTOR_OUT=$(df_doctor 2>&1)
df_assert_contains 'doctor header' "$DF_DOCTOR_OUT" 'Dotforge doctor'
df_assert_contains 'doctor reports root' "$DF_DOCTOR_OUT" 'dotforge-root'
df_assert_contains 'doctor reports os' "$DF_DOCTOR_OUT" 'os'
df_assert_contains 'doctor reports package manager' "$DF_DOCTOR_OUT" 'package-manager'
df_assert_contains 'doctor reports optional tools' "$DF_DOCTOR_OUT" 'tool:fzf'

df_test_summary
