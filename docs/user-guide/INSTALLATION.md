# Installation

## Requirements

## One-command setup (recommended)

```sh
./bootstrap/setup.sh
```

This is the workflow used when you say “帮我配置我当前机器的sh配置”. It detects the OS and shell, chooses the rc file, prints a preview, backs up any existing file, and installs Dotforge. No sudo, no network, no package update.

To preview only:

```sh
./bootstrap/setup.sh --dry-run
```


- macOS or Linux
- Bash or Zsh
- POSIX `sh` available for the installer
- No mandatory third-party packages

## Basic usage

```sh
./bootstrap/install.sh --shell bash
./bootstrap/install.sh --shell zsh
```

If `--shell` is omitted, the installer uses the basename of `$SHELL`.

## Options

| Option | Meaning |
|---|---|
| `--shell bash\|zsh\|sh` | Choose the target shell and default rc file (`sh` → `~/.profile`) |
| `--rc-file PATH` | Override the rc file path (useful for tests) |
| `--profile default\|development\|server` | Explicit profile; default is `default` |
| `--yes`, `-y` | Skip confirmation (automation/tests only) |
| `--help`, `-h` | Show usage |

## What the installer does

1. Resolves the repository root and target rc file.
2. Builds a managed block:

```sh
# >>> dotforge >>>
# Dotforge initialization — managed block, do not edit manually
export DOTFORGE_ROOT="..."
export DOTFORGE_PROFILE="default"
. "$DOTFORGE_ROOT/shell/init.sh"
# <<< dotforge <<<
```

3. Removes any existing Dotforge block from the generated file.
4. Prints a preview and asks for confirmation.
5. Creates a timestamped backup of the existing rc file.
6. Writes the new rc file.

## Backups

Backups are stored in:

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/backups/
```

Names include the original filename and a timestamp, with a numeric suffix if needed. Existing backups are never overwritten.

## Idempotency

Running the installer again with the same options produces no change: no duplicate block, no new backup. Changing the profile or repository path regenerates the block after a new backup and confirmation.

## Safety

- No `sudo`, no network access, no package installation.
- Existing rc content is preserved.
- Inconsistent markers stop the installer before any edit.
- Non-interactive execution without `--yes` fails safely.

## Testing installation safely

```sh
TMP_HOME=$(mktemp -d)
HOME="$TMP_HOME" DOTFORGE_CONFIG_DIR="$TMP_HOME/.config/dotforge" \
  ./bootstrap/install.sh --shell bash --rc-file "$TMP_HOME/.bashrc" --yes
```

This never touches your real shell configuration.
