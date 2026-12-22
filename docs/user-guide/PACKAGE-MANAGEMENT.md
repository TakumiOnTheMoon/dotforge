# Package Management

Dotforge provides a unified interface over the platform's native package manager. It never installs a package manager and never updates anything at shell startup.

## Detected managers

| Platform | Manager | Detection |
|---|---|---|
| macOS | Homebrew | `command -v brew` |
| Ubuntu/Debian | APT | `command -v apt-get` |
| CentOS Stream / RHEL / compatible | DNF | `command -v dnf` |
| Legacy systems | YUM | `command -v yum` (only if DNF is absent) |

Override for testing: `DOTFORGE_PKG_MANAGER=homebrew|apt|dnf|yum`.

## Commands

```sh
df-outdated          # read-only: list upgradable packages
df-packages          # read-only: list installed packages
df-update --dry-run  # print the plan, execute nothing
df-update            # refresh index, list updates, upgrade (asks confirmation)
df-update --cleanup  # also run cleanup (explicit opt-in)
df-update --help     # usage
```

## Steps performed by `df-update`

1. Refresh package index/metadata.
2. List outdated packages (informational).
3. Upgrade installed packages.
4. Optional cleanup, only with `--cleanup`.

## Platform details

| Manager | Index | Outdated | Upgrade | Cleanup |
|---|---|---|---|---|
| Homebrew | `brew update` | `brew outdated` | `brew upgrade` | `brew cleanup` |
| APT | `apt-get update` | `apt list --upgradable` | `apt-get upgrade` | `apt-get autoremove` |
| DNF | `dnf check-update` | `dnf check-update` | `dnf upgrade` | `dnf autoremove` |
| YUM | `yum check-update` | `yum check-update` | `yum update` | `yum clean all` |

No distribution upgrade, forced removal, reboot or restart is performed. `dnf/yum check-update` exit code 100 means "updates available" and is treated as informational.

## Privileges

- Homebrew runs as the current user.
- APT/DNF/YUM use `sudo` only when the update is actually executed and the user is not root. Override the binary with `DF_SUDO_BIN` if needed.
- No privilege escalation happens during shell startup or in `--dry-run`.

## Dry-run limitation

`--dry-run` prints the exact plan and command intent, but it cannot predict which packages would be upgraded. It does not simulate package resolver output; that would be a false result.

## Failure behavior

- Index refresh failure stops the update with exit code 1.
- Outdated listing failure warns but does not stop the upgrade.
- Upgrade failure stops with exit code 1.
- Unsupported package manager exits 1 with a clear message.
- Unknown options exit 2.

## Topgrade

Topgrade is recognized by `df-doctor` as an optional tool. Dotforge does not invoke it or update development tools, Git repositories or language package managers implicitly.
