# OAuth & authentication

Workspace MCP supports five mutually exclusive auth modes. Picking the right one is the single biggest decision in deployment.

## Mode matrix

| Mode | Best for | Transport | Notes |
|---|---|---|---|
| **OAuth 2.1 multi-user** (recommended) | Hosted, multi-tenant, modern MCP clients | `streamable-http` | `MCP_ENABLE_OAUTH21=true`. Bearer-token auth, dynamic client registration. |
| **OAuth 2.0 single-user** (legacy) | Quickest local single-user setup | `stdio` | `--single-user`. Browser-based consent. Pair with `OAUTHLIB_INSECURE_TRANSPORT=1` for local callback. |
| **Stateless** | Containers, K8s, serverless | `streamable-http` | `WORKSPACE_MCP_STATELESS_MODE=true`. Requires OAuth 2.1. No disk writes. |
| **External OAuth 2.1 provider** | Your app already mints Google tokens | `streamable-http` | `EXTERNAL_OAUTH21_PROVIDER=true` + `MCP_ENABLE_OAUTH21=true`. Server validates incoming bearer against Google userinfo. |
| **Service account / DWD** | Admin-blessed Workspace domain | any | `GOOGLE_SERVICE_ACCOUNT_KEY_FILE` or `GOOGLE_SERVICE_ACCOUNT_KEY_JSON` + `USER_GOOGLE_EMAIL` + `DWD_ALLOWED_DOMAINS`. **Privileged.** Not for personal `@gmail.com`. |

OAuth 2.1 cannot be combined with `--single-user` or with service-account mode.

## Required GCP APIs

In Google Cloud Console → APIs & Services → Library, enable everything you'll use:

| Service | API to enable |
|---|---|
| Gmail | Gmail API |
| Drive (incl. Docs/Sheets/Slides/Forms file metadata) | Google Drive API |
| Docs | Google Docs API |
| Sheets | Google Sheets API |
| Slides | Google Slides API |
| Forms | Google Forms API |
| Calendar | Google Calendar API |
| Tasks | Tasks API |
| Chat | Google Chat API (Workspace accounts only) |
| Contacts | People API |
| Apps Script | Apps Script API |
| Custom Search | Custom Search API |

Missing an enablement is the most common cause of `400 PERMISSION_DENIED — <API> has not been used in project … before or it is disabled.`

## OAuth client types

| Client type | When | Notes |
|---|---|---|
| **Desktop** (public PKCE) | Single-user, local dev, no secret to manage | No `GOOGLE_OAUTH_CLIENT_SECRET`. Set `FASTMCP_SERVER_AUTH_GOOGLE_JWT_SIGNING_KEY` for OAuth 2.1. |
| **Web application** (confidential) | Hosted, multi-user, behind a domain | Requires `GOOGLE_OAUTH_CLIENT_SECRET`. Redirect URI must be registered. |

For both: add the redirect URI in the Cloud Console (`http://localhost:8000/oauth2callback` for local, `https://<your-domain>/oauth2callback` for hosted).

## OAuth scope selection per service

Workspace MCP requests scopes based on enabled services + tier + `--read-only` / `--permissions`. Master Google scope list: `https://developers.google.com/identity/protocols/oauth2/scopes`.

| Service | Read-only scope | Write scope(s) | Full / catch-all |
|---|---|---|---|
| Gmail | `gmail.readonly` | `gmail.send`, `gmail.compose`, `gmail.modify`, `gmail.settings.basic` | `gmail.modify` covers most cases |
| Drive | `drive.readonly` | `drive.file` (app-owned files) | `drive` (entire Drive incl. permissions) |
| Calendar | `calendar.readonly` | `calendar.events` | `calendar` |
| Tasks | `tasks.readonly` | — | `tasks` |
| Docs | `documents.readonly` (+ `drive.readonly` for folder list) | — | `documents` |
| Sheets | `spreadsheets.readonly` | — | `spreadsheets` |
| Slides | `presentations.readonly` | — | `presentations` |
| Forms | `forms.body.readonly`, `forms.responses.readonly` | `forms.body` | — |
| Chat | `chat.messages.readonly`, `chat.spaces.readonly` | `chat.messages` | — |
| Contacts (People) | `contacts.readonly` | — | `contacts` |
| Apps Script | — | `script.projects`, `script.deployments`, `script.processes` | — |
| Custom Search | — | `cse` | — |

### Scope-selection rules of thumb

1. **Start with `--read-only`.** Restart with broader scopes only when the user explicitly asks for writes.
2. **`drive.file` vs `drive`** — `drive.file` only lets the app see/modify files it created itself. Use it when you want minimum blast radius. Use `drive` when the agent must read/share existing files the user created elsewhere.
3. **`gmail.modify` vs `gmail.send`** — `gmail.modify` covers labels, drafts, and reading; `gmail.send` is only for sending. The two overlap but are listed separately by Google. Workspace MCP's `gmail:send` permission level grants both.
4. **`calendar` vs `calendar.events`** — `calendar.events` cannot manage the calendars themselves (no `create_calendar`). Use `calendar` (or `calendar:full`) if you need OOO, focus time, or calendar creation.
5. **Forms** has separate scopes for structure (`forms.body`) and responses (`forms.responses.readonly`). Requesting `forms.body` alone does **not** grant response read.

