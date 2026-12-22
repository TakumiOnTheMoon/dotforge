# shellcheck shell=sh
# init.sh — single Dotforge entry point, sourced by shell/bash/bashrc and
# shell/zsh/zshrc. Safe to source more than once. POSIX sh compatible.

if [ -n "${DF_INITIALIZED:-}" ]; then
  return 0 2>/dev/null || exit 0
fi
DF_INITIALIZED=1

DF_ROOT="${DOTFORGE_ROOT:-}"
if [ -z "$DF_ROOT" ] || [ ! -d "$DF_ROOT" ]; then
  printf '[dotforge] ERROR: DOTFORGE_ROOT is not set to a valid directory\n' >&2
  unset DF_INITIALIZED
  return 1 2>/dev/null || exit 1
fi

. "$DF_ROOT/shell/core/helpers.sh"
. "$DF_ROOT/shell/core/commands.sh"
. "$DF_ROOT/shell/core/detect.sh"
df_detect_all

. "$DF_ROOT/shell/core/loader.sh"

# 1-3. Core is loaded; common aliases and functions follow.
df_load_module "$DF_ROOT/shell/aliases/common.sh" aliases-common
df_load_module "$DF_ROOT/shell/aliases/files.sh" aliases-files
df_load_module "$DF_ROOT/shell/aliases/git.sh" aliases-git
df_load_module "$DF_ROOT/shell/functions/common.sh" functions-common
df_load_module "$DF_ROOT/shell/functions/packages.sh" functions-packages
df_load_module "$DF_ROOT/shell/functions/system.sh" functions-system
df_load_module "$DF_ROOT/shell/functions/git.sh" functions-git

# 4. Operating system.
case $DF_OS in
  darwin)
    df_load_module "$DF_ROOT/platforms/darwin/platform.sh" platform-darwin
    df_load_module "$DF_ROOT/shell/aliases/macos.sh" aliases-macos
    ;;
  linux)
    df_load_module "$DF_ROOT/platforms/linux/platform.sh" platform-linux
    df_load_module "$DF_ROOT/shell/aliases/linux.sh" aliases-linux
    ;;
esac

# 5. Linux distribution.
case $DF_DISTRO_ID in
  ubuntu)
    df_load_module "$DF_ROOT/platforms/linux/ubuntu/platform.sh" platform-ubuntu
    ;;
  centos|centos-stream|centos-legacy)
    df_load_module "$DF_ROOT/platforms/linux/centos/platform.sh" platform-centos
    ;;
  rhel|rhel-compatible)
    df_load_module "$DF_ROOT/platforms/linux/rhel/platform.sh" platform-rhel
    ;;
esac

# 6. Shell-specific configuration.
case $DF_SHELL_NAME in
  bash) df_load_module "$DF_ROOT/shell/bash/config.sh" shell-config-bash ;;
  zsh) df_load_module "$DF_ROOT/shell/zsh/config.sh" shell-config-zsh ;;
esac

# 7. Profile (explicit via DOTFORGE_PROFILE; never inferred from root/SSH).
DF_PROFILE=${DOTFORGE_PROFILE:-default}
case $DF_PROFILE in
  default)
    df_load_module "$DF_ROOT/profiles/default/profile.sh" profile-default
    ;;
  development)
    df_load_module "$DF_ROOT/profiles/default/profile.sh" profile-default
    df_load_module "$DF_ROOT/profiles/development/profile.sh" profile-development
    ;;
  server)
    df_load_module "$DF_ROOT/profiles/server/profile.sh" profile-server
    ;;
  *)
    df_msg error "unknown profile '$DF_PROFILE' (expected: default, development, server)"
    ;;
esac

# 8. User local overrides, outside Git.
DF_LOCAL_CONFIG_LOADED=0
_df_local_config=$(df_local_config_path)
if [ -f "$_df_local_config" ]; then
  . "$_df_local_config"
  DF_LOCAL_CONFIG_LOADED=1
fi
unset _df_local_config
