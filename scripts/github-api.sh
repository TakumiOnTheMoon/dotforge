#!/bin/sh
# GitHub API helper. Reads GH_TOKEN from env or local config file; never prints it.
set -eu

if [ $# -lt 2 ]; then
  printf 'Usage: %s METHOD ENDPOINT [JSON_DATA]\n' "$0" >&2
  printf 'ENDPOINT may be /repos/... or a full https://api.github.com/... URL.\n' >&2
  exit 2
fi

DF_METHOD=$1
DF_ENDPOINT=$2
DF_DATA=${3:-}

DF_TOKEN=${GH_TOKEN:-${GITHUB_TOKEN:-}}
if [ -z "$DF_TOKEN" ]; then
  for DF_ENV_FILE in \
    "$HOME/.config/github.env" \
    "${DOTFORGE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/dotforge}/github.env"
  do
    if [ -f "$DF_ENV_FILE" ]; then
      DF_TOKEN=$(sed -n 's/^[[:space:]]*GH_TOKEN=//p' "$DF_ENV_FILE" | head -n 1)
      if [ -z "$DF_TOKEN" ]; then
        DF_TOKEN=$(sed -n '/^[[:space:]]*[^#[:space:]]/p' "$DF_ENV_FILE" | head -n 1)
      fi
      DF_TOKEN=${DF_TOKEN%\"}
      DF_TOKEN=${DF_TOKEN#\"}
      DF_TOKEN=${DF_TOKEN%\'}
      DF_TOKEN=${DF_TOKEN#\'}
      [ -n "$DF_TOKEN" ] && break
    fi
  done
fi

if [ -z "$DF_TOKEN" ]; then
  printf 'ERROR: GH_TOKEN not found in env or ~/.config/github.env\n' >&2
  exit 1
fi

case $DF_ENDPOINT in
  https://api.github.com/*) DF_URL=$DF_ENDPOINT ;;
  /*) DF_URL=https://api.github.com$DF_ENDPOINT ;;
  *) DF_URL=$DF_ENDPOINT ;;
esac

if [ -n "$DF_DATA" ]; then
  curl -sSL -X "$DF_METHOD" \
    -H "Authorization: Bearer $DF_TOKEN" \
    -H 'Accept: application/vnd.github+json' \
    -H 'X-GitHub-Api-Version: 2022-11-28' \
    --data "$DF_DATA" \
    "$DF_URL"
else
  curl -sSL -X "$DF_METHOD" \
    -H "Authorization: Bearer $DF_TOKEN" \
    -H 'Accept: application/vnd.github+json' \
    -H 'X-GitHub-Api-Version: 2022-11-28' \
    "$DF_URL"
fi
