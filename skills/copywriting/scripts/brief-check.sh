#!/usr/bin/env sh
# brief-check.sh — heuristic lint for a copywriting brief Markdown file.
#
# Usage:
#   scripts/brief-check.sh <brief.md>
#
# Checks that the brief contains the required sections / fields. A brief is a
# contract: no drafting without an agreed brief. Missing fields fail the lint.
#
# Required sections (case-insensitive, matched against H2/H3 headings or labeled
# bold fields):
#   - Asset / Channel
#   - One job / Single desired action / Goal / Success metric
#   - Reader / Audience / Persona
#   - Awareness stage (Schwartz)
#   - Voice of customer / VoC sources
#   - The promise / Outcome / Mechanism
#   - Differentiation
#   - Voice and tone
#   - Framework
#   - CTA / Primary CTA
#   - Constraints
#   - Variants required
#   - Compliance check
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <brief.md>" >&2
  exit 2
fi

if [ ! -f "$FILE" ]; then
  echo "FAIL  file not found: $FILE" >&2
  exit 1
fi

PASS=0
WARN=0
FAIL=0

pass() { echo "PASS  $1"; PASS=$((PASS + 1)); }
warn() { echo "WARN  $1"; WARN=$((WARN + 1)); }
fail() { echo "FAIL  $1"; FAIL=$((FAIL + 1)); }

# 1. Non-empty
if [ ! -s "$FILE" ]; then
  fail "file is empty"
  echo ""
  echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"
  exit 1
fi
pass "file exists and is non-empty"

check_section() {
  label="$1"
  pattern="$2"
  if grep -iqE "$pattern" "$FILE"; then
    pass "$label section present"
  else
    fail "$label section missing — required for a copy brief"
  fi
}

check_section "Asset/Channel"     '^#+[[:space:]]*(asset|channel)|\*\*(asset|channel)[[:space:]]+(type|:)?'
check_section "The one job"       '^#+[[:space:]]*(the[[:space:]]+)?(one[[:space:]]+)?(job|goal|desired[[:space:]]+(reader[[:space:]]+)?action)|single[[:space:]]+(desired[[:space:]]+)?(reader[[:space:]]+)?action|\*\*success[[:space:]]+metric'
check_section "Reader/Audience"   '^#+[[:space:]]*(the[[:space:]]+)?(reader|audience|persona|target)|\*\*audience[[:space:]]+segment'
check_section "Awareness stage"   'awareness[[:space:]]+stage|schwartz|unaware|problem-aware|solution-aware|product-aware|most[[:space:]]+aware|most-aware'
check_section "Voice of customer" 'voice[[:space:]]+of[[:space:]]+customer|^#+[[:space:]]*voc|\*\*voc[[:space:]]+sources|verbatim'
check_section "The promise"       '^#+[[:space:]]*(the[[:space:]]+)?promise|\*\*outcome[[:space:]]+we|\*\*mechanism'
check_section "Differentiation"   '^#+[[:space:]]*differentiat|\*\*differentiat|only[[:space:]]+we[[:space:]]+can[[:space:]]+credibly'
check_section "Voice and tone"    '^#+[[:space:]]*(voice|tone)|\*\*voice[[:space:]]+spec|\*\*tone[[:space:]]+for|voice[[:space:]]+and[[:space:]]+tone'
check_section "Framework"         '^#+[[:space:]]*framework|\*\*framework|aida|^[[:space:]]*-.*(pas|bab|fab|4u|storybrand)'
check_section "CTAs"              '^#+[[:space:]]*ctas?|\*\*primary[[:space:]]+cta|primary[[:space:]]+cta'
check_section "Constraints"       '^#+[[:space:]]*constraint|\*\*channel-specific|\*\*legal|\*\*technical'
check_section "Variants"          '^#+[[:space:]]*variants?[[:space:]]+(required|for)|\*\*headlines:|\*\*ctas:'
check_section "Compliance"        '^#+[[:space:]]*compliance|\*\*compliance|unsubstantiated[[:space:]]+superlative'

# Soft check: TBD placeholders still present
TBD_COUNT=$(grep -c 'TBD' "$FILE" || true)
if [ "$TBD_COUNT" -gt 0 ]; then
  warn "$TBD_COUNT [TBD] placeholder(s) remain — resolve before sign-off"
fi

# Soft check: at least one VoC verbatim present
if grep -iqE 'verbatim|"[^"]{20,}"' "$FILE"; then
  pass "verbatim VoC content present"
else
  warn "no verbatim VoC quotes found — copy without VoC is a guess"
fi

# Soft check: humanizer pass mentioned
if grep -iqE 'humanizer' "$FILE"; then
  pass "humanizer pass mentioned"
else
  warn "no mention of humanizer pass — workflow step 8 is mandatory"
fi

# Soft check: bracketed placeholders <…> still present
PLACEHOLDER_COUNT=$(grep -cE '<[^>]{1,50}>' "$FILE" || true)
if [ "$PLACEHOLDER_COUNT" -gt 10 ]; then
  warn "$PLACEHOLDER_COUNT angle-bracket placeholders still present — brief may be unfilled"
fi

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