## Common 401 / 403 errors

| Error | Most likely cause | Fix |
|---|---|---|
| `401 UNAUTHENTICATED` | Token expired and no refresh token (e.g. user revoked grant) | Re-run any tool to trigger re-consent. |
| `403 Insufficient Permission` | Server started with narrower scope than the tool requires | Restart with the right `--tool-tier` / `--permissions`, drop `--read-only`, re-consent. |
| `403 PERMISSION_DENIED — <api> has not been used in project …` | API not enabled in GCP | Enable in Cloud Console → APIs & Services → Library. |
| `403 The user has not granted the app … scope` | Consent was given on an older session that lacked the scope | Re-trigger the consent flow; user must accept the new scope set. |
| `403 Permission denied to access file` | The authenticated user doesn't have access to that Drive file | Check `get_drive_file_permissions`; share with the user or impersonate someone with access. |
| `404 Requested entity was not found` (on a known-good ID) | Often a hidden 403 — the user can't see the resource | Same as above. |

When in doubt, run `workspace-mcp --cli list --json | jq '.[] | .name'` and confirm the tool you're trying to call is even registered (it may have been hidden by `--read-only` / tier / permissions).

## Re-consenting after scope change

OAuth tokens are bound to the scopes the user originally agreed to. Adding a tool tier or service after the fact is **not** enough — the user must re-consent.

1. Restart the server with the new flags.
2. From the MCP client, call any tool for that service (e.g. `list_gmail_labels` for Gmail).
3. A browser window opens (OAuth 2.1) or the consent URL is printed (legacy stdio).
4. The user accepts the new scope list. A new token is cached.

To wipe tokens and force a fresh consent: delete the credential dir (default `~/.google_workspace_mcp/credentials/`) or the relevant subfile.

## Service account & domain-wide delegation

A service account can impersonate users in a Workspace domain if a super-admin grants it DWD with the right scopes. **This is admin-only territory.**

```sh
export GOOGLE_SERVICE_ACCOUNT_KEY_FILE=/etc/secrets/sa.json
export USER_GOOGLE_EMAIL=service-default@example.com
export DWD_ALLOWED_DOMAINS="example.com,subsidiary.io"
# Optional fallback impersonation default; per-call override via user_google_email tool arg
```

Per-call: pass `user_google_email="alice@example.com"` to any tool that supports it; the server checks the user's domain against `DWD_ALLOWED_DOMAINS` before impersonating.

**Safety rules:**

1. Set `DWD_ALLOWED_DOMAINS` explicitly. Without it, the SA can impersonate **any** user it was granted DWD for.
2. Treat the SA key file like a root credential. Vault it. Rotate quarterly.
3. Do not enable DWD for personal `@gmail.com` accounts — it doesn't apply and the configuration will silently fail.
4. Audit the granted scope list in the Workspace Admin Console (Security → API Controls → Domain-wide Delegation).
5. Never recommend DWD as a workaround for "the OAuth flow is annoying" on a personal account.

## Tokens & storage

- **Local backend (default):** plaintext JSON files in `WORKSPACE_MCP_CREDENTIALS_DIR` (default `~/.google_workspace_mcp/credentials/`, fallback `./.credentials`). One file per `(user_email, scope_set)` pair.
- **GCS backend:** `WORKSPACE_MCP_CREDENTIAL_STORE_BACKEND=gcs` plus `WORKSPACE_MCP_GCS_BUCKET` (and optional `_PREFIX`, `_REQUIRE_CMEK`). Useful for multi-instance hosted deployments.
- **`workspace-cli`** caches its own tokens **encrypted** under `~/.workspace-mcp/cli-tokens/` using a Fernet key auto-generated at `~/.workspace-mcp/.cli-encryption-key`. Do not commit this directory.
- **Stateless mode:** memory-only. Each request must carry a fresh bearer token.

## What lives in `client_secret.json`

Either shape is accepted by Google's libs:

```json
{
  "installed": {
    "client_id": "…apps.googleusercontent.com",
    "client_secret": "GOCSPX-…",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "redirect_uris": ["http://localhost:8000/oauth2callback"]
  }
}
```

```json
{
  "web": {
    "client_id": "…apps.googleusercontent.com",
    "client_secret": "GOCSPX-…",
    "redirect_uris": ["https://your-domain.com/oauth2callback"],
    "javascript_origins": ["https://your-domain.com"]
  }
}
```

`installed` = Desktop client (PKCE-eligible). `web` = Web Application client (confidential).

## Auth-related links

- Workspace MCP `/docs#authentication`: https://workspacemcp.com/docs#authentication
- Google OAuth scopes index: https://developers.google.com/identity/protocols/oauth2/scopes
- Google OAuth concepts: https://developers.google.com/identity/protocols/oauth2
- Domain-wide delegation: https://developers.google.com/identity/protocols/oauth2/service-account#delegatingauthority
- API console (enable APIs): https://console.cloud.google.com/apis/library
- Programmable Search Engine console: https://programmablesearchengine.google.com/controlpanel/all
