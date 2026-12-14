#!/usr/bin/env sh
# detect.sh — summarize Workspace MCP / Google Workspace presence for the agent.
#
# Prints (each line independent):
#   - workspace-mcp / workspace-cli / uvx availability
#   - client_secret*.json files in project root
#   - ~/.workspace-mcp/ and ~/.google_workspace_mcp/ artifacts
#   - MCP client configs that mention workspace-mcp
#   - Env var NAMES (never values) that look related
#   - Custom Search engine env var names
#   - GCP project hints
#   - Source-checkout signs (`gappsscript/`, `gdrive/`, ... in cwd)
#
# Never prints secret values.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# --- Workspace MCP binaries / runtimes ---------------------------------------

if command -v workspace-mcp >/dev/null 2>&1; then
  WMCP_VER=$(workspace-mcp --version 2>/dev/null | head -n1 || echo "unknown")
  echo "workspace-mcp: $WMCP_VER ($(command -v workspace-mcp))"
else
  echo "workspace-mcp: not on PATH"
fi

if command -v workspace-cli >/dev/null 2>&1; then
  WCLI_VER=$(workspace-cli --version 2>/dev/null | head -n1 || echo "unknown")
  echo "workspace-cli: $WCLI_VER ($(command -v workspace-cli))"
fi

if command -v uvx >/dev/null 2>&1; then
  UV_VER=$(uvx --version 2>/dev/null | head -n1 || echo "unknown")
  echo "uvx: $UV_VER ($(command -v uvx))"
else
  echo "uvx: not installed (install: https://docs.astral.sh/uv/)"
fi

# --- Python availability (Workspace MCP needs 3.10+) -------------------------

if command -v python3 >/dev/null 2>&1; then
  PY_VER=$(python3 --version 2>/dev/null | head -n1 || echo "unknown")
  echo "python: $PY_VER"
fi

# --- OAuth credential files in project root ----------------------------------

CS_FILES=""
for f in client_secret*.json client_secrets*.json oauth_client_secret.json; do
  [ -f "$f" ] && CS_FILES="$CS_FILES $f"
done
if [ -n "$CS_FILES" ]; then
  echo "oauth client files:$CS_FILES (in project root)"
else
  echo "oauth client files: none in project root (env vars or GOOGLE_CLIENT_SECRET_PATH may be used)"
fi

# --- ~/.workspace-mcp/ artifacts (default location) --------------------------

WMCP_DIR="$HOME/.workspace-mcp"
if [ -d "$WMCP_DIR" ]; then
  ART=""
  [ -d "$WMCP_DIR/attachments" ] && ART="$ART attachments/"
  [ -d "$WMCP_DIR/cli-tokens" ] && ART="$ART cli-tokens/"
  [ -f "$WMCP_DIR/.cli-encryption-key" ] && ART="$ART .cli-encryption-key"
  # shellcheck disable=SC2088 # `~` here is a printed label, not a path
  echo "~/.workspace-mcp/: present$ART"
fi

# --- ~/.google_workspace_mcp/ credentials (default token store) --------------

