# Test Strategy

## Goals

- Catch syntax and portability errors before users see them.
- Verify detection logic without touching real systems.
- Verify install/uninstall against temporary HOME directories.
- Ensure no test modifies the developer's real shell configuration or packages.

## Layers

### 1. Static checks

`./scripts/lint.sh`:

- `bash -n` on all shell modules and scripts
- `zsh -n` on Zsh entry points
- ShellCheck and shfmt when installed; SKIP otherwise (CI installs them)

### 2. Unit tests

`tests/unit/*.sh` with a POSIX harness (`tests/helpers/test_helper.sh`):

- OS/architecture/distro detection with `uname` and `/etc/os-release` fixtures
- package manager detection with PATH fixtures and overrides
- loader deduplication and cycle safety
- alias definitions and registry-based discovery
- package plan output and exit codes (no real package commands)
- profile loading and local config override
- doctor output

### 3. Integration tests

`tests/integration/test_install.sh`:

- fresh install into a temp HOME
- existing config preserved
- backup created
- repeat install idempotency
- uninstall removes only the managed block
- local config preserved
- reinstall after uninstall
- non-interactive refusal without `--yes`
- paths containing spaces

### 4. Cross-platform tests

CI design in `.github/workflows/test.yml`:

- Ubuntu runner for portable shell tests
- macOS runner for real Darwin smoke tests
- Linux containers for Ubuntu/CentOS Stream/RHEL-compatible detection

Status of CI execution is recorded in [TEST-ENVIRONMENT.md](TEST-ENVIRONMENT.md). No unexecuted platform is marked as passed.

## Rules

- Never run real package update commands in tests.
- Never modify the real `~/.bashrc`, `~/.zshrc` or `~/.config/dotforge`.
- Use fixtures and mocks for external dependencies.
- Use temporary directories and clean them up with traps.
- Tests must return non-zero on failure.

## Commands

```sh
make lint     # static checks
make test     # unit + integration
make check    # lint, tests, startup smoke, secret scan
make doctor   # environment diagnostics
```
