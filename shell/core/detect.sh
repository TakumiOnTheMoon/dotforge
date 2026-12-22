# shellcheck shell=sh
# detect.sh — platform, shell and package manager detection.
# Detection is read-only and never installs or updates anything.

DF_OS="${DF_OS:-unknown}"
DF_DISTRO_ID="${DF_DISTRO_ID:-unknown}"
DF_DISTRO_FAMILY="${DF_DISTRO_FAMILY:-unknown}"
DF_DISTRO_VERSION_ID="${DF_DISTRO_VERSION_ID:-unknown}"
DF_DISTRO_PRETTY_NAME="${DF_DISTRO_PRETTY_NAME:-unknown}"
DF_ARCH="${DF_ARCH:-unknown}"
DF_SHELL_NAME="${DF_SHELL_NAME:-unknown}"
DF_SHELL_VERSION="${DF_SHELL_VERSION:-unknown}"
DF_PKG_MANAGER="${DF_PKG_MANAGER:-unknown}"

# Overridable for tests and containers.
DF_UNAME_BIN="${DF_UNAME_BIN:-uname}"
DF_OS_RELEASE_FILE="${DF_OS_RELEASE_FILE:-/etc/os-release}"

df_detect_os() {
  _df_uname_s=$("$DF_UNAME_BIN" -s 2> /dev/null || printf 'unknown')
  case $_df_uname_s in
    Darwin) DF_OS=darwin ;;
    Linux) DF_OS=linux ;;
    *) DF_OS=unknown ;;
  esac
  [ "$DF_OS" != unknown ]
}

df_detect_arch() {
  _df_uname_m=$("$DF_UNAME_BIN" -m 2> /dev/null || printf 'unknown')
  case $_df_uname_m in
    arm64 | aarch64 | AARCH64) DF_ARCH=arm64 ;;
    x86_64 | amd64 | AMD64) DF_ARCH=x86_64 ;;
    *) DF_ARCH=unknown ;;
  esac
  [ "$DF_ARCH" != unknown ]
}

df_detect_distro() {
  if [ "$DF_OS" = darwin ]; then
    DF_DISTRO_ID=darwin
    DF_DISTRO_FAMILY=darwin
    DF_DISTRO_PRETTY_NAME=macOS
    DF_DISTRO_VERSION_ID=unknown
    return 0
  fi
  if [ "$DF_OS" != linux ] || [ ! -r "$DF_OS_RELEASE_FILE" ]; then
    return 1
  fi

  _df_id=
  _df_version=
  _df_pretty=
  _df_like=
  while IFS='=' read -r _df_key _df_value; do
    _df_value=${_df_value%\"}
    _df_value=${_df_value#\"}
    _df_value=${_df_value%\'}
    _df_value=${_df_value#\'}
    case $_df_key in
      ID) _df_id=$_df_value ;;
      VERSION_ID) _df_version=$_df_value ;;
      PRETTY_NAME) _df_pretty=$_df_value ;;
      ID_LIKE) _df_like=$_df_value ;;
    esac
  done < "$DF_OS_RELEASE_FILE"

  DF_DISTRO_VERSION_ID=${_df_version:-unknown}
  DF_DISTRO_PRETTY_NAME=${_df_pretty:-unknown}
  DF_DISTRO_FAMILY=unknown
  DF_DISTRO_ID=unknown

  case $_df_id in
    ubuntu)
      DF_DISTRO_ID=ubuntu
      DF_DISTRO_FAMILY=debian
      ;;
    debian)
      DF_DISTRO_ID=debian
      DF_DISTRO_FAMILY=debian
      ;;
    rhel)
      DF_DISTRO_ID=rhel
      DF_DISTRO_FAMILY=rhel
      ;;
    centos | centos-stream)
      DF_DISTRO_FAMILY=rhel
      case $_df_pretty in
        *Stream* | *stream*) DF_DISTRO_ID=centos-stream ;;
        *)
          case $_df_version in
            7 | 8) DF_DISTRO_ID=centos-legacy ;;
            *) DF_DISTRO_ID=centos ;;
          esac
          ;;
      esac
      ;;
    rocky | almalinux | ol | amzn | fedora)
      DF_DISTRO_ID=rhel-compatible
      DF_DISTRO_FAMILY=rhel
      ;;
    *)
      case " $_df_like " in
        *" debian "*)
          DF_DISTRO_ID=debian-compatible
          DF_DISTRO_FAMILY=debian
          ;;
        *" rhel "* | *" centos "* | *" fedora "*)
          DF_DISTRO_ID=rhel-compatible
          DF_DISTRO_FAMILY=rhel
          ;;
      esac
      ;;
  esac
  [ "$DF_DISTRO_ID" != unknown ]
}

df_detect_shell() {
  if [ -n "${DF_SHELL_FOR_TEST:-}" ]; then
    _df_shell_path=$DF_SHELL_FOR_TEST
  elif [ -n "${BASH_VERSION:-}" ]; then
    _df_shell_path=bash
  elif [ -n "${ZSH_VERSION:-}" ]; then
    _df_shell_path=zsh
  else
    _df_shell_path=${SHELL:-sh}
  fi
  DF_SHELL_NAME=${_df_shell_path##*/}
  case $DF_SHELL_NAME in
    bash) DF_SHELL_VERSION=${BASH_VERSION:-unknown} ;;
    zsh) DF_SHELL_VERSION=${ZSH_VERSION:-unknown} ;;
    *) DF_SHELL_VERSION=unknown ;;
  esac
  [ "$DF_SHELL_NAME" != unknown ]
}

df_detect_pkg_manager() {
  if [ -n "${DOTFORGE_PKG_MANAGER:-}" ]; then
    DF_PKG_MANAGER=$DOTFORGE_PKG_MANAGER
    return 0
  fi
  case $DF_OS in
    darwin)
      if df_has_cmd brew; then DF_PKG_MANAGER=homebrew; else DF_PKG_MANAGER=unknown; fi
      ;;
    linux)
      if df_has_cmd apt-get; then
        DF_PKG_MANAGER=apt
      elif df_has_cmd dnf; then
        DF_PKG_MANAGER=dnf
      elif df_has_cmd yum; then
        DF_PKG_MANAGER=yum
      else
        DF_PKG_MANAGER=unknown
      fi
      ;;
    *) DF_PKG_MANAGER=unknown ;;
  esac
  [ "$DF_PKG_MANAGER" != unknown ]
}

df_detect_all() {
  df_detect_os || :
  df_detect_arch || :
  df_detect_distro || :
  df_detect_shell || :
  df_detect_pkg_manager || :
  return 0
}
