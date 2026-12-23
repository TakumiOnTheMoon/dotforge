# ADR-008: Template-only Dotfile Management

- Status: Accepted
- Date: 2026-12-22

## Context

ADR-007 introduced a runtime Vim loader under top-level `vim/` plus dedicated install/uninstall scripts. This created two sources of truth alongside the finalized standalone `vimrc.macos.slate.example`, and did not cover the user's zsh color/prompt setup. The project goal is a small public template repository with machine-local overrides outside Git.

## Decision

- Remove the top-level `vim/` runtime directory.
- Treat `config/templates/*.example` as the only public dotfile source of truth.
- Maintain platform-separated templates (`vimrc.macos.slate.example`; future Linux templates as separate files) rather than runtime loaders.
- Use one generic `bootstrap/apply-template.sh` to apply/remove managed blocks for `vim` and `zsh-colors`, with timestamped backups and idempotent managed-block comparison.
- Keep machine-local overrides outside Git (`~/.config/dotforge/local.sh`, `local.vim`, `~/.vimrc`, `~/.zshrc`).

## Alternatives

- Keep the runtime loader and delete the standalone template: conflicts with the user's final tuned standalone vimrc workflow.
- Keep both: unacceptable duplicate source of truth.
- Add one installer per tool: does not scale.

## Consequences

- Positive: clean top-level structure, one source of truth, consistent backup/idempotency, easy to add future templates.
- Negative: per-tool runtime branching is no longer available; platform differences must be expressed as separate templates.
