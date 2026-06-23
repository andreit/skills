#!/usr/bin/env sh
# new-artifact.sh — scaffold a market-research artifact from the bundled templates.
#
# Usage:
#   scripts/new-artifact.sh <kind> [name]
#
# kind ∈ brief | guide | screener | survey | ua | seg | competitor |
#        concept | pack | brand | pricing-vw | pricing-gg |
#        pricing-conjoint | maxdiff | adcopy | nps | topline | report
#
# name is optional; if given, it becomes the output filename stem and is
# inserted as a "# <Title>" header in place of the template's placeholder.
#
# Writes the new file into the current working directory.

set -eu

usage() {
  cat >&2 <<EOF
Usage: $0 <kind> [name]

Kinds:
  brief             → Research brief                  (assets/research-brief.md)
  guide             → Discussion guide (qual)         (assets/discussion-guide.md)
  screener          → Recruit screener                (assets/screener.md)
  survey            → Survey questionnaire            (assets/survey-questionnaire.md)
  ua                → Usage & Attitudes               (assets/usage-and-attitudes.md)
  seg               → Segmentation plan               (assets/segmentation-plan.md)
  competitor        → Competitor landscape            (assets/competitor-landscape.md)
  concept           → Concept test                    (assets/concept-test.md)
  pack              → Pack / claim test               (assets/pack-test.md)
  brand             → Brand tracker                   (assets/brand-tracker.md)
  pricing-vw        → Van Westendorp PSM              (assets/pricing-vw.md)
  pricing-gg        → Gabor-Granger                   (assets/pricing-gabor-granger.md)
  pricing-conjoint  → Choice-based conjoint           (assets/pricing-conjoint.md)
  maxdiff           → MaxDiff feature ranking         (assets/feature-maxdiff.md)
  adcopy            → Ad copy / concept test          (assets/ad-copy-test.md)
  nps               → NPS / CSAT / CES program        (assets/nps-csat-program.md)
  topline           → Top-line report                 (assets/top-line-report.md)
  report            → Full research report            (assets/full-research-report.md)

Examples:
  $0 brief "Acme Q3 U&A"
  $0 survey "subscriber pricing test"
  $0 brand "Acme global tracker"
EOF
  exit 2
}

[ $# -ge 1 ] || usage
KIND="$1"
NAME="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
ASSETS="$SCRIPT_DIR/../assets"

case "$KIND" in
  brief)            SRC="$ASSETS/research-brief.md"          ; STEM="brief";       HEADER_TOKEN="Research brief — <study name>";;
  guide)            SRC="$ASSETS/discussion-guide.md"        ; STEM="guide";       HEADER_TOKEN="Discussion guide — <topic>";;
  screener)         SRC="$ASSETS/screener.md"                ; STEM="screener";    HEADER_TOKEN="Screener — <study name>";;
  survey)           SRC="$ASSETS/survey-questionnaire.md"    ; STEM="survey";      HEADER_TOKEN="Survey questionnaire — <study name>";;
  ua)               SRC="$ASSETS/usage-and-attitudes.md"     ; STEM="ua";          HEADER_TOKEN="Usage & Attitudes — <category>";;
  seg)              SRC="$ASSETS/segmentation-plan.md"       ; STEM="seg";         HEADER_TOKEN="Segmentation plan — <market>";;
  competitor)       SRC="$ASSETS/competitor-landscape.md"    ; STEM="competitor";  HEADER_TOKEN="Competitor landscape — <category>";;
  concept)          SRC="$ASSETS/concept-test.md"            ; STEM="concept";     HEADER_TOKEN="Concept test — <concept name>";;
  pack)             SRC="$ASSETS/pack-test.md"               ; STEM="pack";        HEADER_TOKEN="Pack test — <product / SKU>";;
  brand)            SRC="$ASSETS/brand-tracker.md"           ; STEM="brand";       HEADER_TOKEN="Brand tracker — <brand>";;
  pricing-vw)       SRC="$ASSETS/pricing-vw.md"              ; STEM="pricing-vw";  HEADER_TOKEN="Pricing — Van Westendorp PSM — <product>";;
  pricing-gg)       SRC="$ASSETS/pricing-gabor-granger.md"   ; STEM="pricing-gg";  HEADER_TOKEN="Pricing — Gabor-Granger — <product>";;
  pricing-conjoint) SRC="$ASSETS/pricing-conjoint.md"        ; STEM="conjoint";    HEADER_TOKEN="Pricing — Choice-based conjoint — <product>";;
  maxdiff)          SRC="$ASSETS/feature-maxdiff.md"         ; STEM="maxdiff";     HEADER_TOKEN="MaxDiff — <feature list>";;
  adcopy)           SRC="$ASSETS/ad-copy-test.md"            ; STEM="adcopy";      HEADER_TOKEN="Ad copy test — <campaign>";;
  nps)              SRC="$ASSETS/nps-csat-program.md"        ; STEM="nps";         HEADER_TOKEN="NPS / CSAT / CES program — <brand>";;
  topline)          SRC="$ASSETS/top-line-report.md"         ; STEM="topline";     HEADER_TOKEN="Top-line — <study name>";;
  report)           SRC="$ASSETS/full-research-report.md"    ; STEM="report";      HEADER_TOKEN="Research report — <study name>";;
  *)
    echo "error: unknown kind '$KIND'" >&2
    usage
    ;;
esac

if [ ! -f "$SRC" ]; then
  echo "error: template not found at $SRC" >&2
  exit 1
fi

# Compute output filename
if [ -n "$NAME" ]; then
  SLUG=$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]' | tr ' _' '--' | tr -cd 'a-z0-9-')
  OUT="${STEM}-${SLUG}.md"
else
  OUT="${STEM}.md"
fi

if [ -e "$OUT" ]; then
  echo "error: $OUT already exists in $(pwd); refusing to overwrite" >&2
  exit 1
fi

# Substitute the header token with the provided name (best-effort).
if [ -n "$NAME" ]; then
  TMP=$(mktemp)
  REPL=$(printf '%s' "$NAME" | sed 's/[\/&]/\\&/g')
  sed "s/$(printf '%s' "$HEADER_TOKEN" | sed 's/[][\/.*^$&]/\\&/g')/$REPL/" "$SRC" > "$TMP"
  mv "$TMP" "$OUT"
else
  cp "$SRC" "$OUT"
fi

echo "Created: $OUT"
echo "Template: $(basename "$SRC")"
echo ""
echo "Next: open $OUT and fill in the bracketed placeholders."
