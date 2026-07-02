#!/usr/bin/env sh
# detect.sh — summarize a project's GitHub context for an agent.
# Prints: gh CLI presence + auth hostnames (no tokens), current remote and
# resolved owner/repo, current branch, associated PR if any, MCP configuration
# in common locations, installed gh extensions, and env-var key *names*
# mentioning GitHub tokens. Exits 0 even if not a GitHub-linked repo.
#
# Never prints secret values — only key names.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# gh CLI presence + version
if command -v gh >/dev/null 2>&1; then
  GH_VER=$(gh --version 2>/dev/null | head -n1 || echo "unknown")
  echo "gh cli: $GH_VER"
  # Auth status — hostnames only, never the token itself
  if gh auth status >/dev/null 2>&1; then
    HOSTS=$(gh auth status 2>&1 | grep -Eo 'Logged in to [^ ]+' | sed 's/Logged in to //' | tr '\n' ' ' | sed 's/ $//' || true)
    if [ -n "$HOSTS" ]; then
      echo "gh auth: logged in to: $HOSTS"
    else
      echo "gh auth: authenticated (host details unavailable)"
    fi
  else
    echo "gh auth: not authenticated (run 'gh auth login')"
  fi
else
  echo "gh cli: not installed (install: https://cli.github.com/)"
fi

# Current git remote → owner/repo
if [ -d .git ] || git rev-parse --git-dir >/dev/null 2>&1; then
  BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
  echo "git branch: $BRANCH"
  REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")
  if [ -n "$REMOTE_URL" ]; then
    # Extract owner/repo from https://github.com/owner/repo(.git) or git@github.com:owner/repo(.git)
    SLUG=$(echo "$REMOTE_URL" | sed -E 's#^(https?://[^/]+/|git@[^:]+:)##; s#\.git$##')
    HOST=$(echo "$REMOTE_URL" | sed -E 's#^(https?://|git@)##; s#[:/].*$##')
    echo "git remote origin: $REMOTE_URL"
    echo "resolved: $SLUG (host: $HOST)"
    # GHES / ghe.com detection
    case "$HOST" in
      github.com) : ;;
      *.ghe.com) echo "note: ghe.com data-residency host detected (use https://copilot-api.${HOST}/mcp for remote MCP)" ;;
      *) echo "note: non-github.com host detected — set GH_HOST=$HOST for gh and GITHUB_HOST=https://$HOST for local Docker MCP" ;;
    esac
  else
    echo "git remote origin: none configured"
  fi
else
  echo "git: not a git repository"
fi

# Associated PR for current branch
if command -v gh >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
  PR_INFO=$(gh pr view --json number,title,state,url 2>/dev/null || true)
  if [ -n "$PR_INFO" ]; then
    echo "associated pr:"
    echo "$PR_INFO" | sed 's/^/  /'
  else
    echo "associated pr: none (branch has no open PR)"
  fi
fi

# MCP config presence in common locations
MCP_FOUND=""
for f in \
  .mcp.json \
  .opencode/mcp.json \
  .vscode/mcp.json \
  .cursor/mcp.json \
  .claude/mcp.json \
  "opencode.json" \
  "opencode.jsonc" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/opencode.json" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/opencode.jsonc" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/mcp.json"; do
  if [ -f "$f" ] && grep -Eq 'api\.githubcopilot\.com|github-mcp-server|ghcr\.io/github/github-mcp-server|copilot-api\.[^"]+\.ghe\.com' "$f" 2>/dev/null; then
    echo "mcp: github configured in $f"
    MCP_FOUND=1
  fi
done
[ -z "$MCP_FOUND" ] && echo "mcp: no github MCP entry found in common locations"

# Installed gh extensions (first ~5)
if command -v gh >/dev/null 2>&1; then
  EXTS=$(gh extension list 2>/dev/null | awk 'NR<=5 {print}' | tr -s ' \t' ' ' | sed 's/^/  - /' || true)
  if [ -n "$EXTS" ]; then
    echo "gh extensions (top 5):"
    echo "$EXTS"
  fi
fi

# Env file key NAMES only (never values) — grep for common GitHub token / host names
for f in .env .env.local .env.development .env.production .env.test; do
  if [ -f "$f" ]; then
    NAMES=$(grep -Eo '^(GH_TOKEN|GITHUB_TOKEN|GITHUB_PERSONAL_ACCESS_TOKEN|GH_ENTERPRISE_TOKEN|GITHUB_ENTERPRISE_TOKEN|GH_HOST|GITHUB_HOST|GITHUB_TOOLSETS|GITHUB_TOOLS|GITHUB_READ_ONLY|GITHUB_INSIDERS|GITHUB_LOCKDOWN_MODE|GITHUB_OAUTH_CALLBACK_PORT|GITHUB_MCP_[A-Z_]+)' "$f" 2>/dev/null | sort -u | tr '\n' ' ' || true)
    [ -n "$NAMES" ] && echo "env ($f) github keys: $NAMES"
  fi
done

# Repo-level Actions workflow presence (helps orient toward runtime work)
if [ -d .github/workflows ]; then
  WF_COUNT=$(find .github/workflows -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null | wc -l | tr -d ' ')
  echo "actions workflows: $WF_COUNT file(s) in .github/workflows/"
fi

# dependabot config
[ -f .github/dependabot.yml ] && echo "dependabot: .github/dependabot.yml present"
[ -f .github/dependabot.yaml ] && echo "dependabot: .github/dependabot.yaml present"

# CODEOWNERS
for f in CODEOWNERS .github/CODEOWNERS docs/CODEOWNERS; do
  [ -f "$f" ] && { echo "codeowners: $f present"; break; }
done

# Repo policy files
if [ -f .github/CONTRIBUTING.md ] || [ -f CONTRIBUTING.md ]; then
  echo "contributing: CONTRIBUTING.md present"
fi
[ -f .github/PULL_REQUEST_TEMPLATE.md ] && echo "pr template: .github/PULL_REQUEST_TEMPLATE.md present"
[ -d .github/ISSUE_TEMPLATE ] && echo "issue templates: .github/ISSUE_TEMPLATE/ present"
