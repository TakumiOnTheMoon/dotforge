# Customization

## Local configuration path

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh
```

Set `DOTFORGE_CONFIG_DIR` to override the whole config directory. The file is loaded after all Dotforge modules, so it can override aliases, functions and variables. It is not tracked by Git.

## Getting started

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/dotforge"
cp config/templates/local.sh.example "${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh"
```

## Examples

Change a default alias:

```sh
alias ll='ls -l'
```

Set the profile without reinstalling:

```sh
DOTFORGE_PROFILE=development
```

Override the sudo binary used by package helpers:

```sh
DF_SUDO_BIN=/usr/bin/sudo
```

Add your own function:

```sh
my_projects() {
  cd "$HOME/projects" || return 1
}
```

## Safe practices

- Use absolute paths or standard variables; do not hardcode another user's home directory.
- Keep secrets, tokens, private keys and proxy subscription URLs out of this file and out of Git.
- Do not call `df-update` from `local.sh`; startup automation is explicitly out of scope.
- Do not place privileged commands in startup configuration.

## Optional tools

Dotforge detects optional tools but does not activate them automatically in Phase 1. `df-doctor` reports their status with `OK` or `SKIP`.

## Discovering commands after customization

```sh
df-help
df-aliases
df-functions
```

The registry reflects Dotforge's built-in commands; custom aliases defined only in `local.sh` should be documented by the user.
