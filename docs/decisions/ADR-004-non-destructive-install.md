# ADR-004: Non-destructive Configuration Injection

- Status: Accepted
- Date: 2026-12-22

## Context

An installer that overwrites `.zshrc` or `.bashrc` is unacceptable, and repeated installs must not append duplicate blocks.

## Decision

Install a clearly marked block (`# >>> dotforge >>>` / `# <<< dotforge <<<`) into the user's rc file. Before editing, the installer strips any existing Dotforge block, generates the new file in a temp file, compares it with the current file, and creates a timestamped backup before writing. Uninstall removes only the marked block.

## Alternatives

- Append unmarked lines: cannot be removed safely.
- Overwrite the rc file with a managed template: destroys user configuration.
- Require users to edit files manually: poor usability.

## Consequences

- Positive: user content preserved, idempotent, reversible.
- Negative: users must not edit lines inside the managed block.
