#!/usr/bin/env sh
# detect.sh — summarize a Supabase project for an agent.
# Prints: CLI version, linked project ref, migrations count, edge functions,
# SDK packages in package.json, and presence of local config. Exits 0 even
# if Supabase is not detected (prints "not a supabase project" instead).
#
# Never prints secret values — only key names.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# CLI presence
if command -v supabase >/dev/null 2>&1; then
  CLI_VER=$(supabase --version 2>/dev/null | head -n1 || echo "unknown")
  echo "supabase cli: $CLI_VER"
else
  echo "supabase cli: not installed (install: https://supabase.com/docs/guides/cli)"
fi

# Local stack config
if [ -f supabase/config.toml ]; then
  echo "supabase/config.toml: present"
else
  echo "supabase/config.toml: absent (run 'supabase init' to scaffold)"
fi

# Linked project ref
if [ -f supabase/.temp/project-ref ]; then
  REF=$(cat supabase/.temp/project-ref 2>/dev/null || true)
  [ -n "$REF" ] && echo "linked project ref: $REF"
elif [ -f .supabase/project-ref ]; then
  REF=$(cat .supabase/project-ref 2>/dev/null || true)
  [ -n "$REF" ] && echo "linked project ref: $REF"
else
  echo "linked project ref: none (run 'supabase link --project-ref <ref>')"
fi

# Migrations
if [ -d supabase/migrations ]; then
  COUNT=$(ls -1 supabase/migrations/*.sql 2>/dev/null | wc -l | tr -d ' ')
  echo "migrations: $COUNT file(s) in supabase/migrations/"
else
  echo "migrations: no supabase/migrations/ directory"
fi

# Edge Functions
if [ -d supabase/functions ]; then
  FNS=0
  FN_LIST=""
  for f in supabase/functions/*; do
    [ -e "$f" ] || continue
    n=${f##*/}
    case "$n" in _*) continue ;; esac
    FNS=$((FNS + 1))
    FN_LIST="$FN_LIST  - $n
"
  done
  echo "edge functions: $FNS"
  printf '%s' "$FN_LIST"
else
  echo "edge functions: no supabase/functions/ directory"
fi

# Seed
[ -f supabase/seed.sql ] && echo "seed: supabase/seed.sql present"

# SDK packages
if [ -f package.json ]; then
  node -e "
    try {
      const p = require('./package.json');
      const all = Object.assign({}, p.dependencies||{}, p.devDependencies||{});
      const sdks = ['@supabase/supabase-js','@supabase/ssr','@supabase/auth-helpers-nextjs','@supabase/auth-helpers-react','@supabase/auth-ui-react'];
      const found = sdks.filter(s => all[s]).map(s => s + '@' + all[s]);
      if (found.length) console.log('sdks: ' + found.join(', '));
      else console.log('sdks: none of supabase-js/@supabase/ssr detected in package.json');
    } catch (e) {}
  "
fi

# Env file key NAMES only (never values)
for f in .env .env.local .env.development; do
  if [ -f "$f" ]; then
    KEYS=$(grep -Eo '^(NEXT_PUBLIC_)?SUPABASE_[A-Z_]+' "$f" 2>/dev/null | sort -u | tr '\n' ' ' || true)
    [ -n "$KEYS" ] && echo "env ($f) supabase keys: $KEYS"
  fi
done

# MCP config
if [ -f .mcp.json ] || [ -f .cursor/mcp.json ] || [ -f .claude/mcp.json ] || [ -f .opencode/mcp.json ]; then
  for f in .mcp.json .cursor/mcp.json .claude/mcp.json .opencode/mcp.json; do
    if [ -f "$f" ] && grep -q "mcp.supabase.com\|localhost:54321/mcp" "$f" 2>/dev/null; then
      echo "mcp: supabase configured in $f"
    fi
  done
else
  echo "mcp: no supabase MCP entry found in common locations"
fi
