# Test Environment

This file records what was actually observed, not what is planned.

## Local environment (2026-12-22)

| Item | Value |
|---|---|
| OS | macOS (Darwin), `sw_vers`: ProductVersion 27.3.1, Build 26C91 |
| Architecture | arm64 |
| Bash | GNU bash 3.2.57(1)-release |
| Zsh | 5.9 |
| `sh` | macOS POSIX sh |
| Git | available via Homebrew |
| ShellCheck | not installed system-wide; v0.10.0 official binary downloaded to `/tmp` for CI-equivalent verification |
| shfmt | not installed system-wide; v3.10.0 official binary downloaded to `/tmp` for CI-equivalent verification |
| Bats-core | not installed |
| Docker/Podman | not used |

## Commands executed locally

| Command | Observed result |
|---|---|
| `./scripts/lint.sh` | `bash -n` checked 51 shell files; `vim -S` checked 5 vim files; `zsh -n` OK; ShellCheck/shfmt SKIP when tools absent; lint passed |
| CI-equivalent lint (ShellCheck 0.10.0 + shfmt 3.10.0 from `/tmp`) | Initially failed on `fac807e` with 53 ShellCheck findings and shfmt diffs; after formatting and targeted fixes, `lint exit=0` with clean shellcheck and shfmt steps |
| `./scripts/test.sh` | All tests passed: aliases 7/7, detect 17/17, doctor 5/5, loader 4/4, packages 8/8, profile 5/5, vim 8/8, install integration 18/18, vim install integration 10/10, setup integration 12/12, local-init integration 7/7 (101 assertions total) |

| `./bootstrap/setup.sh --dry-run` | Detected macOS (Darwin) + zsh, resolved `~/.zshrc`, printed preview, wrote nothing |
| `./bootstrap/install.sh --shell zsh --rc-file ~/.zshrc --yes` | Created `~/.zshrc` with one Dotforge block; `zsh -ic 'df-doctor'` reports `zsh 5.9` |
| `./scripts/check.sh` | `version=0.1.0`; startup smoke: bash OK, zsh OK; secret scan: no obvious secrets found; check passed |
| `./scripts/doctor.sh` | Darwin arm64, zsh 5.9, profile default, Homebrew detected; optional tools reported SKIP as expected |

## Not verified locally
- Linux Vim template: tested in CI Vim with `vim -Nu`; clipboard and visual behavior on real Linux desktop terminals not verified.


- ShellCheck and shfmt checks (tools unavailable; CI workflow installs them).
- Real Ubuntu, CentOS Stream, RHEL or other Linux hosts.
- macOS Intel (x86_64).
- GitHub Actions runs (not triggered from this workspace).
- Startup performance numbers (no measurement run yet).
- Real package update operations (intentionally never executed in tests).

## Startup performance baseline method

When a suitable environment is available:

```sh
for i in $(seq 1 100); do
  /usr/bin/time -p zsh -i -c exit 2>&1 | grep real
done
```

Compare with and without the Dotforge block in a temporary HOME, use median values, and record the exact OS/shell versions. No numbers are published until this is actually run.

## Updating this file

After any new verification, update the table above with the command and its observed result. Never mark an untested platform as passed.
