#!/usr/bin/env sh
# brief-check.sh — heuristic lint for a research brief Markdown file.
#
# Usage:
#   scripts/brief-check.sh <brief.md>
#
# Checks that the brief contains the required sections / fields. A brief is a
# contract: no fielding without an agreed brief. Missing fields fail the lint.
#
# Required sections (case-insensitive, matched against H2/H3 headings or labeled
# bold fields):
#   - Business question
#   - Decision / Decision to inform
#   - Success criteria / Success metric / Kill criteria
#   - Audience / Target / Population
#   - Sample / Sample plan / Sample size
#   - Method / Methodology
#   - Fieldwork / Timeline / Schedule
#   - Budget
#   - Deliverables
#   - Owner / Stakeholder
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
    fail "$label section missing — required for a research brief"
  fi
}

check_section "Business question" '^#+[[:space:]]*business[[:space:]]+question|\*\*business[[:space:]]+question\*\*'
check_section "Decision"          '^#+[[:space:]]*decision|\*\*decision\*\*|decision[[:space:]]+to[[:space:]]+inform'
check_section "Success criteria"  '^#+[[:space:]]*success|success[[:space:]]+criteria|success[[:space:]]+metric|kill[[:space:]]+criter'
check_section "Audience"          '^#+[[:space:]]*audience|^#+[[:space:]]*target|^#+[[:space:]]*population|\*\*audience\*\*|\*\*target\*\*'
check_section "Sample plan"       '^#+[[:space:]]*sample|\*\*sample\*\*|sample[[:space:]]+plan|sample[[:space:]]+size'
check_section "Method"            '^#+[[:space:]]*method|^#+[[:space:]]*methodology|\*\*method\*\*'
check_section "Fieldwork/Timeline" '^#+[[:space:]]*(fieldwork|timeline|schedule)|\*\*(fieldwork|timeline|schedule)\*\*'
check_section "Budget"            '^#+[[:space:]]*budget|\*\*budget\*\*'
check_section "Deliverables"      '^#+[[:space:]]*deliverable|\*\*deliverable'
check_section "Owner"             '^#+[[:space:]]*(owner|stakeholder)|\*\*(owner|stakeholder|sponsor)'

# Soft check: TBD placeholders still present
TBD_COUNT=$(grep -c 'TBD' "$FILE" || true)
if [ "$TBD_COUNT" -gt 0 ]; then
  warn "$TBD_COUNT [TBD] placeholder(s) remain — resolve before sign-off"
fi

# Soft check: kill criterion explicitly named
if grep -iqE 'kill[[:space:]]+criter|abandon[[:space:]]+if|stop[[:space:]]+if' "$FILE"; then
  pass "kill criterion explicitly named"
else
  warn "no explicit kill criterion — every brief should pre-commit to what would invalidate the bet"
fi

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
