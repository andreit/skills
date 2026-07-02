# Authentication

GitHub authentication has three surfaces to keep straight:

1. **The MCP server** (OAuth handled by the MCP host, or a PAT in the `Authorization` header).
2. **The `gh` CLI** (OAuth via `gh auth login`, or a PAT via `--with-token` / env var).
3. **`git` itself** (HTTPS + credential helper populated by `gh auth setup-git`, or SSH).

Getting these wrong is the top cause of "401 Bad credentials" / "403 Resource not accessible" errors. Match the auth model to the tool, use the minimum scope, and rotate on suspicion.

## Personal Access Token (PAT) types

### Classic PATs

- Have scopes like `repo`, `public_repo`, `read:org`, `admin:org`, `workflow`, `read:packages`, `write:packages`, `security_events`, `gist`, `notifications`.
- Grant access to **every repo** the user can see (no repo allow-listing).
- Recommended only when fine-grained can't do the job (some org-admin surfaces, some Enterprise-only APIs).

### Fine-grained PATs (preferred)

- Scoped to specific repos or all repos the user owns.
- Permissions are **per-resource** (Contents: Read, Pull requests: Read+Write, Actions: Read, Secrets: Write, Dependabot alerts: Read, …) and mapped to REST endpoints.
- Support org policies (require approval, expiry ≤90 days, etc.).
- Expiry is mandatory (default 90 days). Set a calendar reminder to rotate.

Create at: `https://github.com/settings/tokens?type=beta` (fine-grained) or `https://github.com/settings/tokens/new` (classic).

## Scope matrix (most-used operations)

| Operation | Classic scope | Fine-grained permission |
|---|---|---|
| Read public repo metadata | `public_repo` (or none) | Metadata: Read |
| Read private repo contents | `repo` | Contents: Read |
| Write to a repo (files, branches) | `repo` | Contents: Read+Write |
| Create/comment on issues | `repo` (public_repo for public) | Issues: Read+Write |
| Create/comment/merge PRs | `repo` | Pull requests: Read+Write |
| Dispatch a workflow (`workflow_dispatch`) | `workflow` | Actions: Read+Write |
| Read workflow runs / job logs | `repo` (or `public_repo`) | Actions: Read |
| Read Dependabot alerts | `security_events` | Dependabot alerts: Read |
| Read code scanning alerts | `security_events` | Code scanning alerts: Read |
| Read secret scanning alerts | `security_events` (repo admin) | Secret scanning alerts: Read |
| Read/write repo secrets (Actions) | `repo` (repo admin) | Secrets: Read+Write |
| Read/write repo variables | `repo` (repo admin) | Variables: Read+Write |
| Read org membership | `read:org` | Members: Read |
| Admin an org | `admin:org` | Members / Team / Admin: Read+Write |
| Read/write gists | `gist` | Gists: Read+Write |
| Read notifications | `notifications` | Notifications: Read |
| Read + write packages | `read:packages` / `write:packages` | Packages: Read+Write |

Rule of thumb: `public_repo` before `repo`; `read:*` before `admin:*`; `workflow` only when triggering `workflow_dispatch`.

## `gh auth`

```sh
# Interactive OAuth (default): browser flow, stored in the OS keychain
gh auth login
gh auth login --hostname github.example.com          # GHES
gh auth login --scopes "repo,workflow,read:org"      # override default scopes
gh auth login --web --clipboard                       # web+device with clipboard

# PAT via stdin (headless / scripted)
gh auth login --with-token < token.txt

# Status
gh auth status                                        # all hosts
gh auth status --hostname github.com --show-token     # print token (careful)
gh auth status --json hosts                           # machine-readable

# Add scopes to the current session (re-consents in the browser)
gh auth refresh -s project,workflow,read:org

# Multi-account per host
gh auth switch                                        # menu
gh auth switch --hostname github.com --user alice

# Print the token (useful for MCP Bearer header)
gh auth token
gh auth token --hostname github.example.com --user alice

# Log out
gh auth logout
gh auth logout --hostname github.example.com --user alice

# Configure git's credential helper to use gh's token
gh auth setup-git
gh auth setup-git --hostname github.example.com
```

**Token storage** by platform:
- macOS: Keychain.
- Windows: Credential Manager.
- Linux: libsecret when available, plaintext fallback otherwise.
- `--insecure-storage` on login forces plaintext (rare; only for niche CI cases).

## Env-var auth (headless / CI / agents)

Precedence:

1. `GH_TOKEN` (highest — always wins).
2. `GITHUB_TOKEN`.
3. Stored keyring credentials from `gh auth login`.

For GHES:
- `GH_ENTERPRISE_TOKEN` or `GITHUB_ENTERPRISE_TOKEN`.