CRED_DIR="$HOME/.google_workspace_mcp/credentials"
if [ -d "$CRED_DIR" ]; then
  CRED_COUNT=$(find "$CRED_DIR" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
  # shellcheck disable=SC2088 # `~` here is a printed label, not a path
  echo "~/.google_workspace_mcp/credentials/: present ($CRED_COUNT cached token file(s))"
fi

LOG_DIR="$HOME/.google_workspace_mcp/logs"
if [ -d "$LOG_DIR" ]; then
  # shellcheck disable=SC2088 # `~` here is a printed label, not a path
  echo "~/.google_workspace_mcp/logs/: present"
fi

# --- MCP client configs that mention workspace-mcp ---------------------------

MCP_FOUND=""
for f in .mcp.json .cursor/mcp.json .claude/mcp.json .vscode/mcp.json \
         .opencode/mcp.json claude_desktop_config.json \
         "$HOME/.config/opencode/opencode.json" \
         "$HOME/.config/opencode/opencode.jsonc" \
         "$HOME/.config/opencode/mcp.json" \
         "$HOME/Library/Application Support/Claude/claude_desktop_config.json" \
         "$HOME/.cursor/mcp.json" \
         "$HOME/.claude/mcp.json"; do
  if [ -f "$f" ] && grep -qE 'workspace-mcp|workspacemcp|google_workspace_mcp' "$f" 2>/dev/null; then
    echo "mcp config: workspace-mcp configured in $f"
    MCP_FOUND=1
  fi
done
[ -z "$MCP_FOUND" ] && echo "mcp config: no workspace-mcp entry found in common locations"

# --- Env var NAMES from common dotfiles --------------------------------------

DOT_FILES=""
for f in .env .env.local .env.development .env.production .env.test .env.oauth21; do
  [ -f "$f" ] && DOT_FILES="$DOT_FILES $f"
done

if [ -n "$DOT_FILES" ]; then
  for f in $DOT_FILES; do
    NAMES=$(grep -Eo '^[A-Z_][A-Z0-9_]*' "$f" 2>/dev/null \
      | grep -E '^(GOOGLE_OAUTH_|GOOGLE_CLIENT_SECRET_PATH|GOOGLE_SERVICE_ACCOUNT_|MCP_ENABLE_OAUTH21|EXTERNAL_OAUTH21_PROVIDER|WORKSPACE_MCP_|WORKSPACE_EXTERNAL_URL|WORKSPACE_ATTACHMENT_DIR|ALLOWED_FILE_DIRS|USER_GOOGLE_EMAIL|DWD_ALLOWED_DOMAINS|GOOGLE_PSE_|FASTMCP_SERVER_AUTH_|OAUTHLIB_INSECURE_TRANSPORT|OAUTH_CUSTOM_REDIRECT_URIS|OAUTH_ALLOWED_ORIGINS|GOOGLE_OAUTH_REDIRECT_URI)$' \
      | sort -u | tr '\n' ' ' || true)
    if [ -n "$NAMES" ]; then
      echo "env ($f) workspace-related names: $NAMES"
    fi
  done
fi

# --- Process env (current shell) --------------------------------------------

# Show only names that are set, never values.
SHELL_NAMES=""
for n in GOOGLE_OAUTH_CLIENT_ID GOOGLE_OAUTH_CLIENT_SECRET GOOGLE_CLIENT_SECRET_PATH \
         MCP_ENABLE_OAUTH21 EXTERNAL_OAUTH21_PROVIDER \
         WORKSPACE_MCP_STATELESS_MODE WORKSPACE_MCP_TOOL_TIER WORKSPACE_MCP_TOOLS \
         WORKSPACE_MCP_READ_ONLY WORKSPACE_MCP_PERMISSIONS WORKSPACE_MCP_PORT \
         WORKSPACE_EXTERNAL_URL WORKSPACE_ATTACHMENT_DIR \
         USER_GOOGLE_EMAIL DWD_ALLOWED_DOMAINS \
         GOOGLE_PSE_API_KEY GOOGLE_PSE_ENGINE_ID \
         GOOGLE_SERVICE_ACCOUNT_KEY_FILE GOOGLE_SERVICE_ACCOUNT_KEY_JSON \
         FASTMCP_SERVER_AUTH_GOOGLE_JWT_SIGNING_KEY \
         OAUTHLIB_INSECURE_TRANSPORT; do
  eval "VAL=\${$n:-}"
  [ -n "$VAL" ] && SHELL_NAMES="$SHELL_NAMES $n"
done
[ -n "$SHELL_NAMES" ] && echo "shell env names set:$SHELL_NAMES"

# --- Source-checkout hints ---------------------------------------------------

CHECK_HINT=""
for d in gappsscript gcalendar gchat gcontacts gdocs gdrive gforms gmail gsearch gsheets gslides gtasks; do
  [ -d "$d" ] && CHECK_HINT=1
done
[ -n "$CHECK_HINT" ] && echo "source checkout: looks like a google_workspace_mcp source clone (cwd contains gXxxx/ dirs)"

# --- GCP project hints (gcloud, if installed) --------------------------------

if command -v gcloud >/dev/null 2>&1; then
  PROJ=$(gcloud config get-value project 2>/dev/null | grep -v '^Your active configuration' || true)
  [ -n "$PROJ" ] && echo "gcloud project: $PROJ"
fi

# --- Runtime probe (last-resort confirmation) --------------------------------

if command -v curl >/dev/null 2>&1; then
  PROBE=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:8000/.well-known/oauth-protected-resource" 2>/dev/null || echo "000")
  if [ "$PROBE" = "200" ]; then
    echo "runtime: workspace-mcp appears to be running on http://localhost:8000 (OAuth 2.1 mode)"
  fi
fi

# --- Quick summary -----------------------------------------------------------

# If we found nothing relevant, say so loudly.
HAVE_ANY=""
[ -n "$CS_FILES" ] && HAVE_ANY=1
[ -n "$MCP_FOUND" ] && HAVE_ANY=1
[ -n "$SHELL_NAMES" ] && HAVE_ANY=1
[ -d "$WMCP_DIR" ] && HAVE_ANY=1
[ -d "$CRED_DIR" ] && HAVE_ANY=1
command -v workspace-mcp >/dev/null 2>&1 && HAVE_ANY=1

if [ -z "$HAVE_ANY" ]; then
  echo "summary: no workspace-mcp installation or configuration detected."
  echo "  - install: uvx workspace-mcp --transport streamable-http"
  echo "  - or follow references/install.md in this skill"
fi
