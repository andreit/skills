#!/usr/bin/env sh
# detect.sh — summarize a project's Stripe integration for an agent.
# Prints: Stripe CLI presence + login state, server-side SDK and version,
# Stripe.js / React bindings, mobile SDKs, env var key *names* (never values),
# webhook handler hints, MCP configuration. Exits 0 even if no Stripe is
# detected (prints "no stripe usage detected" instead).
#
# Never prints secret values — only key names.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# Stripe CLI
if command -v stripe >/dev/null 2>&1; then
  CLI_VER=$(stripe --version 2>/dev/null | head -n1 || echo "unknown")
  echo "stripe cli: $CLI_VER"
  # Login state — config file presence (don't read it; never print keys)
  if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/stripe/config.toml" ]; then
    echo "stripe cli config: present (~/.config/stripe/config.toml or \$XDG_CONFIG_HOME)"
  else
    echo "stripe cli config: absent (run 'stripe login')"
  fi
else
  echo "stripe cli: not installed (install: https://docs.stripe.com/stripe-cli)"
fi

# Server-side SDKs in package.json
if [ -f package.json ]; then
  node -e "
    try {
      const p = require('./package.json');
      const all = Object.assign({}, p.dependencies||{}, p.devDependencies||{});
      const sdks = [
        'stripe',
        '@stripe/stripe-js',
        '@stripe/react-stripe-js',
        '@stripe/stripe-react-native',
        '@stripe/agent-toolkit',
        '@stripe/mcp',
        'next-stripe',
      ];
      const found = sdks.filter(s => all[s]).map(s => s + '@' + all[s]);
      if (found.length) console.log('node sdks: ' + found.join(', '));
      else console.log('node sdks: no stripe packages detected in package.json');
    } catch (e) {}
  " 2>/dev/null || true
fi

# Python (requirements.txt / pyproject.toml)
for f in requirements.txt requirements/*.txt pyproject.toml setup.py setup.cfg; do
  if [ -f "$f" ] && grep -Eiq '^[[:space:]]*stripe([[:space:]]|=|>|<|~|!|$)' "$f" 2>/dev/null; then
    VER=$(grep -Ei '^[[:space:]]*stripe[[:space:]]*([=<>~!]+[[:space:]]*[0-9.A-Za-z*+!-]+)?' "$f" | head -1 | tr -d ' ')
    echo "python sdk: $VER ($f)"
    break
  fi
done

# Ruby (Gemfile)
if [ -f Gemfile ] && grep -Eq '^gem ["'"'"']stripe["'"'"']' Gemfile 2>/dev/null; then
  GEM=$(grep -E '^gem ["'"'"']stripe["'"'"']' Gemfile | head -1)
  echo "ruby sdk: $GEM (Gemfile)"
fi

# Go (go.mod)
if [ -f go.mod ] && grep -q 'github.com/stripe/stripe-go' go.mod 2>/dev/null; then
  GOLINE=$(grep 'github.com/stripe/stripe-go' go.mod | head -1 | tr -s ' ')
  echo "go sdk: $GOLINE (go.mod)"
fi

# PHP (composer.json)
if [ -f composer.json ] && grep -q '"stripe/stripe-php"' composer.json 2>/dev/null; then
  PHPLINE=$(grep '"stripe/stripe-php"' composer.json | head -1 | tr -s ' ')
  echo "php sdk: $PHPLINE (composer.json)"
fi

# Java (Gradle / Maven)
if [ -f build.gradle ] || [ -f build.gradle.kts ] || [ -f pom.xml ]; then
  for f in build.gradle build.gradle.kts pom.xml; do
    if [ -f "$f" ] && grep -q 'stripe-java' "$f" 2>/dev/null; then
      JLINE=$(grep 'stripe-java' "$f" | head -1 | tr -s ' ')
      echo "java sdk: $JLINE ($f)"
      break
    fi
  done
fi

# .NET (csproj)
for f in *.csproj **/*.csproj; do
  if [ -f "$f" ] && grep -q 'Stripe.net' "$f" 2>/dev/null; then
    CSLINE=$(grep 'Stripe.net' "$f" | head -1 | tr -s ' ')
    echo ".net sdk: $CSLINE ($f)"
    break
  fi
