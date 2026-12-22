# Branch Protection Policy

`main` is the public release branch. It must be protected against force pushes, deletion and unreviewed direct commits.

## Required settings (GitHub UI)

Repository → Settings → Branches → Add branch ruleset / Branch protection rule for `main`:

- Branch lifecycle
  - ✅ Restrict updates（允许 PR 合并，但禁止直接 push `main`）
  - ✅ Restrict deletions
  - ✅ Block force pushes
  - ⚪ Require linear history（仅在仓库 merge 方式设为 squash/rebase 后启用）
  - ⚪ Restrict creations（通常不需要，`main` 已存在）
- Pull request / review
  - ✅ Require a pull request before merging
  - Required approvals: `1`
  - ✅ Dismiss stale approvals when new commits are pushed
  - ✅ Require review from Code Owners
  - ✅ Require conversation resolution before merging
- Automated verification
  - ✅ Require status checks to pass before merging
  - ✅ Require branches to be up to date before merging（若 UI 出现该子项）
  - Required checks:
    - `lint / shell-lint`
    - `test / Portable shell tests (Ubuntu)`
- Bypass list：留空（等价于包含管理员，不允许绕过）

Optional after the matrix is stable:

- `test / macOS arm64 smoke tests`
- `test / Linux ubuntu:24.04`
- `test / Linux quay.io/centos/centos:stream9`
- `test / Linux rockylinux:9`

Do not add matrix checks until they are consistently green, otherwise PRs will be blocked by unrelated runner failures.

## Why these checks

| Check | Purpose |
|---|---|
| `lint / shell-lint` | ShellCheck, shfmt, bash/zsh syntax |
| `test / Portable shell tests (Ubuntu)` | Unit + integration tests in a clean Linux environment |
| macOS runner check | real Darwin smoke test |
| container checks | Linux distribution detection coverage |

## API equivalent

This requires a token with `Administration: write` permission. Never commit the token.

```sh
curl -X PUT \
  -H "Authorization: Bearer $GH_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/TakumiOnTheMoon/dotforge/branches/main/protection \
  -d '{
    "required_status_checks": {
      "strict": true,
      "contexts": [
        "lint / shell-lint",
        "test / Portable shell tests (Ubuntu)"
      ]
    },
    "enforce_admins": true,
    "required_pull_request_reviews": {
      "required_approving_review_count": 1,
      "dismiss_stale_reviews": true,
      "require_code_owner_reviews": true
    },
    "restrictions": null,
    "allow_force_pushes": false,
    "allow_deletions": false,
    "required_conversation_resolution": true
  }'
```

## Rollback

If a rule blocks legitimate work, update the rule through the same authenticated channel. Never force-push or delete `main` to work around it.
