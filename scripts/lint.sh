#!/bin/sh
# Static checks. Missing optional tools are reported as SKIP, never faked.
set -eu

DF_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DF_ROOT"

DF_FAIL=0
DF_SHELL_FILES=$(find bootstrap shell/core shell/aliases shell/functions platforms profiles packages config scripts tests -type f -name '*.sh' | sort)

printf '== syntax: bash -n ==\n'
for DF_F in $DF_SHELL_FILES; do
  bash -n "$DF_F" || DF_FAIL=1
done
printf 'checked %s shell files\n' "$(printf '%s\n' "$DF_SHELL_FILES" | wc -l | tr -d ' ')"
DF_VIM_TEMPLATES=$(find config/templates -type f -name 'vimrc*.example' | sort)
printf '== syntax: vim template ==\n'
if command -v vim > /dev/null 2>&1; then
  for DF_F in $DF_VIM_TEMPLATES; do
    vim -Nu NONE -n -es -S "$DF_F" -c 'qa!' > /dev/null 2>&1 || DF_FAIL=1
  done
  printf 'checked %s vim templates\n' "$(printf '%s\n' "$DF_VIM_TEMPLATES" | wc -l | tr -d ' ')"
else
  printf 'SKIP: vim not installed\n'
fi

printf '== syntax: zsh -n ==\n'
if command -v zsh > /dev/null 2>&1; then
  zsh -n shell/zsh/zshrc
  zsh -n shell/zsh/config.sh
  printf 'zsh entry points OK\n'
else
  printf 'SKIP: zsh not installed\n'
fi

printf '== shellcheck ==\n'
if command -v shellcheck > /dev/null 2>&1; then
  # shellcheck disable=SC2086
  shellcheck $DF_SHELL_FILES || DF_FAIL=1
else
  printf 'SKIP: shellcheck not installed (CI installs it)\n'
fi

printf '== shfmt ==\n'
if command -v shfmt > /dev/null 2>&1; then
  # shellcheck disable=SC2086
  shfmt -d -i 2 -ci -sr $DF_SHELL_FILES || DF_FAIL=1
else
  printf 'SKIP: shfmt not installed (CI installs it)\n'
fi

[ "$DF_FAIL" -eq 0 ] || {
  printf 'lint failed\n' >&2
  exit 1
}
printf 'lint passed\n'
