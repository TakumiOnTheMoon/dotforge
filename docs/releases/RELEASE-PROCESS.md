# Release Process (Design)

Status: design only. No release workflow is enabled and no tag is created automatically.

## Versioning

Semantic Versioning (`MAJOR.MINOR.PATCH`). The current version is stored in `VERSION`.

## Pre-release checklist

1. `make check` passes locally.
2. CI lint and test workflows pass on all configured platforms.
3. `CHANGELOG.md` has an entry for the version with date and changes.
4. Docs and code agree: aliases, functions, compatibility matrix and user guide.
5. No secrets, private config or personal data in tracked files.
6. Compatibility matrix marks untested platforms honestly.

## Release steps (require explicit approval)

1. Create a release branch if needed.
2. Update `VERSION` and `CHANGELOG.md`.
3. Commit with `chore: release vX.Y.Z`.
4. Create a signed Git tag `vX.Y.Z`.
5. Push branch and tag only after maintainer approval.
6. Create a GitHub Release from the tag with the changelog excerpt.

## Release workflow

`.github/workflows/release.yml` is intentionally not enabled in Phase 1. It may be added later for artifact checks or publication, but must never publish automatically on every push.

## Rollback

- Do not delete published tags.
- If a release is broken, document the issue, add a patch release, and link it from the changelog.
