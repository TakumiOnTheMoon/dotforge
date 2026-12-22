# Profiles

Profiles are explicit. Dotforge never switches profile because the user is root, connected over SSH or using a particular hostname.

## Selection

```sh
./bootstrap/install.sh --shell bash --profile default
./bootstrap/install.sh --shell zsh --profile development
./bootstrap/install.sh --shell bash --profile server
```

The installer writes `DOTFORGE_PROFILE` into the managed block. You can also set it in `local.sh` or in your environment before sourcing `init.sh`.

## `default`

For regular terminal users.

- Common file/navigation aliases
- Read-only Git aliases
- Package management helpers
- Discovery and doctor commands

## `development`

Includes everything in `default`, plus:

- `df_dev_info` for development tool locations
- Extra feature declaration for future optional tool integrations

## `server`

For Linux servers.

- Low dependency, fast startup
- Common safe aliases and read-only diagnostics
- Package helpers remain available but nothing runs automatically
- No development helpers
- No automatic install, upgrade, reboot or privileged startup action

## Inspecting the active profile

```sh
df_profile_info
df-doctor | grep profile
```

## Changing later

Re-run the installer with a different `--profile`. It will back up and replace only the managed block. Local overrides in `local.sh` are preserved.
