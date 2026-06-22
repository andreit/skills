#!/usr/bin/env sh
# new-artifact.sh — scaffold a PO artifact from the bundled templates.
#
# Usage:
#   scripts/new-artifact.sh <kind> [name]
#
# kind ∈ prd | prd-full | story | epic | ac | dor | dod | backlog | roadmap | handoff
# name is optional; if given, it becomes the output filename stem and is
# inserted as a "# <Title>" header in place of the template's placeholder.
#
# Writes the new file into the current working directory.

set -eu

usage() {
  cat >&2 <<EOF
Usage: $0 <kind> [name]

Kinds:
  prd        → PRD one-pager      (assets/prd-one-pager.md)
  prd-full   → Full PRD           (assets/prd-full.md)
  story      → User story         (assets/user-story.md)
  epic       → Epic               (assets/epic.md)
  ac         → Acceptance criteria (assets/acceptance-criteria-gherkin.md)
  dor        → Definition of Ready (assets/definition-of-ready.md)
  dod        → Definition of Done  (assets/definition-of-done.md)
  backlog    → Ranked backlog     (assets/backlog.md)
  roadmap    → Now/Next/Later roadmap (assets/roadmap-now-next-later.md)
  handoff    → Handoff brief       (assets/handoff-brief.md)

Examples:
  $0 prd "self-serve cancellation"
  $0 story
  $0 ac "filter-staffing-report"
EOF
  exit 2
}

[ $# -ge 1 ] || usage
KIND="$1"
NAME="${2:-}"

# Locate this script's directory so we can find assets/ alongside it.
# Works whether the skill is installed as a symlink or in-place.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
ASSETS="$SCRIPT_DIR/../assets"

case "$KIND" in
  prd)      SRC="$ASSETS/prd-one-pager.md"            ; STEM="prd"; HEADER_TOKEN="<Feature name>";;
  prd-full) SRC="$ASSETS/prd-full.md"                 ; STEM="prd-full"; HEADER_TOKEN="<Feature name>";;
  story)    SRC="$ASSETS/user-story.md"               ; STEM="story"; HEADER_TOKEN="<Story title — verb + object, 5–8 words>";;
  epic)     SRC="$ASSETS/epic.md"                     ; STEM="epic"; HEADER_TOKEN="<epic title — outcome-driven, not feature-driven>";;
  ac)       SRC="$ASSETS/acceptance-criteria-gherkin.md"; STEM="ac"; HEADER_TOKEN="<story title>";;
  dor)      SRC="$ASSETS/definition-of-ready.md"      ; STEM="definition-of-ready"; HEADER_TOKEN="<team / product>";;
  dod)      SRC="$ASSETS/definition-of-done.md"       ; STEM="definition-of-done"; HEADER_TOKEN="<team / product>";;
  backlog)  SRC="$ASSETS/backlog.md"                  ; STEM="backlog"; HEADER_TOKEN="<product / team>";;
  roadmap)  SRC="$ASSETS/roadmap-now-next-later.md"   ; STEM="roadmap"; HEADER_TOKEN="<product / team>";;
  handoff)  SRC="$ASSETS/handoff-brief.md"            ; STEM="handoff"; HEADER_TOKEN="<story title>";;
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

# Substitute the header token with the provided name (best-effort; the
# templates remain valid Markdown if no name is given). Falls back to a
# plain copy on POSIX systems where sed -i differs across platforms.
if [ -n "$NAME" ]; then
  # Use a tmp file to avoid sed -i portability quirks.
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
