#!/usr/bin/env sh
# detect.sh — summarize a Next.js project for an agent.
# Prints: Next.js version, router type (app/pages/both), package manager,
# and a few key config flags. Exits 0 even if Next.js is not detected
# (prints "not a next.js project" instead).

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

if [ ! -f package.json ]; then
  echo "not a node project: no package.json in $ROOT"
  exit 0
fi

# Next.js version
NEXT_VER=$(node -e "
  try {
    const p = require('./package.json');
    const v = (p.dependencies && p.dependencies.next) || (p.devDependencies && p.devDependencies.next);
    process.stdout.write(v || '');
  } catch (e) { process.exit(0) }
")

if [ -z "$NEXT_VER" ]; then
  echo "not a next.js project: no 'next' dependency in package.json"
  exit 0
fi

echo "next.js: $NEXT_VER"

# Router detection
HAS_APP=0
HAS_PAGES=0
[ -d app ] && HAS_APP=1
[ -d src/app ] && HAS_APP=1
[ -d pages ] && HAS_PAGES=1
[ -d src/pages ] && HAS_PAGES=1

if [ "$HAS_APP" = 1 ] && [ "$HAS_PAGES" = 1 ]; then
  echo "router: app + pages (hybrid)"
elif [ "$HAS_APP" = 1 ]; then
  echo "router: app"
elif [ "$HAS_PAGES" = 1 ]; then
  echo "router: pages"
else
  echo "router: unknown (no app/ or pages/ found)"
fi

# Package manager
PM=npm
[ -f pnpm-lock.yaml ] && PM=pnpm
[ -f yarn.lock ] && PM=yarn
[ -f bun.lockb ] && PM=bun
[ -f bun.lock ] && PM=bun
echo "package manager: $PM"

# Config file
for f in next.config.ts next.config.mjs next.config.js next.config.cjs; do
  if [ -f "$f" ]; then
    echo "config: $f"
    break
  fi
done

# Key flags (best-effort grep — don't try to parse JS/TS)
CONFIG_FILE=$(ls next.config.* 2>/dev/null | head -n1 || true)
if [ -n "${CONFIG_FILE:-}" ]; then
  grep -E "cacheComponents|ppr|reactCompiler|serverActions|turbopack|serverExternalPackages|images" "$CONFIG_FILE" 2>/dev/null | sed 's/^/  /' || true
fi

# Vercel link
if [ -f .vercel/project.json ]; then
  echo "vercel: linked"
  node -e "
    try {
      const v = require('./.vercel/project.json');
      console.log('  projectId:', v.projectId || '(missing)');
      console.log('  orgId:', v.orgId || '(missing)');
    } catch (e) {}
  "
else
  echo "vercel: not linked (no .vercel/project.json)"
fi

# MCP config
if [ -f .mcp.json ]; then
  if grep -q next-devtools-mcp .mcp.json 2>/dev/null; then
    echo "mcp: next-devtools-mcp configured"
  else
    echo "mcp: .mcp.json present, next-devtools-mcp not configured"
  fi
else
  echo "mcp: .mcp.json absent"
fi
