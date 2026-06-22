#!/usr/bin/env sh
# invest-check.sh — heuristic lint for a user-story Markdown file.
#
# Usage:
#   scripts/invest-check.sh <story.md>
#
# Checks (PASS / WARN / FAIL):
#   1. File exists and is non-empty.
#   2. Contains the canonical sentence: As a … I want … so that …
#   3. Persona slot is not the generic word "user" (warn).
#   4. Has at least one "Acceptance criteria" section.
#   5. Has at least one Gherkin scenario OR at least one AC checklist item.
#   6. Title (first H1) is verb + object, ≤ 8 words.
#   7. No implementation language in the story sentence
#      (heuristic word list — warn, not fail).
#   8. Story has a "so that" benefit (not empty).
#   9. Has a "Notes" / "Dependencies" / "Open questions" section.
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <story.md>" >&2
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

# 2. Canonical story sentence
# Looks for "As a/an <persona>, I want <goal>, so that <benefit>" — flexible on
# punctuation; case-insensitive. Tolerates Markdown bold (**…**) that may wrap
# any subset of the three keyword phrases ("As a", "I want", "so that"). The
# bold markers may appear anywhere within or around the phrase, so we strip
# `*` and `_` before matching.
SANITIZED=$(tr -d '*_' < "$FILE")
STORY_RE='As an? +[^,]+, *I want +[^,]+, *so that +'
if printf '%s\n' "$SANITIZED" | grep -iE "$STORY_RE" >/dev/null 2>&1; then
  pass "contains canonical 'As a … I want … so that …' sentence"

  STORY_FOUND=$(printf '%s\n' "$SANITIZED" | grep -iE "$STORY_RE" | head -n1)

  # 3a. Persona is not "user"
  if echo "$STORY_FOUND" | grep -iE 'As an? +(user|the user|a user)[, ]' >/dev/null 2>&1; then
    warn "persona is generic 'user' — name a specific persona"
  # 3b. Persona is not a placeholder
  elif echo "$STORY_FOUND" | grep -iE 'As an? +<' >/dev/null 2>&1; then
    fail "persona is still a placeholder (<…>) — name a specific persona"
  else
    pass "persona is specific (not 'user' or placeholder)"
  fi

  # 8. Goal / benefit is not a placeholder
  if echo "$STORY_FOUND" | grep -iE 'I want +<' >/dev/null 2>&1; then
    fail "'I want' goal is still a placeholder (<…>)"
  elif echo "$STORY_FOUND" | grep -iE 'so that *<' >/dev/null 2>&1; then
    fail "'so that' benefit is still a placeholder (<…>)"
  else
    pass "goal and benefit are filled in (not placeholders)"
  fi
else
  fail "missing canonical 'As a <persona>, I want <goal>, so that <benefit>' sentence"
fi

# 4. Acceptance criteria section
if grep -iE '^#+ *Acceptance criteria' "$FILE" >/dev/null 2>&1; then
  pass "has an 'Acceptance criteria' section"

  # 5. At least one Gherkin scenario OR a checklist AC.
  HAS_GHERKIN=0
  HAS_CHECKLIST=0
  grep -iE '^[[:space:]]*Scenario:' "$FILE" >/dev/null 2>&1 && HAS_GHERKIN=1
  # Checklist items after the AC heading
  awk '
    BEGIN { in_ac = 0 }
    /^#+[[:space:]]*[Aa]cceptance criteria/ { in_ac = 1; next }
    /^#+ / && in_ac { in_ac = 0 }
    in_ac && /^[[:space:]]*-[[:space:]]*\[[ xX]\]/ { found = 1 }
    END { exit (found ? 0 : 1) }
  ' "$FILE" && HAS_CHECKLIST=1 || true

  if [ "$HAS_GHERKIN" = 1 ] || [ "$HAS_CHECKLIST" = 1 ]; then
    pass "AC section contains scenarios or checklist items"
  else
    fail "AC section is empty (no Gherkin scenarios, no checklist items)"
  fi
else
  fail "missing 'Acceptance criteria' section"
fi

# 6. Title length (first H1)
TITLE=$(grep -m1 '^# ' "$FILE" | sed 's/^# *//' || true)
if [ -n "$TITLE" ]; then
  # Count words (whitespace-separated)
  WORD_COUNT=$(printf '%s' "$TITLE" | awk '{ print NF }')
  if [ "$WORD_COUNT" -gt 8 ]; then
    warn "title is $WORD_COUNT words (>8); aim for verb + object, 5–8 words"
  else
    pass "title is $WORD_COUNT words (≤ 8)"
  fi
else
  warn "no H1 title found"
fi

# 7. Implementation language in the story sentence
STORY_LINE=$(printf '%s\n' "$SANITIZED" | grep -iE "$STORY_RE" | head -n1 || true)
if [ -n "$STORY_LINE" ]; then
  if echo "$STORY_LINE" | grep -iE 'react|vue|angular|svelte|postgres|mysql|redis|kafka|graphql|grpc|api endpoint|microservice|lambda|s3 bucket|kubernetes|docker|tailwind|next\.js|django|rails|spring boot' >/dev/null 2>&1; then
    warn "story sentence contains implementation language (frameworks / data stores / infra); strip it — let engineering pick the how"
  else
    pass "no obvious implementation language in story sentence"
  fi
fi

# 9. Has supporting sections
HAS_NOTES=0
HAS_DEPS=0
HAS_QS=0
grep -iE '^#+ *Notes' "$FILE" >/dev/null 2>&1 && HAS_NOTES=1
grep -iE '^#+ *Dependencies' "$FILE" >/dev/null 2>&1 && HAS_DEPS=1
grep -iE '^#+ *Open questions' "$FILE" >/dev/null 2>&1 && HAS_QS=1

if [ $((HAS_NOTES + HAS_DEPS + HAS_QS)) -ge 2 ]; then
  pass "has at least two of Notes / Dependencies / Open questions sections"
else
  warn "missing supporting sections — add Notes / Dependencies / Open questions where useful"
fi

echo ""
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"

# Exit non-zero on any FAIL; warnings are advisory.
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
