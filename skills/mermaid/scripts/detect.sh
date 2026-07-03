#!/usr/bin/env sh
# detect.sh — summarize the local Mermaid setup for an agent.
# Prints: mmdc / mmdr CLI presence + version, Node.js / npx availability,
# Chromium / Chrome for Puppeteer, Docker (for minlag/mermaid-cli),
# any puppeteer-config.json in the project, any registered Mermaid MCP server
# hints, and infers the likely target renderer from filesystem markers.
#
# Exits 0 even if nothing is installed (the output explains alternatives).
# Never prints secrets.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# ---------- mmdc (mermaid-cli) ----------
if command -v mmdc >/dev/null 2>&1; then
  VER=$(mmdc --version 2>/dev/null | head -n1 || echo "unknown")
  echo "mmdc:           $VER"
elif command -v npx >/dev/null 2>&1; then
  echo "mmdc:           not on PATH — can invoke via 'npx -p @mermaid-js/mermaid-cli mmdc'"
else
  echo "mmdc:           not installed"
  echo "                install: npm install -g @mermaid-js/mermaid-cli"
  echo "                    or:  docker pull minlag/mermaid-cli"
fi

# ---------- mmdr (rust renderer, faster alternative) ----------
if command -v mmdr >/dev/null 2>&1; then
  MMDR_VER=$(mmdr --version 2>/dev/null | head -n1 || echo "unknown")
  echo "mmdr:           $MMDR_VER"
else
  echo "mmdr:           not installed (optional; Rust-native, 100x faster for simple diagrams)"
fi

# ---------- Node / npx ----------
if command -v node >/dev/null 2>&1; then
  NODE_VER=$(node --version 2>/dev/null || echo "unknown")
  echo "node:           $NODE_VER"
else
  echo "node:           not installed"
fi

if command -v npx >/dev/null 2>&1; then
  echo "npx:            present"
else
  echo "npx:            not present"
fi

# ---------- Docker ----------
if command -v docker >/dev/null 2>&1; then
  DOCKER_VER=$(docker --version 2>/dev/null | head -n1 | cut -c1-72 || echo "found")
  echo "docker:         $DOCKER_VER"
else
  echo "docker:         not installed"
fi

# ---------- Chromium / Chrome for Puppeteer ----------
echo ""
echo "Puppeteer-usable browsers:"
BROWSER_FOUND=""
# Common Chrome/Chromium locations across platforms
for entry in \
    "google-chrome:google-chrome" \
    "google-chrome-stable:google-chrome-stable" \
    "chromium:chromium" \
    "chromium-browser:chromium-browser" \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome:Chrome (macOS)" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium:Chromium (macOS)" \
    "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary:Chrome Canary (macOS)" \
    "C:/Program Files/Google/Chrome/Application/chrome.exe:Chrome (Windows)"; do
  cmd="${entry%%:*}"
  label="${entry#*:}"
  if [ -x "$cmd" ] || command -v "$cmd" >/dev/null 2>&1; then
    echo "  found: $label"
    BROWSER_FOUND=1
  fi
done
# Puppeteer's cached download
for cache in "$HOME/.cache/puppeteer" "$HOME/.cache/ms-playwright" "$HOME/Library/Caches/Puppeteer" "$HOME/Library/Caches/ms-playwright"; do
  if [ -d "$cache" ]; then
    echo "  cache:  $cache"
    BROWSER_FOUND=1
  fi
done
if [ -z "$BROWSER_FOUND" ]; then
  echo "  (none found)"
  echo "  Install Chromium via Puppeteer:  npx puppeteer browsers install chrome"
  echo "  Or use Docker:                   docker pull minlag/mermaid-cli"
fi

# ---------- PUPPETEER_EXECUTABLE_PATH override ----------
if [ -n "${PUPPETEER_EXECUTABLE_PATH:-}" ]; then
  echo ""
  echo "PUPPETEER_EXECUTABLE_PATH is set to: $PUPPETEER_EXECUTABLE_PATH"
fi

# ---------- Project puppeteer config ----------
echo ""
echo "Project-local Mermaid files (under $ROOT):"
HITS=0
for pattern in "puppeteer-config.json" "puppeteer.config.json" ".puppeteerrc" ".puppeteerrc.json" ".puppeteerrc.cjs" ".puppeteerrc.js"; do
  for f in $(find . -maxdepth 4 -type f -name "$pattern" -not -path "*/node_modules/*" 2>/dev/null | head -5); do
    [ -f "$f" ] && { echo "  puppeteer config: $f"; HITS=$((HITS + 1)); }
  done
