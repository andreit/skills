#!/usr/bin/env sh
# detect.sh — summarize Figma tooling for an agent: MCP config (remote vs.
# desktop), Figma token env-var NAMES, installed official figma-* skills, and
# python3 for scripts/figma_api.py. Never prints secret values. Always exits 0.

set -u
CFG="${XDG_CONFIG_HOME:-${HOME:-}/.config}"

found=""
for f in \
  .mcp.json .vscode/mcp.json .cursor/mcp.json .gemini/settings.json \
  opencode.json opencode.jsonc .opencode/opencode.json \
  "$CFG/opencode/opencode.json" "$CFG/opencode/opencode.jsonc" \
  "${HOME:-}/.gemini/settings.json" "${HOME:-}/.copilot/mcp-config.json" "${HOME:-}/.claude.json"; do
  [ -f "$f" ] || continue
  if grep -q 'mcp\.figma\.com' "$f" 2>/dev/null; then
    echo "mcp: figma remote server configured in $f"; found=1
  fi
  if grep -q ':3845/mcp' "$f" 2>/dev/null; then
    echo "mcp: figma desktop server configured in $f"; found=1
  fi
done
[ -z "$found" ] && echo "mcp: no Figma MCP entry in config files (plugin/connector installs are not visible here; check your tool list; see references/mcp-setup.md)"

names=$(env | grep -Eo '^FIGMA_[A-Z0-9_]*=' | tr -d '=' | sort -u | tr '\n' ' ')
if [ -n "$names" ]; then echo "env: set (names only): $names"; else echo "env: no FIGMA_* variables set (REST fallback needs FIGMA_TOKEN)"; fi

skills=""
for d in .agents/skills .claude/skills "${HOME:-}/.agents/skills" "${HOME:-}/.claude/skills"; do
  for s in "$d"/figma-*; do
    [ -e "$s" ] && skills="$skills $(basename "$s")"
  done
done
skills=$(echo "$skills" | tr ' ' '\n' | sed '/^$/d' | sort -u | tr '\n' ' ')
if [ -n "$skills" ]; then echo "official skills: $skills"; else echo "official skills: none installed (use the condensed references/)"; fi

if command -v python3 >/dev/null 2>&1; then echo "python3: $(python3 --version 2>&1)"; else echo "python3: missing (REST fallback unavailable)"; fi
exit 0
