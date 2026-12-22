# Branch Protection Policy

`main` is the public release branch. It must be protected against force pushes, deletion and direct commits. In personal-developer mode, PRs are still required, but human approval is not; required status checks are the gate.

## Branch taxonomy

Keep the repository branch list small:

- `main`: protected, releasable, always the integration target.
- Current development branch: at most one active branch for ongoing work.
- Major-version branch: only for large, long-running version work (`major/x`, `release/x`), created when needed.
- Short-lived branches (`feat/`, `fix/`, `docs/`, `ci/`, Dependabot): create → verify → PR → merge → delete.

After a branch has been verified and deployed, merge it into `main` and delete the branch. Do not keep stale branches as archives; Git history in `main` is the source of truth.


## Required settings (GitHub UI)

Repository → Settings → Branches → Add branch ruleset / Branch protection rule for `main`:

- Branch lifecycle
  - ⚪ Restrict updates（不要启用：Rulesets 中会连 PR merge 一起阻止；用 Require a pull request before merging 阻止直推）
  - ✅ Restrict deletions
  - ✅ Block force pushes
  - ⚪ Require linear history（仅在仓库 merge 方式设为 squash/rebase 后启用）
  - ⚪ Restrict creations（通常不需要，`main` 已存在）
- Pull request / review
  - ✅ Require a pull request before merging
  - Required approvals: `0`
  - ⚪ Dismiss stale approvals when new commits are pushed（0 approval 模式下无意义）
  - ⚪ Require review from Code Owners（个人开发者模式关闭，避免自我审批阻塞）
  - ⚪ Require conversation resolution before merging（可选，个人项目可关闭）
- Automated verification
  - ✅ Require status checks to pass before merging
  - ✅ Require branches to be up to date before merging（若 UI 出现该子项）
  - Required checks:
    - `shell-lint`
    - `Portable shell tests (Ubuntu)`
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
| `shell-lint` | ShellCheck, shfmt, bash/zsh syntax |
| `Portable shell tests (Ubuntu)` | Unit + integration tests in a clean Linux environment |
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
        "shell-lint",
        "Portable shell tests (Ubuntu)"
      ]
    },
    "enforce_admins": true,
    "required_pull_request_reviews": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews": false,
      "require_code_owner_reviews": false
    },
    "restrictions": null,
    "allow_force_pushes": false,
    "allow_deletions": false,
    "required_conversation_resolution": false
  }'
```

## Rollback

If a rule blocks legitimate work, update the rule through the same authenticated channel. Never force-push or delete `main` to work around it.
