#!/usr/bin/env sh
# test-install.sh — install one skill from this checkout's marketplace into a
# throwaway Claude Code config and check that exactly that skill loads.
#
# Catches what `claude plugin validate` misses: reserved marketplace names,
# plugins that load the wrong set of skills. Needs the `claude` CLI; your own
# config and plugins are never touched.
#
#   ./scripts/test-install.sh [skill]    # default: the first skill in skills/

set -eu

command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found" >&2; exit 2; }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
skill="${1:-$(basename "$(ls -d "$ROOT"/skills/*/ | head -n 1)")}"
[ -f "$ROOT/skills/$skill/SKILL.md" ] || { echo "error: no skill '$skill'" >&2; exit 2; }
market=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["name"])' "$ROOT/.claude-plugin/marketplace.json")

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
CLAUDE_CONFIG_DIR="$tmp/config"
export CLAUDE_CONFIG_DIR
mkdir -p "$CLAUDE_CONFIG_DIR"

step() {
  printf '%s ... ' "$1"; shift
  if out=$("$@" 2>&1); then echo ok; else echo FAIL; printf '%s\n' "$out" >&2; exit 1; fi
}

step "validate marketplace" claude plugin validate "$ROOT"
step "add marketplace"      claude plugin marketplace add "$ROOT"
step "install $skill"       claude plugin install "$skill@$market"

details=$(claude plugin details "$skill@$market" 2>&1)
# ponytail: parses the 'Skills (N) a, b' line of `claude plugin details` (Claude Code 2.1.346);
# if that output format changes, this reports "got: nothing" — update the sed.
loaded=$(printf '%s\n' "$details" | sed -n 's/^ *Skills ([0-9]*) *//p')
if [ "$loaded" = "$skill" ]; then
  echo "loads exactly '$skill' ... ok"
else
  echo "loads exactly '$skill' ... FAIL (got: ${loaded:-nothing})"
  printf '%s\n' "$details" >&2
  exit 1
fi
