# Quickstart

## 1. Clone and install

## One-command setup

```sh
./bootstrap/setup.sh
```

Automatically detects macOS/Linux and zsh/bash, resolves `~/.zshrc` or `~/.bashrc`, backs up the existing file and installs Dotforge. This is what the agent runs for “帮我配置我当前机器的sh配置”. Use `--dry-run` to preview without writing.


```sh
git clone git@github.com:TakumiOnTheMoon/dotforge.git
cd dotforge
./bootstrap/install.sh --shell bash
```

Use `--shell zsh` for Zsh. Add `--profile development` or `--profile server` if needed.

The installer shows a preview and asks for confirmation. It never uses `sudo` and never overwrites your rc file without a backup.

## 2. Open a new shell

```sh
exec "$SHELL" -l
```

Or source the rc file manually:

```sh
. ~/.bashrc    # or ~/.zshrc
```

## 3. Verify

```sh
df-doctor
df-help
df-update --dry-run
```

`df-doctor` is read-only. `df-update --dry-run` prints a plan and executes nothing.

## 4. Start using aliases

```sh
ll
lr          # ls -rtl
gs
glog
df-packages
```

Native `ls` is never overridden. Third-party tools are optional.

## 5. Customize

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/dotforge"
cp config/templates/local.sh.example "${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh"
```

Edit `local.sh` for machine-specific aliases or flags. Do not put secrets in it.

## 6. Remove later

```sh
./bootstrap/uninstall.sh --shell bash
```

See [UNINSTALL.md](UNINSTALL.md) for details.
