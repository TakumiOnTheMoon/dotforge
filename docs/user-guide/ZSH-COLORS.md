# Zsh Colors and Prompt

Dotforge provides a public template for the macOS Terminal.app color setup used on personal machines.

## Template

```text
config/templates/zsh-colors.example
```

Contents are generic only: `CLICOLOR`, `LSCOLORS`, `PROMPT`, and completion `list-colors`.

## Apply

```sh
./bootstrap/apply-template.sh --target zsh-colors
./bootstrap/apply-template.sh --target zsh-colors --yes
```

The installer:

- backs up `~/.zshrc` to `~/.dotforge-backups/`
- writes a managed block:

```zsh
# >>> dotforge-colors >>>
...template content...
# <<< dotforge-colors <<<
```

- is idempotent: same template means no write and no new backup

## Remove

```sh
./bootstrap/apply-template.sh --target zsh-colors --remove
```

Only the managed block is removed; other zsh configuration and the Dotforge shell loader block are preserved.

## Verify

```sh
zsh -n ~/.zshrc
zsh -ic 'printf "CLICOLOR=%s LSCOLORS=%s PROMPT=%s\n" "$CLICOLOR" "$LSCOLORS" "${PROMPT:+set}"'
```
