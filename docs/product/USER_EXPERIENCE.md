# User Experience

## First installation

1. User clones the repository and runs `./bootstrap/install.sh --shell bash|zsh`.
2. The installer detects the shell, resolves the rc file, and prints a preview of the exact managed block.
3. User confirms; the existing rc file is backed up under `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/backups/`.
4. Only the marked block is appended or replaced. All other lines are preserved.
5. User opens a new shell and runs `df-doctor` to confirm the environment.

Failure experience: if the marker block is inconsistent, the installer stops without editing anything.

## Daily use

- Aliases such as `ll`, `lr`, `gs` are available immediately.
- No startup network call, update or privilege escalation occurs.
- `df-help` lists every registered command with category, platform, dependencies and description.

## Software update flow

1. User runs `df-update --dry-run` to see the plan.
2. User runs `df-update` (or `df-update --cleanup` to opt into cleanup).
3. The plan is printed, confirmation is requested, then index refresh, outdated listing and upgrade run in order.
4. Failure at any step stops the flow with a non-zero exit code.

`df-outdated` and `df-packages` are read-only and can be used without confirmation.

## Alias discovery

`df-aliases` filters the command registry by category. `df-help function` shows available functions. The registry is the single source of truth, so documentation and runtime discovery stay in sync.

## Error handling

- Unknown profile: clear error at startup; core shell still works.
- Unsupported package manager: `df-update` exits 1 with a friendly message.
- Unknown option: exit 2 with usage hint via `--help`.
- Missing optional tool: skipped quietly; `df-doctor` reports `SKIP`.

## Configuration extension

Users copy `config/templates/local.sh.example` to `~/.config/dotforge/local.sh`. This file is loaded last and can override aliases, functions and variables. It is never tracked by Git.

## Uninstall and recovery

`./bootstrap/uninstall.sh` shows a preview, asks for confirmation, backs up the rc file again, and removes only the marked block. Local overrides, installed software and user configuration remain untouched. The backed-up file can be restored manually at any time.
