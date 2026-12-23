# Dotforge

Dotforge is an open-source, cross-platform, modular Unix shell configuration and command automation project. It gives macOS and Linux users a consistent, reliable terminal experience without turning your shell into a growing pile of commands.

## Features

- Modular Bash/Zsh configuration with a single, idempotent loader
- Cross-platform aliases for files, navigation and read-only Git shortcuts
- Platform detection for macOS, Ubuntu, CentOS Stream and RHEL (plus compatible distributions)
- Package manager detection and user-triggered update helpers (Homebrew, APT, DNF, YUM)
- Three explicit profiles: `default`, `development`, `server`
- Local overrides outside Git via XDG-compatible `~/.config/dotforge/local.sh`
- Read-only `df-doctor` diagnostics and command discovery (`df-help`, `df-aliases`, `df-functions`)
- Non-destructive installer/uninstaller with backups and a managed marker block
- Optional third-party tools are detected, never installed automatically

## Supported platforms

| Platform | Status |
## One-command machine setup

Say **“帮我配置我当前机器的sh配置”** to your agent, or run:

```sh
./bootstrap/setup.sh
```

It detects macOS vs Linux and zsh vs bash, resolves `~/.zshrc` / `~/.bashrc`, backs up the existing file, and installs Dotforge with a marked block. No sudo, no network and no package update. Use `--dry-run` to preview.


|---|---|
| macOS Apple Silicon (arm64) | developed and locally smoke-tested |
| macOS Intel (x86_64) | designed, not yet tested |
| Ubuntu x86_64 / arm64 | designed, detection unit-tested, not yet run on a real host |
| CentOS Stream 9 x86_64 / arm64 | designed, detection unit-tested, not yet run on a real host |
| RHEL 9 x86_64 / arm64 | designed, detection unit-tested, not yet run on a real host |
| CentOS Linux 7/8 | legacy, experimental, no full support promise |

See [docs/architecture/COMPATIBILITY.md](docs/architecture/COMPATIBILITY.md) for exact status.

## Vim and Zsh color templates

Dotforge manages Vim and Zsh colors as **public templates + local managed blocks**, not as a runtime loader. macOS uses `config/templates/vimrc.macos.slate.example`, Linux uses `config/templates/vimrc.linux.example`, and Zsh colors use `config/templates/zsh-colors.example`.

```sh
./bootstrap/apply-template.sh --target vim
./bootstrap/apply-template.sh --target zsh-colors
```

See [Vim configuration](docs/user-guide/VIM.md) and [Zsh colors](docs/user-guide/ZSH-COLORS.md).


## Quick start

```sh
git clone git@github.com:TakumiOnTheMoon/dotforge.git
cd dotforge
./bootstrap/install.sh --shell bash      # or --shell zsh
```

The installer prints a preview, asks for confirmation, backs up your existing rc file, and adds only a marked block:

```sh
# >>> dotforge >>>
# Dotforge initialization — managed block, do not edit manually
export DOTFORGE_ROOT="..."
export DOTFORGE_PROFILE="default"
. "$DOTFORGE_ROOT/shell/init.sh"
# <<< dotforge <<<
```

Open a new shell, then:

```sh
df-doctor
df-help
df-update --dry-run
```

Nothing is updated at shell startup. `df-update` must be run explicitly.

## Common commands

| Command | Purpose |
|---|---|
| `ll`, `la`, `lr`, `lt` | file listings (`lr` = `ls -rtl`) |
| `gs`, `gd`, `gb`, `glog` | read-only Git shortcuts |
| `df-update` | refresh index and upgrade packages (interactive) |
| `df-outdated` | list upgradable packages |
| `df-packages` | list installed packages |
| `df-doctor` | read-only environment diagnostics |
| `df-help`, `df-aliases`, `df-functions` | discover available commands |

## Configuration

Choose a profile explicitly (never inferred from root or SSH):

```sh
./bootstrap/install.sh --shell zsh --profile development
```

Local overrides live in:

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh
```

Copy `config/templates/local.sh.example` as a starting point, or run `./bootstrap/init-local.sh` to create it automatically. Never put secrets in this file or in the repository.

## Documentation

- [Documentation index](docs/README.md)
- [Product requirements](docs/product/PRD.md)
- [Architecture](docs/architecture/ARCHITECTURE.md)
- [Compatibility matrix](docs/architecture/COMPATIBILITY.md)
- [User guide](docs/user-guide/QUICKSTART.md)
- [Testing strategy](docs/testing/TEST-STRATEGY.md)
- [Contributing](CONTRIBUTING.md)

## Testing

```sh
make lint      # bash -n, zsh -n; shellcheck/shfmt when installed
make test      # portable unit + integration tests
make check     # lint, tests, startup smoke, secret scan
make doctor    # environment diagnostics
```

No CI status badge is shown because no workflow run has completed yet. See [docs/testing/TEST-ENVIRONMENT.md](docs/testing/TEST-ENVIRONMENT.md) for what was actually verified.

## Contributing

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Please do not include real credentials, private configuration or shell history in reports.

## License

MIT. See [LICENSE](LICENSE).
