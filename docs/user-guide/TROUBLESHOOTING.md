# Troubleshooting

## `df-doctor: command not found`

First check whether the managed block was loaded:

```sh
grep -n 'dotforge' ~/.bashrc    # or ~/.zshrc
```

Open a new shell or source the rc file. If you moved the repository, rerun the installer so `DOTFORGE_ROOT` points to the new path.

Aliases such as `df-doctor` are only expanded in **interactive** shells. In `bash -c`, `zsh -c` or scripts, call the underlying function instead:

```sh
df_doctor
df_update --dry-run
```

## `DOTFORGE_ROOT is not set to a valid directory`

The repository was moved or deleted. Reinstall from the new location:

```sh
./bootstrap/install.sh --shell bash
```

## Installer refuses to edit my rc file

It found inconsistent Dotforge markers (a start marker without an end marker, or more than one block). Remove the broken markers manually or restore a backup, then rerun the installer.

## `no supported package manager detected`

Dotforge could not find Homebrew, `apt-get`, `dnf` or `yum`. Check `df-doctor` and, if needed, override explicitly:

```sh
DOTFORGE_PKG_MANAGER=homebrew df-outdated
```

## `sudo` prompt during `df-update`

APT/DNF/YUM need root privileges for index refresh and upgrade. This only happens when you explicitly run `df-update`. Use `df-update --dry-run` to see the plan first. No `sudo` is used at startup or by the installer.

## `dnf check-update` returned a strange code

Exit 100 from `dnf`/`yum check-update` means updates are available. Dotforge normalizes it to success.

## macOS Bash is 3.2 — will this work?

Yes. Shared modules are POSIX `sh` compatible and avoid arrays, `local`, `[[ ]]` and Bash 4+ features. `df-doctor` reports a WARN for macOS Bash 3.2 as informational.

## An optional tool is missing

That is expected. Dotforge works without eza, bat, fzf, zoxide, Starship, chezmoi and Topgrade. `df-doctor` shows `SKIP` for missing optional tools.

## I lost a configuration change

Backups are in:

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/backups/
```

Compare and restore manually. Backups are never overwritten automatically.

## Something else

Please open an issue using the Bug Report template and include OS, shell, shell version and the output of `df-doctor`. Redact all private information.
