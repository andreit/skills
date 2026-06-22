#!/usr/bin/env sh
# okr-check.sh — heuristic lint for an OKRs Markdown file.
#
# Usage:
#   scripts/okr-check.sh <okrs.md>
#
# Checks (PASS / WARN / FAIL):
#   1. File exists and is non-empty.
#   2. At least one "Objective" section (fail if 0).
#   3. Each Objective has 3–5 Key Results (warn if fewer than 3 or more than 5).
#   4. Each Key Result row appears to contain a number / target (fail if any KR row has no number).
#   5. Each KR has a baseline (warn if it appears to be missing "from"/"baseline" indicators).
#   6. KRs don't start with task verbs (Ship / Launch / Implement / Build) — warn.
#   7. KRs avoid BAU language ("maintain", "continue", "keep") — warn.
#   8. Committed / Aspirational / Learning label is present per Objective — warn if missing.
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <okrs.md>" >&2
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

# 2. At least one Objective heading
OBJ_COUNT=$(grep -cE '^#+[[:space:]]*Objective[[:space:]]*[0-9]*[:?[:space:]]' "$FILE" 2>/dev/null || true)
OBJ_COUNT=${OBJ_COUNT:-0}
if [ "$OBJ_COUNT" -lt 1 ]; then
  fail "no Objective sections found (need at least one '## Objective N: ...' heading)"
  echo ""
  echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"
  exit 1
fi
pass "found $OBJ_COUNT Objective section(s)"

if [ "$OBJ_COUNT" -gt 3 ]; then
  warn "$OBJ_COUNT Objectives — cap at 3 per team per quarter"
fi

# 3, 4, 5, 6, 7. Per-Objective analysis using awk to find KR table rows.
# We look for table rows beneath each Objective heading that look like KRs:
#   "| <num> | <description> | <baseline> | <target> | ... | <owner> | ... |"
# We'll count rows in the first table after each Objective.
awk '
  BEGIN {
    obj_num = 0
    in_obj = 0
    in_table = 0
    table_count = 0
    kr_count = 0
    task_verbs = 0
    bau_phrases = 0
    no_number = 0
    no_baseline = 0
    learning_obj = 0
    has_label = 0
  }
  /^#+[[:space:]]*Objective[[:space:]]*[0-9]*[:?[:space:]]/ {
    if (in_obj && table_count > 0) {
      printf "OBJ_REPORT|%d|%d|%d|%d|%d|%d\n", obj_num, kr_count, no_number, no_baseline, task_verbs, has_label
    }
    obj_num += 1
    in_obj = 1
    in_table = 0
    table_count = 0
    kr_count = 0
    task_verbs = 0
    bau_phrases = 0
    no_number = 0
    no_baseline = 0
    has_label = 0
    next
  }
  /^[[:space:]]*\*\*Type:\*\*[[:space:]]*(Committed|Aspirational|Learning)/ && in_obj {
    has_label = 1
    if ($0 ~ /Learning/) learning_obj = 1
    next
  }
  # Detect a Markdown table separator row to enter table mode (only the first table per Objective)
  /^[[:space:]]*\|[[:space:]:|-]+\|[[:space:]]*$/ && in_obj && table_count == 0 {
    in_table = 1
    table_count = 1
    next
  }
  # KR row inside the table
  /^[[:space:]]*\|/ && in_table {
    line = $0
    # Skip the header row of the next table
    if (line ~ /^[[:space:]]*\|[[:space:]:|-]+\|[[:space:]]*$/) { in_table = 0; next }
    # Heuristic: count this as a KR if it has at least 3 cells separated by |
    # (= 4 pipes), AND it does not look like a header.
    n = gsub(/\|/, "|", line)
    if (n >= 4) {
      # Skip header row (contains "Key Result", "Baseline", "Target", etc.)
      if (line ~ /Key Result|Baseline|Target/) next
      kr_count += 1
      # Check for number
      if (line !~ /[0-9]/) {
        no_number += 1
      }
      # Check for baseline indicators
      if (tolower(line) !~ /from|baseline|current|→|->|0[[:space:]]*\||current value|--/) {
        # Soft check — many tables use columns rather than inline "from", so this is rough.
        no_baseline += 1
      }
      # Task-verb heuristic in the KR description (2nd column typically)
      if (tolower(line) ~ /\|[[:space:]]*(ship|launch|implement|build|deploy|create|design)/) {
        task_verbs += 1
      }
      # BAU
      if (tolower(line) ~ /\|[[:space:]]*(maintain|continue|keep)/) {
        bau_phrases += 1
      }
    }
  }
  # Exit table if we hit a blank line or another heading
  /^[[:space:]]*$/ && in_table { in_table = 0 }
  /^#+ / && in_table { in_table = 0 }
  END {
    if (in_obj && table_count > 0) {
      printf "OBJ_REPORT|%d|%d|%d|%d|%d|%d\n", obj_num, kr_count, no_number, no_baseline, task_verbs, has_label
    }
  }
' "$FILE" > /tmp/okr-check-$$.txt 2>/dev/null || true

# Parse the awk output
while IFS='|' read -r tag obj kr_count no_number no_baseline task_verbs has_label; do
  [ "$tag" = "OBJ_REPORT" ] || continue

  # 3. KR count
  if [ "$kr_count" -eq 0 ]; then
    fail "Objective $obj: no Key Results found in its first table"
  elif [ "$kr_count" -lt 3 ]; then
    warn "Objective $obj: only $kr_count KR(s) — aim for 3–5"
  elif [ "$kr_count" -gt 5 ]; then
    warn "Objective $obj: $kr_count KRs — cap at 3–5 (more is unfocused)"
  else
    pass "Objective $obj: $kr_count KRs (in 3–5 range)"
  fi

  # 4. Number / target present
  if [ "$no_number" -gt 0 ]; then
    fail "Objective $obj: $no_number KR(s) appear to contain no numeric target"
  else
    [ "$kr_count" -gt 0 ] && pass "Objective $obj: all KRs contain a numeric target"
  fi

  # 5. Baseline
  if [ "$no_baseline" -gt 0 ] && [ "$kr_count" -gt 0 ]; then
    warn "Objective $obj: $no_baseline KR(s) may be missing a baseline (add 'from X to Y' or a Baseline column)"
  fi

  # 6. Task verbs
  if [ "$task_verbs" -gt 0 ]; then
    warn "Objective $obj: $task_verbs KR(s) start with task verbs (Ship / Launch / Implement / Build / Deploy / Create / Design) — KRs should be outcomes, not tasks"
  fi

  # 8. Label
  if [ "$has_label" -eq 0 ]; then
    warn "Objective $obj: missing Committed / Aspirational / Learning label"
  fi
done < /tmp/okr-check-$$.txt

# Global BAU check
if grep -iE '(maintain|continue to|keep)[[:space:]]+[0-9]+%|maintain[[:space:]]+(uptime|availability|latency|score)' "$FILE" >/dev/null 2>&1; then
  warn "BAU language detected (maintain / continue / keep targets) — these are KPIs, not KRs. KRs should measure *change*."
fi

# Clean up
rm -f /tmp/okr-check-$$.txt

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
