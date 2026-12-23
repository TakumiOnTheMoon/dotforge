# Repository Structure

This document defines the top-level contract of Dotforge. The goal is a small, understandable public repository with one source of truth per concern.

## Top-level layout

| Path | Responsibility | Add here when |
|---|---|---|
| `bootstrap/` | Machine-local installation and initialization | Applying Dotforge to a user's rc files or local config |
| `shell/` | Shell runtime loaded by Bash/Zsh | Adding portable shell runtime behavior |
| `platforms/` | OS distribution markers / future platform hooks | A platform needs distinct runtime behavior |
| `profiles/` | Explicit user profiles (`default`, `development`, `server`) | A profile needs distinct runtime modules |
| `packages/` | Package manager adapters | Adding or improving a native OS package manager |
| `config/templates/` | Public dotfile templates (`*.example`) | Adding a user-facing config template |
| `scripts/` | Developer/CI helper commands | Adding lint, test, doctor, API or check helpers |
| `tests/` | Unit, integration, fixtures and harness | Adding automated verification |
| `docs/` | Product, architecture, user, development, testing, decisions, releases | Documenting behavior or decisions |
| `.github/` | Workflows, issue/PR templates, CODEOWNERS, Dependabot | Changing GitHub collaboration/CI |

Root files: `AGENTS.md`, `README.md`, `README.zh-CN.md`, `LICENSE`, `CHANGELOG.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `VERSION`, `Makefile`.

## Core rules

1. **No tool-named top-level directories.** Do not add `vim/`, `zsh/`, `git/` as runtime directories. A tool's configuration belongs in `config/templates/`.
2. **One source of truth.** A final tuned dotfile is tracked once under `config/templates/*.example`; do not keep a parallel runtime loader for the same config.
3. **Templates are public, local files are private.** Tracked templates contain only generic or fictional values. Real machine config stays in `~/.vimrc`, `~/.zshrc`, `~/.config/dotforge/local.sh`, `local.vim`, `~/.config/github.env`, and is never committed.
4. **Backup before modification.** `bootstrap/` scripts must back up existing rc files to `~/.dotforge-backups/` (or the documented shell backup dir) before writing.
5. **Marker blocks only.** Local changes made by Dotforge are confined to recognized start/end markers; user content outside the block must be preserved.
6. **Platform separation by templates.** macOS and Linux dotfiles are separate templates, not a single file with hidden platform branches.
7. **Extension points are controlled.** `platforms/` and `profiles/` are retained for future runtime extensions. If they remain marker-only for long, consolidate them into `shell/core/`.

## Branch topology

Only these branch kinds should exist:

- `main`: protected, releasable
- current development branch: short-lived, one active at a time
- major-version branch: occasional, only for large version work

After verification and deployment, merge into `main` and delete the branch.

## Adding a new top-level directory

A new top-level directory must satisfy all of:

- It cannot fit in an existing directory without mixing concerns.
- It is not merely a tool name or a single config template.
- Its responsibility can be described in one sentence.
- `docs/architecture/REPOSITORY-STRUCTURE.md` and `AGENTS.md` are updated in the same PR.

When in doubt, put the change in an existing directory.
