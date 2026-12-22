# Uninstall

## Basic usage

```sh
./bootstrap/uninstall.sh --shell bash
./bootstrap/uninstall.sh --shell zsh
```

The uninstaller prints a preview, asks for confirmation, backs up the rc file again, and removes only the managed block.

## Options

| Option | Meaning |
|---|---|
| `--shell bash\|zsh` | Choose target shell |
| `--rc-file PATH` | Override rc file path |
| `--yes`, `-y` | Skip confirmation (automation/tests only) |
| `--help`, `-h` | Show usage |

## What is removed

Only these lines and their content:

```sh
# >>> dotforge >>>
...
# <<< dotforge <<<
```

## What is preserved

- All other lines in your rc file
- `~/.config/dotforge/local.sh` and other local config
- Backup files under `~/.config/dotforge/backups/`
- Software you installed yourself
- Any Git repositories or unrelated tools

## Failure behavior

- If no block is found, the uninstaller exits 0 and changes nothing.
- If markers are inconsistent, it refuses to edit and exits non-zero.
- If confirmation is declined, nothing is changed.
- Non-interactive execution without `--yes` fails safely.

## Reinstalling

Run the installer again after uninstalling. Local overrides are still valid, so customization returns automatically.

## Manual recovery

To restore a previous rc file, copy the desired backup from:

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/backups/
```

over the rc file. Review the content before restoring.