done 2>/dev/null

# iOS / Android SDKs
[ -f Podfile ] && grep -q "pod 'Stripe'" Podfile 2>/dev/null && echo "ios sdk: Stripe (Podfile)"
[ -f Package.swift ] && grep -q 'stripe-ios' Package.swift 2>/dev/null && echo "ios sdk: stripe-ios (SwiftPM)"
[ -f build.gradle ] && grep -q 'com.stripe:stripe-android' build.gradle 2>/dev/null && echo "android sdk: stripe-android (build.gradle)"

# Env file key NAMES only (never values)
for f in .env .env.local .env.development .env.production .env.test; do
  if [ -f "$f" ]; then
    KEYS=$(grep -Eo '^[A-Z_]*STRIPE[A-Z_]*' "$f" 2>/dev/null | sort -u | tr '\n' ' ' || true)
    [ -n "$KEYS" ] && echo "env ($f) stripe keys: $KEYS"
  fi
done

# Webhook handler hints — common file names + contents that look like webhook routes
WEBHOOK_FILES=$(grep -rlE "stripe[._-]?webhook|constructEvent|webhooks\.construct|stripe\.webhooks" \
  --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx' \
  --include='*.py' --include='*.rb' --include='*.go' --include='*.php' --include='*.java' --include='*.cs' \
  . 2>/dev/null | head -10 || true)
if [ -n "$WEBHOOK_FILES" ]; then
  echo "webhook handlers (candidates):"
  echo "$WEBHOOK_FILES" | sed 's/^/  - /'
fi

# `payment_method_types` anti-pattern detection (excluding Terminal card_present)
PMT_HITS=$(grep -rE "payment_method_types\s*[:=]\s*\[\s*['\"]card['\"]\s*\]" \
  --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx' \
  --include='*.py' --include='*.rb' --include='*.go' --include='*.php' --include='*.java' --include='*.cs' \
  . 2>/dev/null | grep -v card_present | head -5 || true)
if [ -n "$PMT_HITS" ]; then
  echo "anti-pattern: payment_method_types: ['card'] detected (use dynamic payment methods):"
  echo "$PMT_HITS" | sed 's/^/  - /'
fi

# Legacy / deprecated API usage
LEGACY=$(grep -rE "(stripe\.charges\.|Charges\.create|Sources\.|Tokens\.create|createPaymentMethod|createToken|type:\s*['\"](standard|express|custom)['\"])" \
  --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx' \
  --include='*.py' --include='*.rb' --include='*.go' --include='*.php' --include='*.java' --include='*.cs' \
  . 2>/dev/null | head -5 || true)
if [ -n "$LEGACY" ]; then
  echo "legacy api usage (candidates for migration):"
  echo "$LEGACY" | sed 's/^/  - /'
fi

# MCP config — check common locations for stripe MCP entry
MCP_FOUND=""
for f in .mcp.json .cursor/mcp.json .claude/mcp.json .vscode/mcp.json .opencode/mcp.json \
         "$HOME/.config/opencode/mcp.json" "$HOME/.config/opencode/opencode.json" \
         "$HOME/.config/opencode/opencode.jsonc"; do
  if [ -f "$f" ] && grep -q "mcp.stripe.com\|@stripe/mcp" "$f" 2>/dev/null; then
    echo "mcp: stripe configured in $f"
    MCP_FOUND=1
  fi
done
[ -z "$MCP_FOUND" ] && echo "mcp: no stripe MCP entry found in common locations"

# Stripe Terraform usage
if find . -name '*.tf' -maxdepth 3 2>/dev/null | head -1 | grep -q .; then
  TF_HITS=$(grep -rl 'lukasaron/stripe\|stripe/stripe' --include='*.tf' . 2>/dev/null | head -3 || true)
  [ -n "$TF_HITS" ] && {
    echo "terraform: stripe provider in:"
    echo "$TF_HITS" | sed 's/^/  - /'
  }
fi
