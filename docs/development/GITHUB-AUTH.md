# GitHub Authentication for Agent Automation

Dotforge uses a local token file for GitHub API operations that require authentication (PR creation, PR merge, branch protection). The token is never stored in the repository.

## Create the token

1. GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens → **Generate new token**
2. Token name: `dotforge-agent`
3. Resource owner: `TakumiOnTheMoon`
4. Repository access: **Only select repositories** → `TakumiOnTheMoon/dotforge`
5. Permissions:
   - `Administration`: Read and write
   - `Pull requests`: Read and write
   - `Contents`: Read and write
   - `Actions`: Read-only
   - `Metadata`: Read-only
6. Expiration: 90 days or shorter; rotate when expired.
7. Copy the token once.

## Store locally

```sh
mkdir -p "$HOME/.config"
cp config/templates/github.env.example "$HOME/.config/github.env"
chmod 600 "$HOME/.config/github.env"
```

Edit the local file and replace the placeholder:

```text
GH_TOKEN=<YOUR_TOKEN>
```

Never commit this file. Never paste the token into chat, Issues, PRs or logs.

## Use the helper

```sh
./scripts/github-api.sh GET /repos/TakumiOnTheMoon/dotforge/branches/main/protection
```

The helper reads `GH_TOKEN` from the environment first, then from the local config file. It never prints the token.

## Rotation

If a token is exposed anywhere, revoke it immediately in GitHub and create a replacement. Update only the local `github.env` file.