Idioms:

```sh
# CI (GitHub Actions): use the auto-injected GITHUB_TOKEN
- run: gh issue list --search "milestone:v1.5.0"
  env:
    GH_TOKEN: ${{ github.token }}

# Local agent: pull the token from a secrets manager into env before running
export GH_TOKEN="$(secrets get github/agent-token)"
gh api /user
```

Never persist tokens to `~/.bashrc` / `~/.zshrc` / `.env` committed to source. Use a secrets manager or the OS keychain.

## MCP auth

### Remote (`https://api.githubcopilot.com/mcp/`)

- **OAuth** (preferred): the MCP host (VS Code, OpenCode, Claude Desktop, etc.) opens a browser flow on first use. Token is per-user and revocable in Dashboard → User settings → Applications → Authorized OAuth Apps.
- **PAT in header**: `Authorization: Bearer <PAT>`. Preferred for autonomous agents that can't open a browser. Use a fine-grained PAT scoped to the specific repos/orgs the agent needs.

### Local Docker

- **OAuth**: browser flow; needs `-p 127.0.0.1:8085:8085 -e GITHUB_OAUTH_CALLBACK_PORT=8085` published so the container can receive the callback.
- **PAT**: `-e GITHUB_PERSONAL_ACCESS_TOKEN` (takes precedence over OAuth). Use for GHES, CI, and headless setups.

### Native binary

If you build from source (`go build ./cmd/github-mcp-server`), OAuth uses a randomly-chosen loopback port (no `-p` needed). PAT via `GITHUB_PERSONAL_ACCESS_TOKEN` env var still works.

## GHES specifics

- MCP: local Docker only; set `GITHUB_HOST=https://github.example.com`. The `https://` prefix is required — the server defaults to `http://` otherwise.
- gh: `--hostname github.example.com` on `login`, or `GH_HOST=github.example.com` per command, or `GH_ENTERPRISE_TOKEN` for env-based auth.
- git: `gh auth setup-git --hostname github.example.com` writes credential helper entries.
- OAuth on GHES requires bringing your own OAuth App or GitHub App (the default embedded credentials in the MCP image only work on github.com). See `docs/oauth-login.md` in the MCP repo.

## GHEC data residency (`*.ghe.com`)

- MCP remote: `https://copilot-api.<subdomain>.ghe.com/mcp`.
- MCP local: `GITHUB_HOST=https://<subdomain>.ghe.com`.
- gh: `--hostname <subdomain>.ghe.com`.

## Multi-account safety

`gh` supports multiple accounts per host. Common pitfalls:

- After `gh auth switch`, verify with `gh auth status` before running writes. `gh api /user --jq .login` confirms who you are for the next call.
- `git` credential helper only stores one credential per host — if you switch gh accounts, `gh auth setup-git` re-runs the write, but `git push` may still surprise you if a `.netrc` or another credential helper is in play.

## Rotation and revocation

- **PATs**: revoke at `https://github.com/settings/tokens` (personal) or via `gh api -X DELETE /authorizations/<id>` (classic).
- **OAuth sessions**: revoke at `https://github.com/settings/applications` (personal) or Org owner → Applications.
- **On suspicion of leak**: revoke first, then rotate. Search recent activity in `https://github.com/settings/security-log` and org-level `/audit-log`.
- **Push protection** (secret scanning) helps prevent future leaks — enable in repo settings.

## Common failure modes

| Symptom | Likely cause | Fix |
|---|---|---|
| `401 Bad credentials` | Wrong or expired PAT; wrong `Authorization` header format | Rotate PAT; ensure `Bearer <token>` (not `token <token>`) for MCP; `Basic` for old REST if that's what you meant |
| `403 Resource not accessible by personal access token` | Fine-grained PAT missing a permission | Add the specific permission (Actions: Read, Secrets: Write, etc.) |
| `403 Resource not accessible by integration` | GitHub Actions `GITHUB_TOKEN` scope too narrow | Grant in `permissions:` block of the workflow YAML |
| `Must have admin rights` | Repo-admin-only operation attempted by non-admin | Do not `--admin` around it; ask user to grant access or perform themselves |
| gh calls succeed but MCP calls 401 | MCP OAuth session expired independently of gh | Re-consent in the MCP host, or supply PAT in header |
| gh works locally but not in CI | Missing `GH_TOKEN`; the auto-injected `GITHUB_TOKEN` isn't picked up | Explicitly set `env: GH_TOKEN: ${{ github.token }}` in the job |
| `gh auth login` picks the wrong host | Env `GH_HOST` set to GHES | `unset GH_HOST` or pass `--hostname github.com` |
