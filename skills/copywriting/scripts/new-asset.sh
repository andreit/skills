#!/usr/bin/env sh
# new-asset.sh — scaffold a copywriting asset from the bundled templates.
#
# Usage:
#   scripts/new-asset.sh <kind> [name]
#
# kind ∈ brief | landing | hero | pricing | email-cold | email-lc | subjects |
#        ad-google | ad-meta | ad-linkedin | ad-x | ad-tiktok |
#        tagline | naming-brief | name | microcopy | aso | pr |
#        case | sales | sequence | voc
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
  brief         → Copy brief                      (assets/copy-brief.md)
  landing       → Landing page                    (assets/landing-page.md)
  hero          → Hero section only               (assets/hero-section.md)
  pricing       → Pricing page                    (assets/pricing-page.md)
  email-cold    → Cold email                      (assets/email-cold.md)
  email-lc      → Lifecycle email                 (assets/email-lifecycle.md)
  subjects      → Email subject lines             (assets/email-subject-lines.md)
  ad-google     → Google Search ad (RSA)          (assets/ad-google-search.md)
  ad-meta       → Meta ad (FB + Instagram)        (assets/ad-meta.md)
  ad-linkedin   → LinkedIn ad                     (assets/ad-linkedin.md)
  ad-x          → X (Twitter) ad                  (assets/ad-x.md)
  ad-tiktok     → TikTok ad script                (assets/ad-tiktok-script.md)
  tagline       → Tagline candidates              (assets/tagline.md)
  naming-brief  → Naming brief                    (assets/naming-brief.md)
  name          → Product / feature name workflow (assets/product-name.md)
  microcopy     → Microcopy / UX writing          (assets/microcopy.md)
  aso           → App store listing               (assets/app-store-listing.md)
  pr            → Press release                   (assets/press-release.md)
  case          → Case study                      (assets/case-study.md)
  sales         → Long-form sales page            (assets/sales-page.md)
  sequence      → Cold outbound sequence          (assets/cold-outbound-sequence.md)
  voc           → VoC source inventory            (assets/voc-source-inventory.md)

Examples:
  $0 brief "Q3 pricing page rewrite"
  $0 landing "AWS cost LP"
  $0 email-cold "CTO outreach March"
EOF
  exit 2
}

[ $# -ge 1 ] || usage
KIND="$1"
NAME="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
ASSETS="$SCRIPT_DIR/../assets"

case "$KIND" in
  brief)        SRC="$ASSETS/copy-brief.md"               ; STEM="brief";        HEADER_TOKEN="Copy brief — <asset name>";;
  landing)      SRC="$ASSETS/landing-page.md"             ; STEM="landing";      HEADER_TOKEN="Landing page — <page name>";;
  hero)         SRC="$ASSETS/hero-section.md"             ; STEM="hero";         HEADER_TOKEN="Hero section — <page name>";;
  pricing)      SRC="$ASSETS/pricing-page.md"             ; STEM="pricing";      HEADER_TOKEN="Pricing page — <product name>";;
  email-cold)   SRC="$ASSETS/email-cold.md"               ; STEM="email-cold";   HEADER_TOKEN="Cold email — <campaign name>";;
  email-lc)     SRC="$ASSETS/email-lifecycle.md"          ; STEM="email-lc";     HEADER_TOKEN="Lifecycle email — <email name>";;
  subjects)     SRC="$ASSETS/email-subject-lines.md"      ; STEM="subjects";     HEADER_TOKEN="Email subject lines — <campaign name>";;
  ad-google)    SRC="$ASSETS/ad-google-search.md"         ; STEM="ad-google";    HEADER_TOKEN="Google Search ad (Responsive Search Ad — RSA)";;
  ad-meta)      SRC="$ASSETS/ad-meta.md"                  ; STEM="ad-meta";      HEADER_TOKEN="Meta ad (Facebook + Instagram)";;
  ad-linkedin)  SRC="$ASSETS/ad-linkedin.md"              ; STEM="ad-linkedin";  HEADER_TOKEN="LinkedIn ad";;
  ad-x)         SRC="$ASSETS/ad-x.md"                     ; STEM="ad-x";         HEADER_TOKEN="X (Twitter) ad";;
  ad-tiktok)    SRC="$ASSETS/ad-tiktok-script.md"         ; STEM="ad-tiktok";    HEADER_TOKEN="TikTok ad script";;
  tagline)      SRC="$ASSETS/tagline.md"                  ; STEM="tagline";      HEADER_TOKEN="Tagline — <brand or product>";;
  naming-brief) SRC="$ASSETS/naming-brief.md"             ; STEM="naming-brief"; HEADER_TOKEN="Naming brief — <product / feature / company>";;
  name)         SRC="$ASSETS/product-name.md"             ; STEM="name";         HEADER_TOKEN="Product name — <product / feature>";;
  microcopy)    SRC="$ASSETS/microcopy.md"                ; STEM="microcopy";    HEADER_TOKEN="Microcopy — <feature / screen / flow>";;
  aso)          SRC="$ASSETS/app-store-listing.md"        ; STEM="aso";          HEADER_TOKEN="App Store Listing (ASO copy)";;
  pr)           SRC="$ASSETS/press-release.md"            ; STEM="pr";           HEADER_TOKEN="Press release";;
  case)         SRC="$ASSETS/case-study.md"               ; STEM="case";         HEADER_TOKEN="Case study — <Customer name>";;
  sales)        SRC="$ASSETS/sales-page.md"               ; STEM="sales";        HEADER_TOKEN="Sales page — <product name>";;
  sequence)     SRC="$ASSETS/cold-outbound-sequence.md"   ; STEM="sequence";     HEADER_TOKEN="Cold outbound sequence — <campaign name>";;
  voc)          SRC="$ASSETS/voc-source-inventory.md"     ; STEM="voc";          HEADER_TOKEN="VoC source inventory — <segment or audience>";;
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
