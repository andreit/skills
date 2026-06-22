#!/usr/bin/env sh
# ost-check.sh — heuristic lint for an Opportunity Solution Tree Markdown file.
#
# Usage:
#   scripts/ost-check.sh <ost.md>
#
# Checks (PASS / WARN / FAIL):
#   1. File exists and is non-empty.
#   2. "Prerequisites" section present (fail if missing).
#   3. All 3 Torres prerequisites checkboxes present (warn if any missing).
#   4. At least one Torres prerequisite checked off (warn if all unchecked —
#      OST should not be built without prerequisites met).
#   5. "Outcome" section present (fail if missing).
#   6. Outcome contains a numeric target / % (warn if not).
#   7. At least one Opportunity (fail if none).
#   8. Opportunities don't look like solutions (warn if opportunity text starts
#      with implementation language like "Add", "Build", "Implement", "Ship").
#   9. Target opportunity is named (warn if missing).
#  10. At least one Solution under target opportunity (warn if none).
#  11. At least one Assumption test (warn if none).
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <ost.md>" >&2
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

# 2. Prerequisites section
if grep -iE '^#+[[:space:]]*Prerequisites' "$FILE" >/dev/null 2>&1; then
  pass "has a 'Prerequisites' section"

  # 3. All 3 prerequisites checkboxes present (text match)
  HAS_CUSTOMER=0
  HAS_OUTCOME=0
  HAS_INTERVIEWS=0
  grep -iE '^[[:space:]]*-[[:space:]]*\[[ xX]\][[:space:]]*\*?\*?(Theory of (target )?customer|target customer.*value proposition)' "$FILE" >/dev/null 2>&1 && HAS_CUSTOMER=1
  grep -iE '^[[:space:]]*-[[:space:]]*\[[ xX]\][[:space:]]*\*?\*?(Outcome clearly defined|clearly defined outcome|defined outcome)' "$FILE" >/dev/null 2>&1 && HAS_OUTCOME=1
  grep -iE '^[[:space:]]*-[[:space:]]*\[[ xX]\][[:space:]]*\*?\*?(At least 3|At least three|story-based.*interviews|customer interviews completed)' "$FILE" >/dev/null 2>&1 && HAS_INTERVIEWS=1

  MISSING_PREREQS=0
  [ "$HAS_CUSTOMER" = 0 ] && MISSING_PREREQS=$((MISSING_PREREQS + 1))
  [ "$HAS_OUTCOME" = 0 ] && MISSING_PREREQS=$((MISSING_PREREQS + 1))
  [ "$HAS_INTERVIEWS" = 0 ] && MISSING_PREREQS=$((MISSING_PREREQS + 1))

  if [ "$MISSING_PREREQS" -eq 0 ]; then
    pass "all 3 Torres prerequisite checkboxes present"
  else
    warn "$MISSING_PREREQS Torres prerequisite checkbox(es) missing (theory of customer / clearly defined outcome / 3+ story-based interviews)"
  fi

  # 4. At least one prerequisite checked off
  CHECKED=$(grep -cE '^[[:space:]]*-[[:space:]]*\[[xX]\]' "$FILE" 2>/dev/null || true)
  CHECKED=${CHECKED:-0}
  if [ "$CHECKED" -ge 3 ]; then
    pass "$CHECKED prerequisite checkbox(es) marked complete"
  elif [ "$CHECKED" -gt 0 ]; then
    warn "only $CHECKED of 3 prerequisites marked complete — OST should not be built until all 3 are met"
  else
    warn "no prerequisites marked complete — OST should not be built without prerequisite evidence"
  fi
else
  fail "missing 'Prerequisites' section — Torres OSTs require explicit prerequisites"
fi

# 5. Outcome section
if grep -iE '^#+[[:space:]]*Outcome' "$FILE" >/dev/null 2>&1; then
  pass "has an 'Outcome' section"

  # 6. Outcome contains a numeric target
  # Look at the lines under "## Outcome" until the next heading
  awk '
    /^#+[[:space:]]*Outcome/ { in_section = 1; next }
    /^#+ / && in_section { exit }
    in_section { print }
  ' "$FILE" > /tmp/ost-outcome-$$.txt

  if grep -E '[0-9]+(\.[0-9]+)?[%]|[0-9]+(\.[0-9]+)?[[:space:]]*(to|from|by|→|->)' /tmp/ost-outcome-$$.txt >/dev/null 2>&1; then
    pass "Outcome contains a numeric target"
  else
    warn "Outcome does not contain an obvious numeric target — add baseline + target (e.g. 'from 22% to 30%')"
  fi
  rm -f /tmp/ost-outcome-$$.txt
else
  fail "missing 'Outcome' section"
fi

# 7. Opportunities
if grep -iE 'Opportunity [0-9]+:|^[[:space:]]*├─[[:space:]]*Opportunity|^[[:space:]]*└─[[:space:]]*Opportunity' "$FILE" >/dev/null 2>&1; then
  OPP_COUNT=$(grep -cE 'Opportunity [0-9]+:|^[[:space:]]*├─[[:space:]]*Opportunity|^[[:space:]]*└─[[:space:]]*Opportunity' "$FILE" 2>/dev/null || true)
  OPP_COUNT=${OPP_COUNT:-0}
  pass "found $OPP_COUNT Opportunity reference(s)"

  # 8. Opportunity-as-solution heuristic
  # Look for opportunity lines starting with implementation language
  SOL_AS_OPP=$(grep -cE '(Opportunity [0-9]+:|├─[[:space:]]*Opportunity|└─[[:space:]]*Opportunity).*"(Add|Build|Implement|Ship|Launch|Create|Deploy)' "$FILE" 2>/dev/null || true)
  SOL_AS_OPP=${SOL_AS_OPP:-0}
  if [ "$SOL_AS_OPP" -gt 0 ]; then
    warn "$SOL_AS_OPP opportunity/opportunities appear to start with implementation language (Add/Build/Implement/Ship/...) — these may be solutions in disguise. Apply the 'is there more than one way?' test."
  else
    [ "$OPP_COUNT" -gt 0 ] && pass "opportunity text does not start with obvious solution language"
  fi
else
  fail "no Opportunities found — OST requires at least one opportunity"
fi

# 9. Target opportunity
if grep -iE '^#+[[:space:]]*Target opportunity' "$FILE" >/dev/null 2>&1; then
  pass "has a 'Target opportunity' section"
else
  warn "no 'Target opportunity' section — Torres recommends choosing one target opportunity per cycle"
fi

# 10. Solutions
if grep -iE '^#+[[:space:]]*Solutions|Solution A:|Solution B:|├─[[:space:]]*Solution|└─[[:space:]]*Solution' "$FILE" >/dev/null 2>&1; then
  SOL_COUNT=$(grep -cE 'Solution [A-Z]:|├─[[:space:]]*Solution|└─[[:space:]]*Solution' "$FILE" 2>/dev/null || true)
  SOL_COUNT=${SOL_COUNT:-0}
  if [ "$SOL_COUNT" -ge 1 ]; then
    pass "found $SOL_COUNT Solution reference(s)"
  else
    warn "Solutions section present but no solutions enumerated"
  fi
else
  warn "no Solutions found — add at least one solution under the target opportunity"
fi

# 11. Assumption tests
if grep -iE 'Assumption test|^#+[[:space:]]*Assumption' "$FILE" >/dev/null 2>&1; then
  pass "has assumption tests"
else
  warn "no Assumption tests found — every solution should have at least one assumption test"
fi

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
