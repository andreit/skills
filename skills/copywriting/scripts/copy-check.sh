#!/usr/bin/env sh
# copy-check.sh — heuristic lint for a copy draft Markdown file.
#
# Usage:
#   scripts/copy-check.sh <draft.md>
#
# Checks a copy draft for common failure modes:
#   - Unsubstantiated superlatives ("best", "leading", "world-class", etc.)
#   - Marketing slop words (synergy, leverage, transformative, etc.)
#   - Em dashes / en dashes / curly quotes (humanizer pre-check)
#   - Rule-of-three padding patterns
#   - "Click here" / "Submit" / "Learn more" lazy CTAs
#   - Missing CTA presence
#   - Excessive exclamation marks
#   - All-caps shouting
#   - Filler / hedging phrases
#
# Exit code: 0 if no FAIL, 1 if any FAIL.

set -eu

FILE="${1:-}"
if [ -z "$FILE" ]; then
  echo "Usage: $0 <draft.md>" >&2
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

# Word count for context
WORD_COUNT=$(wc -w < "$FILE" | tr -d ' ')

# ============================================================
# Banned superlatives — FAIL each occurrence
# ============================================================

check_banned() {
  pattern="$1"
  label="$2"
  count=$(grep -ciE "$pattern" "$FILE" || true)
  if [ "$count" -gt 0 ]; then
    fail "$count occurrence(s) of $label — replace with a specific metric"
  fi
}

check_banned '\bworld-?class\b'                            "'world-class'"
check_banned '\bbest-?in-?class\b'                         "'best-in-class'"
check_banned '\bindustry[ -]?leading\b'                    "'industry-leading'"
check_banned '\bcutting[ -]?edge\b'                        "'cutting-edge'"
check_banned '\brevolutionary\b'                           "'revolutionary'"
check_banned '\bgame[ -]?chang(er|ing)\b'                  "'game-changer/game-changing'"
check_banned '\bdisruptive\b'                              "'disruptive'"
check_banned '\bgroundbreaking\b'                          "'groundbreaking'"

# ============================================================
# Marketing slop — WARN each occurrence
# ============================================================

check_slop() {
  pattern="$1"
  label="$2"
  count=$(grep -ciE "$pattern" "$FILE" || true)
  if [ "$count" -gt 0 ]; then
    warn "$count occurrence(s) of $label"
  fi
}

check_slop  '\bsynergy\b|\bsynergize\b'                    "'synergy/synergize'"
check_slop  '\bleverage[ds]?\b'                            "'leverage' (jargon for 'use')"
check_slop  '\btransformative\b'                           "'transformative'"
check_slop  '\bseamless(ly)?\b'                            "'seamless/seamlessly'"
check_slop  '\bholistic\b'                                 "'holistic'"
check_slop  '\bstreamlin(e|ed|es|ing)\b'                   "'streamline'"
check_slop  '\bempower(ed|ing|s)?\b'                       "'empower' (cliché)"
check_slop  '\bunlock\b.*\b(value|potential)\b'            "'unlock value/potential'"
check_slop  '\bin[[:space:]]+todays?[[:space:]]+fast[ -]?paced\b' "'in today's fast-paced'"
check_slop  '\bnow[[:space:]]+more[[:space:]]+than[[:space:]]+ever\b' "'now more than ever'"
check_slop  '\bat[[:space:]]+the[[:space:]]+end[[:space:]]+of[[:space:]]+the[[:space:]]+day\b' "'at the end of the day'"
check_slop  '\binnovative\b'                               "'innovative' (says nothing — name the innovation)"
check_slop  '\brobust\b'                                   "'robust' (engineering jargon misused)"

# ============================================================
# AI tells (humanizer pre-check) — WARN each
# ============================================================

# Em dashes (—) and en dashes (–) — FAIL even one
EM_COUNT=$(grep -c '—' "$FILE" || true)
EN_COUNT=$(grep -c '–' "$FILE" || true)
DBL_HYPHEN=$(grep -cE ' -- ' "$FILE" || true)
TOTAL_DASHES=$((EM_COUNT + EN_COUNT + DBL_HYPHEN))
if [ "$TOTAL_DASHES" -gt 0 ]; then
  fail "$TOTAL_DASHES em/en dash(es) found — replace with commas, periods, or restructure (humanizer §14)"
fi

# Curly quotes
# shellcheck disable=SC1112 # the curly quotes are the search pattern
CURLY_COUNT=$(grep -cE '“|”|‘|’' "$FILE" || true)
if [ "$CURLY_COUNT" -gt 0 ]; then
  warn "$CURLY_COUNT curly quote(s) found — use straight quotes (humanizer §19)"
fi

# "Stands as a testament" / "marks a pivotal moment"
check_slop  '\bstands[[:space:]]+as[[:space:]]+a[[:space:]]+testament\b' "'stands as a testament'"
check_slop  '\bmarks[[:space:]]+a[[:space:]]+pivotal[[:space:]]+moment\b' "'marks a pivotal moment'"
check_slop  '\bplays[[:space:]]+a[[:space:]]+(crucial|pivotal|vital|key)[[:space:]]+role\b' "'plays a (crucial/pivotal/vital/key) role'"
check_slop  '\bunderscores[[:space:]]+(its[[:space:]]+)?(importance|significance)\b' "'underscores (its) (importance/significance)'"
check_slop  '\b(showcas(e|es|ing)|highlight(s|ing))\b'     "'showcase/highlight' (AI verb)"