done
for pattern in "mermaid-config.json" "mermaid.config.json" ".mermaidrc" ".mermaidrc.json"; do
  for f in $(find . -maxdepth 4 -type f -name "$pattern" -not -path "*/node_modules/*" 2>/dev/null | head -5); do
    [ -f "$f" ] && { echo "  mermaid config:   $f"; HITS=$((HITS + 1)); }
  done
done
# .mmd files
for f in $(find . -maxdepth 4 -type f -name "*.mmd" -not -path "*/node_modules/*" 2>/dev/null | head -20); do
  [ -f "$f" ] && { echo "  .mmd:             $f"; HITS=$((HITS + 1)); }
done
# .mermaid files
for f in $(find . -maxdepth 4 -type f -name "*.mermaid" -not -path "*/node_modules/*" 2>/dev/null | head -20); do
  [ -f "$f" ] && { echo "  .mermaid:         $f"; HITS=$((HITS + 1)); }
done
[ "$HITS" -eq 0 ] && echo "  (none found)"

# ---------- Target-renderer inference ----------
echo ""
echo "Target-renderer profile (inferred from filesystem):"
PROFILE_FOUND=""

# Git repo → GitHub-safe by default
if [ -d ".git" ] || git rev-parse --git-dir >/dev/null 2>&1; then
  # Look for GitHub-specific markers
  if [ -f ".github/workflows" ] || [ -d ".github" ]; then
    echo "  GitHub (found .github/) — use safe-11 subset, quote all labels."
    PROFILE_FOUND=1
  else
    echo "  Git repo — likely GitHub/GitLab-safe target."
    PROFILE_FOUND=1
  fi
fi

# Docusaurus
for cfg in docusaurus.config.js docusaurus.config.ts docusaurus.config.mjs docusaurus.config.cjs; do
  if [ -f "$cfg" ]; then
    echo "  Docusaurus (found $cfg) — Mermaid needs @docusaurus/theme-mermaid in themes[]."
    PROFILE_FOUND=1
    break
  fi
done

# MkDocs
if [ -f "mkdocs.yml" ] || [ -f "mkdocs.yaml" ]; then
  echo "  MkDocs (found mkdocs.yml) — Mermaid via pymdownx.superfences custom_fences."
  PROFILE_FOUND=1
fi

# VitePress
for cfg in .vitepress/config.js .vitepress/config.ts .vitepress/config.mjs; do
  if [ -f "$cfg" ]; then
    echo "  VitePress (found $cfg) — needs vitepress-plugin-mermaid."
    PROFILE_FOUND=1
    break
  fi
done

# Nextra
if [ -f "next.config.js" ] || [ -f "next.config.mjs" ]; then
  if grep -q "nextra" package.json 2>/dev/null; then
    echo "  Nextra (found nextra dependency) — native Mermaid."
    PROFILE_FOUND=1
  fi
fi

# Obsidian
if [ -d ".obsidian" ]; then
  echo "  Obsidian (found .obsidian/) — native Mermaid, tracks upstream."
  PROFILE_FOUND=1
fi

# Quarto
if [ -f "_quarto.yml" ] || [ -f "_quarto.yaml" ]; then
  echo "  Quarto (found _quarto.yml) — native Mermaid via \`\`\`{mermaid} blocks."
  PROFILE_FOUND=1
fi

# mdBook
if [ -f "book.toml" ]; then
  echo "  mdBook (found book.toml) — needs mdbook-mermaid plugin."
  PROFILE_FOUND=1
fi

# Sphinx
if [ -f "conf.py" ] && grep -q "sphinx" conf.py 2>/dev/null; then
  echo "  Sphinx (found conf.py) — needs sphinxcontrib-mermaid; use .. mermaid:: directive."
  PROFILE_FOUND=1
fi

[ -z "$PROFILE_FOUND" ] && echo "  (unknown — ask user or default to safe-11 subset)"

# ---------- MCP-server config hints ----------
echo ""
echo "MCP server config hints:"
MCP_FOUND=""
for f in \
    "$HOME/.config/opencode/opencode.json" \
    "$HOME/.config/opencode/opencode.jsonc" \
    "./opencode.json" \
    "./opencode.jsonc" \
    "$HOME/Library/Application Support/Claude/claude_desktop_config.json" \
    "$HOME/.cursor/mcp.json" \
    "$HOME/.cursor/config.json" \
    "./.cursor/mcp.json"; do
  if [ -f "$f" ] && grep -qE 'mermaid|@hustcc/mcp-mermaid|@veelenga/claude-mermaid|mcp-mermaid-validator' "$f" 2>/dev/null; then
    echo "  mermaid MCP mentioned in: $f"
    MCP_FOUND=1
  fi
done
[ -z "$MCP_FOUND" ] && echo "  (none detected; see references/mcp-servers.md for options)"

echo ""
echo "done."
