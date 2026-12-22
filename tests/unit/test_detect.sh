#!/bin/sh
# shellcheck disable=SC2016  # shell code passed to bash -c is intentionally single-quoted

# Unit tests for platform detection.
. "$(dirname "$0")/../helpers/test_helper.sh"
df_test_init

unset DF_OS DF_ARCH DF_DISTRO_ID DF_DISTRO_FAMILY DF_DISTRO_VERSION_ID DF_DISTRO_PRETTY_NAME
unset DF_SHELL_NAME DF_SHELL_VERSION DF_PKG_MANAGER DOTFORGE_PKG_MANAGER

. "$DOTFORGE_ROOT/shell/core/helpers.sh"
. "$DOTFORGE_ROOT/shell/core/detect.sh"
DF_SHELL_FOR_TEST=/bin/bash
DF_ORIGINAL_PATH=$PATH

# Darwin / arm64
DF_UNAME_BIN=$DF_TEST_FIXTURES/uname-darwin.sh
df_detect_os
df_assert_eq 'darwin detected' darwin "$DF_OS"
df_detect_arch
df_assert_eq 'arm64 detected' arm64 "$DF_ARCH"
df_detect_distro
df_assert_eq 'darwin distro' darwin "$DF_DISTRO_ID"
df_assert_eq 'darwin family' darwin "$DF_DISTRO_FAMILY"
PATH=/usr/bin:/bin
df_detect_pkg_manager
df_assert_eq 'no brew => unknown package manager' unknown "$DF_PKG_MANAGER"
PATH=$DF_ORIGINAL_PATH

# Ubuntu / x86_64
DF_UNAME_BIN=$DF_TEST_FIXTURES/uname-linux.sh
DF_OS_RELEASE_FILE=$DF_TEST_FIXTURES/os-release-ubuntu
df_detect_os
df_assert_eq 'linux detected' linux "$DF_OS"
df_detect_arch
df_assert_eq 'x86_64 detected' x86_64 "$DF_ARCH"
df_detect_distro
df_assert_eq 'ubuntu detected' ubuntu "$DF_DISTRO_ID"
df_assert_eq 'debian family' debian "$DF_DISTRO_FAMILY"
PATH=$DF_TEST_FIXTURES/bin:/usr/bin:/bin
df_detect_pkg_manager
df_assert_eq 'apt detected' apt "$DF_PKG_MANAGER"
PATH=$DF_ORIGINAL_PATH

# CentOS Stream is distinct from CentOS Linux.
DF_OS_RELEASE_FILE=$DF_TEST_FIXTURES/os-release-centos-stream
df_detect_distro
df_assert_eq 'centos stream detected' centos-stream "$DF_DISTRO_ID"
df_assert_eq 'centos stream family' rhel "$DF_DISTRO_FAMILY"

# CentOS Linux 8 is legacy.
DF_OS_RELEASE_FILE=$DF_TEST_FIXTURES/os-release-centos8
df_detect_distro
df_assert_eq 'centos 8 legacy' centos-legacy "$DF_DISTRO_ID"

# RHEL
DF_OS_RELEASE_FILE=$DF_TEST_FIXTURES/os-release-rhel
df_detect_distro
df_assert_eq 'rhel detected' rhel "$DF_DISTRO_ID"

# Explicit override
DOTFORGE_PKG_MANAGER=dnf
df_detect_pkg_manager
df_assert_eq 'package manager override' dnf "$DF_PKG_MANAGER"

df_detect_shell
df_assert_eq 'shell name from override' bash "$DF_SHELL_NAME"

# Current interpreter takes precedence over $SHELL (e.g. bash launched from zsh).
DF_RUNTIME_SHELL=$(env -u DF_SHELL_FOR_TEST SHELL=/bin/zsh bash -c '
  . "$DOTFORGE_ROOT/shell/core/helpers.sh"
  . "$DOTFORGE_ROOT/shell/core/detect.sh"
  df_detect_shell
  printf "%s" "$DF_SHELL_NAME"
' 2> /dev/null)
df_assert_eq 'runtime bash detected over $SHELL' bash "$DF_RUNTIME_SHELL"

df_test_summary
