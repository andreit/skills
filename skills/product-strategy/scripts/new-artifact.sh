#!/usr/bin/env sh
# new-artifact.sh — scaffold a PM artifact from the bundled templates.
#
# Usage:
#   scripts/new-artifact.sh <kind> [name]
#
# kind ∈ vision | strategy | okrs | north-star | kpi-tree | jtbd |
#        interview | ost | assessment | canvas | vpc | positioning |
#        gtm | competitive | sunset | pricing | build-vs-buy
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
  vision         → Product vision memo            (assets/vision-memo.md)
  strategy       → Strategy memo (Rumelt kernel)  (assets/strategy-memo.md)
  okrs           → Quarterly OKRs                 (assets/okrs-quarterly.md)
  north-star     → North Star Metric              (assets/north-star.md)
  kpi-tree       → KPI tree                       (assets/kpi-tree.md)
  jtbd           → JTBD job statement             (assets/jtbd-job-statement.md)
  interview      → Customer interview plan        (assets/interview-plan.md)
  ost            → Opportunity Solution Tree      (assets/opportunity-solution-tree.md)
  assessment     → Opportunity assessment (Cagan) (assets/opportunity-assessment.md)
  canvas         → Lean Canvas (Maurya)           (assets/lean-canvas.md)
  vpc            → Value Proposition Canvas       (assets/value-proposition-canvas.md)
  positioning    → Positioning (Moore + Dunford)  (assets/positioning.md)
  gtm            → GTM brief                      (assets/gtm-brief.md)
  competitive    → Competitive teardown           (assets/competitive-teardown.md)
  sunset         → Sunset / EOL memo              (assets/sunset-memo.md)
  pricing        → Pricing frame                  (assets/pricing-frame.md)
  build-vs-buy   → Build-vs-buy-vs-partner memo   (assets/build-vs-buy.md)

Examples:
  $0 vision "Acme Analytics"
  $0 okrs "growth team Q3"
  $0 ost "increase activation"
EOF
  exit 2
}

[ $# -ge 1 ] || usage
KIND="$1"
NAME="${2:-}"

# Locate this script's directory so we can find assets/ alongside it.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
ASSETS="$SCRIPT_DIR/../assets"

case "$KIND" in
  vision)       SRC="$ASSETS/vision-memo.md"               ; STEM="vision";        HEADER_TOKEN="<Product> vision";;
  strategy)     SRC="$ASSETS/strategy-memo.md"             ; STEM="strategy";      HEADER_TOKEN="<Product> strategy — <quarter / period>";;
  okrs)         SRC="$ASSETS/okrs-quarterly.md"            ; STEM="okrs";          HEADER_TOKEN="OKRs — <team> — <quarter>";;
  north-star)   SRC="$ASSETS/north-star.md"                ; STEM="north-star";    HEADER_TOKEN="North Star Metric — <product>";;
  kpi-tree)     SRC="$ASSETS/kpi-tree.md"                  ; STEM="kpi-tree";      HEADER_TOKEN="KPI tree — <product>";;
  jtbd)         SRC="$ASSETS/jtbd-job-statement.md"        ; STEM="jtbd";          HEADER_TOKEN="JTBD: <product / feature>";;
  interview)    SRC="$ASSETS/interview-plan.md"            ; STEM="interview-plan";HEADER_TOKEN="Customer interview plan — <topic>";;
  ost)          SRC="$ASSETS/opportunity-solution-tree.md" ; STEM="ost";           HEADER_TOKEN="Opportunity Solution Tree — <outcome>";;
  assessment)   SRC="$ASSETS/opportunity-assessment.md"    ; STEM="assessment";    HEADER_TOKEN="Opportunity assessment — <feature / product>";;
  canvas)       SRC="$ASSETS/lean-canvas.md"               ; STEM="lean-canvas";   HEADER_TOKEN="Lean Canvas — <product / business model>";;
  vpc)          SRC="$ASSETS/value-proposition-canvas.md"  ; STEM="vpc";           HEADER_TOKEN="Value Proposition Canvas — <product / segment>";;
  positioning)  SRC="$ASSETS/positioning.md"               ; STEM="positioning";   HEADER_TOKEN="Positioning — <product>";;
  gtm)          SRC="$ASSETS/gtm-brief.md"                 ; STEM="gtm";           HEADER_TOKEN="GTM brief — <feature / product>";;
  competitive)  SRC="$ASSETS/competitive-teardown.md"      ; STEM="competitive";   HEADER_TOKEN="Competitive teardown — <competitor name>";;
  sunset)       SRC="$ASSETS/sunset-memo.md"               ; STEM="sunset";        HEADER_TOKEN="Sunset memo — <feature / product>";;
  pricing)      SRC="$ASSETS/pricing-frame.md"             ; STEM="pricing";       HEADER_TOKEN="Pricing frame — <product / feature / change>";;
  build-vs-buy) SRC="$ASSETS/build-vs-buy.md"              ; STEM="build-vs-buy";  HEADER_TOKEN="Build-vs-buy-vs-partner — <capability needed>";;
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
  # Slugify: lowercase, spaces/underscores → '-', drop non-[a-z0-9-]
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
  # Escape sed-special chars in the replacement.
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
