#!/usr/bin/env sh
# survey-check.sh — heuristic lint for a survey / questionnaire Markdown file.
#
# Usage:
#   scripts/survey-check.sh <questionnaire.md>
#
# Checks (PASS / WARN / FAIL):
#   1. File exists and is non-empty.
#   2. Informed-consent / opt-out preamble present.
#   3. "Don't know" / "Prefer not to say" option present somewhere.
#   4. Leading phrases ("don't you agree", "wouldn't you say", "isn't it true").
#   5. Loaded adjectives in the question stem ("amazing", "terrible", "awful").
#   6. Double-barreled signals (" and " inside a question stem with two verbs/nouns).
#   7. Ambiguous quantifiers ("often", "sometimes", "regularly", "occasionally") without a numeric scale on the same line.
#   8. Scale-anchor consistency: only one of {1–5, 1–7, 1–10, 0–10} should dominate.
#   9. Sensitive demographics (gender, ethnicity, income) include an opt-out / open-ended option.
#  10. Sample size declared somewhere (n = …); warn if missing.
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <questionnaire.md>" >&2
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

# 2. Consent preamble
if grep -iqE 'consent|voluntary|opt[- ]?out|withdraw at any time|anonymous|confidentia' "$FILE"; then
  pass "consent / voluntary / opt-out language present"
else
  fail "no informed-consent / voluntary / opt-out language found — required by ESOMAR / IA code"
fi

# 3. DK / PNS option
if grep -iqE "don'?t know|prefer not to (say|answer)|no opinion|not applicable|n/?a" "$FILE"; then
  pass "Don't-know / Prefer-not-to-say option present"
else
  warn "no 'Don't know' / 'Prefer not to say' option found — required on sensitive items"
fi

# 4. Leading phrases
LEADING=$(grep -inE "don'?t you (agree|think)|wouldn'?t you (say|agree)|isn'?t it true|surely you|as you know" "$FILE" || true)
if [ -n "$LEADING" ]; then
  COUNT=$(printf '%s\n' "$LEADING" | wc -l | tr -d ' ')
  warn "$COUNT line(s) contain leading phrasing ('don't you agree', 'wouldn't you say', etc.)"
  printf '%s\n' "$LEADING" | sed 's/^/      /'
else
  pass "no leading-phrase pattern detected"
fi

# 5. Loaded adjectives
LOADED=$(grep -inE "\b(amazing|terrible|awful|horrible|wonderful|brilliant|disastrous|excellent|fantastic)\b" "$FILE" | grep -viE '^[[:space:]]*\|' || true)
if [ -n "$LOADED" ]; then
  COUNT=$(printf '%s\n' "$LOADED" | wc -l | tr -d ' ')
  warn "$COUNT line(s) contain loaded adjectives in question stems (amazing / terrible / etc.)"
else
  pass "no loaded-adjective pattern detected in stems"
fi

# 6. Double-barreled
# Heuristic: question lines (ending with ?) that contain " and " separating two clauses.
DOUBLE=$(grep -nE '\?[[:space:]]*$' "$FILE" | grep -iE ' and ' | grep -ivE 'agree or disagree|yes or no' || true)
if [ -n "$DOUBLE" ]; then
  COUNT=$(printf '%s\n' "$DOUBLE" | wc -l | tr -d ' ')
  warn "$COUNT question(s) may be double-barreled (contain ' and ' inside the stem) — split into two"
else
  pass "no double-barreled pattern detected"
fi

# 7. Ambiguous quantifiers without numeric scale
AMBIG=$(grep -inE "\b(often|sometimes|regularly|occasionally|frequently|rarely)\b" "$FILE" || true)
if [ -n "$AMBIG" ]; then
  # If most ambiguous lines lack any explicit time anchor (per day/week/month/year), warn.
  ANCHORED=$(printf '%s\n' "$AMBIG" | grep -iE "per (day|week|month|year)|times a (day|week|month|year)|days?/week|hours?/week" | wc -l | tr -d ' ')
  TOTAL=$(printf '%s\n' "$AMBIG" | wc -l | tr -d ' ')
  UNANCHORED=$((TOTAL - ANCHORED))
  if [ "$UNANCHORED" -gt 0 ]; then
    warn "$UNANCHORED line(s) use ambiguous quantifiers ('often' / 'sometimes' / 'regularly') without a numeric anchor — convert to 'X times per week'"
  else
    pass "ambiguous quantifiers are anchored to a numeric scale"
  fi
else
  pass "no ambiguous-quantifier pattern detected"
fi

# 8. Scale-anchor consistency
SCALE_5=$(grep -cE '\b1[[:space:]]*[-–][[:space:]]*5\b|\(1=.*5=' "$FILE" || true)
SCALE_7=$(grep -cE '\b1[[:space:]]*[-–][[:space:]]*7\b|\(1=.*7=' "$FILE" || true)
SCALE_10=$(grep -cE '\b1[[:space:]]*[-–][[:space:]]*10\b|\b0[[:space:]]*[-–][[:space:]]*10\b' "$FILE" || true)
SCALES=0
[ "$SCALE_5" -gt 0 ]  && SCALES=$((SCALES + 1))
[ "$SCALE_7" -gt 0 ]  && SCALES=$((SCALES + 1))
[ "$SCALE_10" -gt 0 ] && SCALES=$((SCALES + 1))
if [ "$SCALES" -gt 1 ]; then
  warn "multiple scale lengths in use (5-pt: $SCALE_5, 7-pt: $SCALE_7, 10-pt: $SCALE_10) — NPS aside, pick one scale and stick to it"
elif [ "$SCALES" -eq 1 ]; then
  pass "scale-anchor consistency: one dominant scale in use"
fi

# 9. Sensitive demographics opt-out
if grep -iqE 'gender|ethnicity|race|income|household income' "$FILE"; then
  if grep -iqE "prefer not to (say|answer)|self-describe|self describe|other.*specify|open[- ]ended" "$FILE"; then
    pass "sensitive demographics include opt-out / self-describe option"
  else
    warn "sensitive demographics present but no 'prefer not to say' / 'self-describe' option detected"
  fi
fi

# 10. Sample size declared
if grep -iqE '\bn[[:space:]]*=[[:space:]]*[0-9]|sample size|target sample|achieved sample|n[[:space:]]+per[[:space:]]+cell' "$FILE"; then
  pass "sample size declared"
else
  warn "no sample size declared (look for 'n = …' or 'target sample') — see scripts/sample-size.py"
fi

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
