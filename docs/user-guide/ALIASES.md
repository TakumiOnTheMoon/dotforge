# Aliases

Aliases are defined in POSIX-compatible modules and registered with `df_command_register`. Use `df-aliases` to list them at runtime.

## Common (all platforms)

| Alias | Equivalent | Notes |
|---|---|---|
| `ll` | `ls -lah` | Does not override `ls` |
| `la` | `ls -A` | Includes hidden files |
| `lr` | `ls -rtl` | Reverse time sort |
| `lt` | `ls -lt` | Time sort |
| `..` | `cd ..` | Parent directory |
| `...` | `cd ../..` | Two levels up |
| `dfspace` | `df -h` | Human-readable disk usage |
| `duh` | `du -sh` | Summarize current directory |
| `cls` | `clear` | Clear screen |
| `path` | print `$PATH` line by line | Uses `tr` |
| `df-help` | `df_help` | Command catalog |
| `df-aliases` | `df_aliases` | Alias list |
| `df-functions` | `df_functions` | Function list |

## Git (read-only, requires `git`)

| Alias | Equivalent |
|---|---|
| `gs` | `git status` |
| `gd` | `git diff` |
| `gb` | `git branch` |
| `glog` | `git log --oneline --graph --decorate` |
| `gshow` | `git show` |

No force push, hard reset or bulk-delete aliases are provided.

## macOS

| Alias | Equivalent |
|---|---|
| `o` | `open` |

## Linux

| Alias | Equivalent | Dependency |
|---|---|---|
| `ports` | `ss -tulnp` | `iproute2` (`ss`); skipped if unavailable |

## Discovery by category

```sh
df-aliases
df-help alias
df-help function
```

Aliases are only expanded in interactive shells. The underlying functions (for example `df_help`) can be called from scripts.
