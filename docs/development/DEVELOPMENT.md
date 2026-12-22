# Development Guide

## Local commands

```sh
make help      # list targets
make lint      # static checks
make test      # unit + integration tests
make check     # lint, tests, startup smoke, secret scan
make doctor    # environment diagnostics
```

Scripts can also be run directly:

```sh
./scripts/lint.sh
./scripts/test.sh
./scripts/check.sh
./scripts/doctor.sh
```

## Repository layout

See [ARCHITECTURE.md](../architecture/ARCHITECTURE.md) and [MODULES.md](../architecture/MODULES.md).

## Adding a module

1. Choose the correct layer (`shell/core`, `shell/aliases`, `shell/functions`, `platforms`, `packages`, `profiles`).
2. Keep shared code POSIX `sh` compatible.
3. Load it explicitly from `shell/init.sh` or from a profile via `df_load_module`.
4. Register user-facing commands with `df_command_register`.
5. Add a unit test and update docs.

## Adding an alias

```sh
alias example='printf "example\n"'
df_command_register 'example|alias|all|-|print example text'
```

Update `docs/user-guide/ALIASES.md` and `tests/unit/test_aliases.sh`.

## Adding a package adapter

Implement `df_pkg_plan ACTION` and `df_pkg_run ACTION` for `index`, `outdated`, `upgrade`, `cleanup` and `list`. Wire it into `df_pkg_use_manager`. Never run real update commands in tests.

## Compatibility rules

- No Bash 4+/Zsh-only syntax in shared modules.
- No hardcoded paths, usernames or hostnames.
- No network or sudo at startup.
- No real secrets or personal config in the repository.

## Commit style

Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, `refactor:`). Version bumps, tags and pushes require explicit maintainer approval.
