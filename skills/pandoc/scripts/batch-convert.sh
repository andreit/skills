#!/usr/bin/env sh
# batch-convert.sh — convert every matching file in an input directory using
# the `pandoc` CLI.
#
# Usage:
#   batch-convert.sh <input-dir> <output-dir> [glob] [-- pandoc-args...]
#
# The output file extension is inferred from the pandoc args (`-t <fmt>` or
# `-o <file>` if you template it) or defaults to the source extension swapped
# with the target. By default it converts to `.html`; pass `-- -t docx -s` to
# go to DOCX, etc.
#
# Examples:
#   # Markdown -> HTML
#   batch-convert.sh ./notes ./out '*.md' -- -s
#
#   # Markdown -> DOCX with a reference doc
#   batch-convert.sh ./notes ./out '*.md' -- -t docx --reference-doc=./style.docx
#
#   # Markdown -> PDF via xelatex
#   batch-convert.sh ./notes ./out '*.md' -- --pdf-engine=xelatex -V geometry:margin=1in
#
#   # DOCX -> Markdown, extracting media into per-file media dirs
#   batch-convert.sh ./word ./md '*.docx' -- --extract-media=./media --wrap=none -t markdown
#
#   # HTML -> Markdown
#   batch-convert.sh ./html ./md '*.html' -- -f html-native_divs-native_spans -t markdown
#
# Notes:
#   - Skips files whose output is newer than the source (idempotent re-runs).
#   - Output filename = <stem><.target-ext>; stem preserved, extension swapped.
#   - Target extension auto-detected from `-t FMT` in extra args; defaults to .html.
#   - Continues on per-file failure; exits non-zero if any single conversion fails.
#   - Requires `pandoc` on PATH.

set -u

usage() {
  sed -n '2,30p' "$0" >&2
  exit 2
}

[ $# -ge 2 ] || usage

IN_DIR="$1"; shift
OUT_DIR="$1"; shift

GLOB="*"
if [ $# -gt 0 ] && [ "$1" != "--" ]; then
  GLOB="$1"; shift
fi

# Anything past `--` becomes extra args to pandoc.
EXTRA_ARGS=""
if [ $# -gt 0 ] && [ "$1" = "--" ]; then
  shift
  EXTRA_ARGS="$*"
fi

# Determine target extension from -t flag (or default to html).
TARGET_EXT="html"
prev=""
for arg in $EXTRA_ARGS; do
  case "$prev" in
    -t|--to|--write)
      TARGET_EXT="$arg"
      ;;
  esac
  case "$arg" in
    -t=*|--to=*|--write=*)
      TARGET_EXT="${arg#*=}"
      ;;
  esac
  prev="$arg"
done

# Map pandoc writer names to file extensions.
case "$TARGET_EXT" in
  html|html4|html5|chunkedhtml|revealjs|slidy|slideous|s5|dzslides) TARGET_EXT="html" ;;
  latex|beamer) TARGET_EXT="tex" ;;
  markdown|markdown_strict|markdown_phpextra|markdown_mmd|gfm|commonmark|commonmark_x|djot|markua) TARGET_EXT="md" ;;
  plain) TARGET_EXT="txt" ;;
  jats|jats_archiving|jats_publishing|jats_articleauthoring) TARGET_EXT="xml" ;;
  docbook|docbook4|docbook5|tei|opml) TARGET_EXT="xml" ;;
  epub|epub3|epub2) TARGET_EXT="epub" ;;
  ms|man) TARGET_EXT="$TARGET_EXT" ;;
  texinfo) TARGET_EXT="texi" ;;
  context) TARGET_EXT="tex" ;;
  opendocument) TARGET_EXT="xml" ;;
  json|native|xml|csljson|biblatex|bibtex|rtf|asciidoc|asciidoc_legacy|textile|rst|org|muse|haddock|vimdoc|icml|typst|pptx|docx|odt|fb2|ipynb|pdf) ;;
  *) ;;
esac

[ -d "$IN_DIR" ] || { echo "error: input dir not found: $IN_DIR" >&2; exit 1; }
command -v pandoc >/dev/null 2>&1 || {
  echo "error: pandoc not on PATH (install: see https://pandoc.org/installing.html)" >&2
  exit 1
}

mkdir -p "$OUT_DIR"

# Stream find results through one shell pipeline. Counters survive the
# subshell via a tmp file.
TMP=$(mktemp -t pandoc-batch.XXXXXX)
trap 'rm -f "$TMP"' EXIT
printf '0 0 0\n' > "$TMP"   # converted skipped failed

find "$IN_DIR" -type f -name "$GLOB" -print | while IFS= read -r src; do
  base="${src##*/}"
  stem="${base%.*}"
  dst="$OUT_DIR/$stem.$TARGET_EXT"

  read converted skipped failed < "$TMP"

  # Skip if dst is newer than src
  if [ -f "$dst" ] && [ "$dst" -nt "$src" ]; then
    skipped=$((skipped + 1))
    printf '%s %s %s\n' "$converted" "$skipped" "$failed" > "$TMP"
    continue
  fi

  printf 'convert: %s -> %s\n' "$src" "$dst"
  # shellcheck disable=SC2086
  if pandoc $EXTRA_ARGS "$src" -o "$dst"; then
    converted=$((converted + 1))
  else
    echo "  FAILED" >&2
    failed=$((failed + 1))
  fi
  printf '%s %s %s\n' "$converted" "$skipped" "$failed" > "$TMP"
done

read converted skipped failed < "$TMP"
echo ""
printf 'batch: %d converted, %d skipped (up-to-date), %d failed\n' "$converted" "$skipped" "$failed"
[ "$failed" -eq 0 ] || exit 1
