# Security Policy

## Supported versions

Security fixes are applied to `main` and the latest published minor version.

## Reporting a vulnerability

Please report security issues privately using GitHub Security Advisories for this repository. Do not open a public issue for an exploitable vulnerability.

Include:

- affected version or commit
- affected platform and shell
- reproduction steps
- impact assessment

Do not include real credentials, private keys or personal data. Redact hostnames and IPs where possible.

## Out of scope

- Vulnerabilities in optional third-party tools (report those to their upstream projects).
- Issues caused by user-provided local overrides outside this repository.
- Social engineering or physical access attacks.

## Safety model

Dotforge does not run at shell startup beyond loading local configuration. Package updates, cleanup and privileged operations only happen when the user explicitly runs `df-update` and confirms. The installer never uses `sudo` and never overwrites user configuration without a backup.
