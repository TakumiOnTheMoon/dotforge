# Local Configuration Convention

This public repository tracks **templates only**. It never tracks machine-specific configuration or user privacy.

## Names

| Kind | Location | Tracked? | Example |
|---|---|---|---|
| Public template | `config/templates/<name>.example` | yes | `local.sh.example` |
| Machine-local config | `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh` | no | created from template |
| Machine-local Vim config | `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.vim` | no | created from template |
| Experimental / scratch | any filename ending in `.exp` | no | `notes.exp` |

`.gitignore` ignores `*.local`, `*.local.*`, `*.exp`, `*.exp.*`, `local.sh`, `local.vim` and `.env.local`.

## First run after clone

```sh
./bootstrap/init-local.sh
```

The script:

- creates `local.sh` and `local.vim` from the tracked `.example` templates;
- never overwrites an existing local file;
- can be called with `--check` to only verify that local files exist.

`bootstrap/setup.sh` calls this check automatically and initializes missing files before installation. `bootstrap/apply-template.sh` applies Vim and Zsh color templates with managed blocks. `--dry-run` does not create local files.

## What belongs where

- Public docs, aliases and platform logic: tracked files with generic examples.
- Real shell overrides, Vim overrides, tokens, hostnames, IPs, MACs, machine names: local files only.
- Never commit real values, even in a temporary file. Use `.exp` for local experiments.

## Verification

```sh
./bootstrap/init-local.sh --check   # should pass after initialization
git status --short                  # local files must not appear
```
