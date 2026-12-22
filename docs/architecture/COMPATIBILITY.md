# Compatibility Matrix

## Vim configuration status

| Platform | Status | Notes |
|---|---|---|
| macOS Vim 9.1 | Tested locally | Loader, common settings, macOS branch and theme sourced with `vim -Nu NONE`; baseline from an existing macOS user `~/.vimrc` |
| Linux Vim 9.x | Designed, not host-tested | `vim/linux.vim` uses `desert` fallback and conditional `unnamedplus`; platform branch tested by forcing `g:dotforge_vim_platform` in the unit test |

Status legend:

- **Tested** — observed in the current development session (see [TEST-ENVIRONMENT.md](../testing/TEST-ENVIRONMENT.md)).
- **Unit-tested** — detection logic verified with fixtures only; not a real host run.
- **Designed** — implementation intends support, no real or fixture test yet.
- **Experimental** — best effort, limited support promise.
- **Not supported** — out of scope for Phase 1.

## Operating systems

| Platform | Arch | Status | Package manager | Notes |
|---|---|---|---|---|
| macOS (local dev machine, Darwin arm64) | arm64 | Tested | Homebrew (optional) | Startup smoke in Bash 3.2 / Zsh 5.9; installer tests in temp HOME |
| macOS Intel | x86_64 | Designed | Homebrew | No Intel runner has been used |
| Ubuntu 22.04/24.04 | x86_64, arm64 | Unit-tested | APT | `/etc/os-release` fixtures; no real host run |
| Debian and Debian-compatible | x86_64, arm64 | Designed | APT | Detected as `debian`/`debian-compatible`; no adapter tests on real host |
| CentOS Stream 9 | x86_64, arm64 | Unit-tested | DNF | Distinguished from CentOS Linux; no real host run |
| RHEL 9 | x86_64, arm64 | Unit-tested | DNF | Fixture-based detection only; not an official RHEL validation |
| Rocky/Alma/other RHEL-compatible | x86_64, arm64 | Designed | DNF | Labeled `rhel-compatible`, never claimed as RHEL |
| CentOS Linux 7/8 | x86_64, arm64 | Experimental | YUM | Legacy; no full support promise |

## Shells

| Shell | Version | Status | Notes |
|---|---|---|---|
| Bash | 3.2.57 (macOS system) | Tested | Shared modules avoid Bash 4+ features |
| Bash | 5.x | Designed | Syntax compatible; no Bash 5 host used in this session |
| Zsh | 5.9 | Tested | Entry point and startup smoke verified |
| POSIX sh | dash/bash sh mode | Tested | Tests run with `sh`, installer/uninstaller are POSIX sh |
| Fish | any | Not supported | Reserved as a future extension point |

## Tools

| Tool | Status | Notes |
|---|---|---|
| ShellCheck | Not run locally | Not installed; CI workflow installs it |
| shfmt | Not run locally | Not installed; CI workflow installs it |
| Bats-core | Evaluated, not used | Not installed; portable harness used instead (ADR-006) |
| Git | Tested | Used for repository operations only |

## Known limitations

- No real Linux host, container or macOS runner has executed the CI matrix yet.
- No macOS Intel verification.
- Startup performance numbers have not been measured; only the method is documented.
- `df-update --dry-run` prints a plan; it cannot simulate package resolution results.
- Optional tools are detected by `df-doctor` but not activated automatically in Phase 1.
