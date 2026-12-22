# ADR-003: Optional Integration with Third-party Tools

- Status: Accepted
- Date: 2026-12-22

## Context

Users may already use Homebrew, Oh My Zsh, eza, bat, fzf, zoxide, Starship, chezmoi or Topgrade. Dotforge must not conflict with or install them.

## Decision

Treat all third-party tools as optional. Detect them with `command -v`, report status in `df-doctor`, and never initialize another framework's internals. Automatic installation is prohibited.

## Alternatives

- Bundle and install a curated tool set: invasive and surprising.
- Require Oh My Zsh/Starship: excludes users who prefer plain shells.
- Vendor copies of tools: unnecessary maintenance burden.

## Consequences

- Positive: works on minimal systems; no framework conflicts.
- Negative: enhanced features are unavailable until users install tools themselves.
