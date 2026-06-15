# Installing Workspace MCP

The Workspace MCP server (`workspacemcp.com`, open source MIT) connects an MCP client to one or more Google Workspace accounts. **Treat it as privileged**: it can send mail, modify documents, share files, and execute Apps Script. Always start with `--read-only` until the user explicitly needs writes, and use the minimum tool tier and scope set the task requires.

## Decision tree — which install path?

1. **Local development (single user, OpenCode/Claude Code/VS Code on your laptop)** → `uvx workspace-mcp` with the Desktop OAuth client flow. Easiest.
2. **Team / multi-user / hosted** → OAuth 2.1 multi-user (`MCP_ENABLE_OAUTH21=true`) behind a reverse proxy with `WORKSPACE_EXTERNAL_URL` set.
3. **Container / CI / serverless** → stateless mode (`WORKSPACE_MCP_STATELESS_MODE=true`) with OAuth 2.1; or external-provider mode if your platform already mints Google access tokens.
4. **Workspace organization with admin powers** → service account + domain-wide delegation, allowlisted via `DWD_ALLOWED_DOMAINS`. **Use only with admin approval.** Not for personal `@gmail.com` accounts.
5. **You don't want to host it** → Workspace MCP Cloud (`https://workspacemcp.com/workspace-mcp-cloud`) — paid managed by the maintainer; you get a `https://<sub>.workspacemcp.com/mcp` URL.

If the user is on Claude Desktop, the "custom connector" flow is now preferred over the older `.mcpb` bundle. See `https://workspacemcp.com/guides/claude-connectors`.

## Step 1 — Create an OAuth client in Google Cloud

One-time, per project:

1. Open Google Cloud Console → APIs & Services → Credentials.
2. **Configure the OAuth consent screen** (External for personal accounts, Internal for Workspace-only). Add your email as a test user while the app is in testing.
3. Click **Create Credentials → OAuth client ID**.
   - For local single-user setups: **Desktop app** (public PKCE, no client secret needed for OAuth 2.1).
   - For hosted / multi-user: **Web application**. Add redirect URI `http://localhost:8000/oauth2callback` (or your `WORKSPACE_EXTERNAL_URL + /oauth2callback`).
4. Download `client_secret.json` (or copy the Client ID and Secret).
5. **Enable the APIs you need**: Gmail, Google Drive, Google Docs, Google Sheets, Google Slides, Google Forms, Google Calendar, Google Tasks, Google Chat, People (Contacts), Apps Script, Custom Search (each is a separate Enable button in the APIs & Services library).

Scope guidance per service is in `auth.md`.

## Step 2 — Configure credentials

Two interchangeable options:

```sh
# Option A — env vars (preferred for CI / shell)
export GOOGLE_OAUTH_CLIENT_ID="123-abc.apps.googleusercontent.com"
export GOOGLE_OAUTH_CLIENT_SECRET="GOCSPX-…"   # omit for public PKCE
export OAUTHLIB_INSECURE_TRANSPORT=1           # local HTTP callback only

# Option B — file in project root
# Drop client_secret.json next to where you run the server. Or:
export GOOGLE_CLIENT_SECRET_PATH=/path/to/client_secret.json
```

`OAUTHLIB_INSECURE_TRANSPORT=1` is **only** for `http://localhost` callbacks during development. Never set it in production.

## Step 3 — Start the server

```sh
# Recommended: OAuth 2.1 multi-user, HTTP transport
export MCP_ENABLE_OAUTH21=true
uvx workspace-mcp --transport streamable-http --tool-tier core --read-only

# Simplest single-user (legacy OAuth 2.0, stdio)
uvx workspace-mcp --tool-tier core
```

Useful flags (full list in `workspace-mcp.md`):

| Flag | Purpose |
|---|---|
| `--transport streamable-http` | HTTP transport (required for OAuth 2.1, Claude Connectors). |
| `--tool-tier core\|extended\|complete` | Cumulative tool set; `core` is lightest. |
| `--read-only` | Request `*.readonly` scopes; hide write tools. |
| `--permissions gmail:send drive:full calendar:readonly` | Per-service control. Mutually exclusive with `--tools`. |
| `--tools gmail drive calendar` | Whitelist services. Mutually exclusive with `--permissions`. |
| `--single-user` | Legacy single-user OAuth 2.0. Mutually exclusive with OAuth 2.1. |
| `--cli list --json` | Print tool catalog as JSON (no server). |