# Closing AI tells
check_slop  '\bI[[:space:]]+hope[[:space:]]+this[[:space:]]+(email|message)[[:space:]]+finds[[:space:]]+you[[:space:]]+well\b' "'I hope this email finds you well'"
check_slop  '\b(let[[:space:]]+me[[:space:]]+know|please[[:space:]]+(let[[:space:]]+me[[:space:]]+know|don.t[[:space:]]+hesitate))\b' "'let me know / please don't hesitate'"

# ============================================================
# Lazy CTAs — FAIL each
# ============================================================

# Match lazy CTAs only as actual button copy (avoid false-positive on doc text)
check_lazy_cta() {
  pattern="$1"
  label="$2"
  # Look for these in button-style contexts: bold, [brackets], "quoted", or as a list item
  if grep -iqE "(\*\*$pattern\*\*|\[$pattern\]|\"$pattern\"|>[[:space:]]*$pattern|^-[[:space:]]+$pattern\$)" "$FILE"; then
    fail "lazy CTA $label found — use verb-first specific outcome"
  fi
}

check_lazy_cta '(click[[:space:]]+here)'              "'click here'"
check_lazy_cta '(submit)'                             "'Submit' (default form text)"
check_lazy_cta '(learn[[:space:]]+more)'              "'Learn more'"
check_lazy_cta '(contact[[:space:]]+us)'              "'Contact us' (passive)"

# ============================================================
# Punctuation / shouting
# ============================================================

# Excessive exclamation marks
EXCL_COUNT=$(grep -oE '!' "$FILE" | wc -l | tr -d ' ')
EXCL_RATIO=0
if [ "$WORD_COUNT" -gt 0 ]; then
  EXCL_RATIO=$((EXCL_COUNT * 1000 / WORD_COUNT))
fi
if [ "$EXCL_COUNT" -gt 5 ] && [ "$EXCL_RATIO" -gt 5 ]; then
  warn "$EXCL_COUNT exclamation marks in $WORD_COUNT words — likely overuse"
fi

# Multiple-! / multiple-?
DBL_PUNCT=$(grep -cE '!{2,}|\?{2,}|\${2,}' "$FILE" || true)
if [ "$DBL_PUNCT" -gt 0 ]; then
  fail "$DBL_PUNCT instance(s) of multiple !/? — never in copy (spam trigger)"
fi

# All-caps words (4+ letters, excluding common acronyms)
CAPS_COUNT=$(grep -oE '\b[A-Z]{4,}\b' "$FILE" | grep -vE '^(NASA|HTTPS?|SOC|GDPR|CCPA|CASL|HIPAA|FERPA|COPPA|FTC|API|SDK|HTTP|HTTPS|JSON|YAML|HTML|CSS|SQL|AWS|GCP|SaaS|PaaS|IaaS|MaaS|TCP|UDP|DNS|CRM|CMS|TAM|SAM|SOM|MRR|ARR|CAC|LTV|NPS|CSAT|CES|RSA|TBD|PRD|FAQ|PDF|DOCX|XLSX|PPTX|CSV|TSV|UTM|CTA|CTR|CPC|CPM|CPA|CPI|TM|USPTO|EUIPO|FOMO|DM|SEO|ASO|GEO|SoM|SoV|CTO|CFO|CIO|CEO|COO|VP|EU|US|UK|MX|BR|DE|JP|CA|AU|AP|ICC|UI|UX|MVP|OKR|OKRS|KPI|KPIS|RTL|LTR|PNG|JPG|JPEG|SVG|GIF|MP3|MP4|MOV|TXT|MD|MIT|YC|HN|RFP|MSA|SLA|SCIM|SAML|OAUTH|PII|PCI|ETL|BI|GTM|JTBD|FAB|AIDA|PAS|BAB|VOC|MQL|SQL|BDR|SDR|ICP|UA)$' | wc -l | tr -d ' ')
if [ "$CAPS_COUNT" -gt 3 ]; then
  warn "$CAPS_COUNT all-caps words found — reads as shouting / spam"
fi

# ============================================================
# Filler phrases — WARN each
# ============================================================

check_slop  '\bin[[:space:]]+order[[:space:]]+to\b'        "'in order to' (use 'to')"
check_slop  '\bdue[[:space:]]+to[[:space:]]+the[[:space:]]+fact[[:space:]]+that\b' "'due to the fact that' (use 'because')"
check_slop  '\bat[[:space:]]+this[[:space:]]+point[[:space:]]+in[[:space:]]+time\b' "'at this point in time' (use 'now')"
check_slop  '\bgoing[[:space:]]+forward\b'                 "'going forward' (filler)"
check_slop  '\bthat[[:space:]]+being[[:space:]]+said\b'    "'that being said' (filler)"
check_slop  '\b(very|really|quite)[[:space:]]+(unique|special)\b' "'very/really/quite + unique/special'"

# ============================================================
# CTA presence
# ============================================================

CTA_COUNT=$(grep -ciE '\[.*\]|\*\*(start|get|try|see|book|read|download|sign[[:space:]]+up|subscribe|buy|order|claim|join|watch|create|connect|start[[:space:]]+free|talk[[:space:]]+to)[^*]*\*\*' "$FILE" || true)
if [ "$CTA_COUNT" -lt 1 ]; then
  warn "no clear CTA found — every asset needs at least one"
fi

# ============================================================
# Summary
# ============================================================

echo ""
echo "Word count: $WORD_COUNT"
echo "Summary: $PASS PASS, $WARN WARN, $FAIL FAIL"
echo ""
echo "Next steps:"
echo "  - Address every FAIL before sign-off"
echo "  - Review every WARN; resolve where possible"
echo "  - Run final humanizer pass before ship"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
