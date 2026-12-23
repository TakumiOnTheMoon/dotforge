# Contributing to Dotforge

Thanks for helping improve Dotforge.

## Reporting issues

- Search existing issues first.
- Use the Bug Report or Feature Request template.
- Include OS, distribution, architecture, shell and shell version.
- Never paste real secrets, private config, SSH keys or shell history. Redact hostnames and IPs.

## Development setup

```sh
git clone git@github.com:TakumiOnTheMoon/dotforge.git
cd dotforge
make lint
make test
make check
```

`make check` runs lint, tests, startup smoke tests in Bash and Zsh, and a secret pattern scan. Missing optional tools (ShellCheck, shfmt) are reported as SKIP locally; CI installs them.

## Code conventions

- Shared modules must be POSIX `sh` compatible: no arrays, no `local`, no Bash/Zsh-only syntax.
- Shell-specific code belongs in `shell/bash/` or `shell/zsh/`.
- Use quoted variables, explicit exit codes and fail-safe defaults.
- Do not use `eval` or string-built commands; use direct command calls.
- Do not add network access, auto-update or privilege escalation to shell startup.
- Format with 2-space indentation and LF line endings (see `.editorconfig`).
- Run ShellCheck and shfmt before opening a PR.

## Adding an alias

1. Add it to the correct `shell/aliases/*.sh` file.
2. Register it with `df_command_register 'name|alias|platforms|deps|description'`.
3. Prefer read-only, low-risk commands. Never add force push, hard reset or bulk deletion aliases.
- `main` is protected: all changes must arrive via pull request with required status checks passing
- Never force-push, delete or rewrite `main`; see [branch protection policy](docs/development/BRANCH-PROTECTION.md)


4. Update `docs/user-guide/ALIASES.md` and add a test in `tests/unit/test_aliases.sh`.

## Adding platform support

1. Extend detection in `shell/core/detect.sh` using `/etc/os-release` on Linux.
2. Add a small marker module under `platforms/` only if the platform needs distinct behavior.
3. Package operations belong in `packages/` adapters; never inline platform branching in core functions.
4. Update `docs/architecture/COMPATIBILITY.md` with the real test status. Do not mark untested platforms as tested.

## Adding a profile

1. Add `profiles/<name>/profile.sh` with a small `DF_PROFILE_FEATURES` declaration.
2. Wire it into `shell/init.sh` explicitly.
3. Update `docs/user-guide/PROFILES.md` and add a profile test.

## Pull requests
- Keep only `main`, the current development branch, and occasional major-version branches. Delete short-lived branches after their PR is merged and deployed.
- Follow `docs/architecture/REPOSITORY-STRUCTURE.md`: shell runtime in `shell/`, public dotfile templates in `config/templates/`, no tool-named top-level runtime directories.

- Use Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`, `refactor:`.
- Keep one logical change per PR.
- Include what was tested and what was not tested.
- Do not commit version tags or release changes without explicit maintainer approval.