Per-service permission levels (`--permissions <svc>:<level>`):

- **Gmail**: `readonly`, `organize`, `drafts`, `send`, `full` (cumulative).
- **Tasks**: `readonly`, `manage`, `full` (`manage` denies `delete` and `clear_completed`).
- **All others**: `readonly`, `full`.

## Step 4 — Connect an MCP client

### OpenCode

Add to `~/.config/opencode/opencode.jsonc` (or project-local `.opencode/mcp.json`):

```jsonc
{
  "mcp": {
    "workspace": {
      "type": "remote",
      "url": "http://localhost:8000/mcp"
    }
  }
}
```

For stdio (legacy):

```jsonc
{
  "mcp": {
    "workspace": {
      "type": "local",
      "command": ["uvx", "workspace-mcp", "--tool-tier", "core"]
    }
  }
}
```

### Claude Code

```sh
claude mcp add --transport http workspace http://localhost:8000/mcp
claude /mcp   # OAuth-authorize the connector
```

### VS Code

```jsonc
// .vscode/mcp.json
{
  "servers": {
    "workspace": { "type": "http", "url": "http://localhost:8000/mcp" }
  }
}
```

### Claude Desktop

Settings → Connectors → **Add custom connector** → `http://localhost:8000/mcp` (or the managed `https://<sub>.workspacemcp.com/mcp` URL). Sign in with Google when prompted.

### Cursor

```jsonc
// .cursor/mcp.json
{
  "mcpServers": {
    "workspace": { "url": "http://localhost:8000/mcp" }
  }
}
```

## Step 5 — Verify

```sh
# List available tools (no server needed)
uvx workspace-mcp --cli list --json | jq '.[].name'

# Direct invocation
uvx workspace-mcp --cli search_gmail_messages --args '{"query":"is:unread","page_size":5}'

# From inside the MCP client
# OpenCode/Claude/Cursor: ask the agent to "list my Gmail labels" — it should call list_gmail_labels.
```

If the first call triggers a browser consent flow, that's expected. Tokens cache to `~/.google_workspace_mcp/credentials/` (or `WORKSPACE_MCP_CREDENTIALS_DIR`).

## Docker

```sh
docker build -t workspace-mcp https://github.com/taylorwilsdon/google_workspace_mcp.git
docker run --rm -p 8000:8000 \
  -e GOOGLE_OAUTH_CLIENT_ID=… -e GOOGLE_OAUTH_CLIENT_SECRET=… \
  -e MCP_ENABLE_OAUTH21=true -e WORKSPACE_MCP_STATELESS_MODE=true \
  -e WORKSPACE_EXTERNAL_URL=https://your-domain.com \
  workspace-mcp --transport streamable-http
```

For Kubernetes there's a Helm chart in the upstream repo at `helm-chart/workspace-mcp/`.

## Common install errors

- **`redirect_uri_mismatch` in the browser** → The redirect URI in the Google Cloud Console OAuth client doesn't match what the server constructed. For local: add `http://localhost:8000/oauth2callback`. For hosted: add `https://<your-domain>/oauth2callback`.
- **`Insecure transport` error** → Set `OAUTHLIB_INSECURE_TRANSPORT=1` (local dev only).
- **`Tool not found` from MCP client** → Either the tier (`--tool-tier`) excludes it, or `--read-only` hides it, or it's a README-listed tool that hasn't shipped to your installed version. Run `--cli list --json` to confirm.
- **`This app isn't verified` warning** → Your OAuth consent screen is in testing. Click "Advanced → Go to <app> (unsafe)" while developing; submit for verification before production.
- **`403 Insufficient Permission`** → The granted scopes don't cover what the tool needs. Restart with `--permissions <svc>:<level>` higher or remove `--read-only`, then re-consent.

## Upgrading

```sh
uvx workspace-mcp@latest --cli list --json   # forces fresh install of latest
# Or pin: uvx workspace-mcp==1.21.2 ...
```

Check `https://github.com/taylorwilsdon/google_workspace_mcp/releases` for changelog. The marketing site (`workspacemcp.com`) sometimes lags the latest release by a version — the repo is ground truth.
