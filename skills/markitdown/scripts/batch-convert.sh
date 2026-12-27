#!/usr/bin/env sh
# batch-convert.sh — convert every matching file in an input directory to
# Markdown in an output directory using the `markitdown` CLI.
#
# Usage:
#   batch-convert.sh <input-dir> <output-dir> [glob] [-- markitdown-args...]
#
# Examples:
#   batch-convert.sh ./pdfs ./out '*.pdf'
#   batch-convert.sh ./docs ./out '*.docx'
#   batch-convert.sh ./mixed ./out '*' -- -x pdf
#   batch-convert.sh ./scans ./out '*.pdf' -- -d -e https://<resource>.cognitiveservices.azure.com/
#
# Notes:
#   - Skips files whose .md output is newer than the source (idempotent re-runs).
#   - Preserves the source filename stem (foo.pdf → foo.md).
#   - Continues on per-file failure; exits non-zero if any single conversion fails.
#   - Requires `markitdown` on PATH. Install: pip install 'markitdown[all]==0.1.10'.

set -u

usage() {
  sed -n '2,19p' "$0" >&2
  exit 2
}

[ $# -ge 2 ] || usage

IN_DIR="$1"; shift
OUT_DIR="$1"; shift

GLOB="*"
if [ $# -gt 0 ] && [ "$1" != "--" ]; then
  GLOB="$1"; shift
fi

# Anything past `--` becomes extra args to markitdown.
EXTRA_ARGS=""
if [ $# -gt 0 ] && [ "$1" = "--" ]; then
  shift
  EXTRA_ARGS="$*"
fi

[ -d "$IN_DIR" ] || { echo "error: input dir not found: $IN_DIR" >&2; exit 1; }
command -v markitdown >/dev/null 2>&1 || {
  echo "error: markitdown not on PATH (install: pip install 'markitdown[all]==0.1.10')" >&2
  exit 1
}

mkdir -p "$OUT_DIR"

# Stream the find results through a single shell pipeline. We track counters
# in a temp file so they survive the subshell created by the pipe.
TMP=$(mktemp -t markitdown-batch.XXXXXX)
trap 'rm -f "$TMP"' EXIT
printf '0 0 0\n' > "$TMP"   # converted skipped failed

find "$IN_DIR" -type f -name "$GLOB" -print | while IFS= read -r src; do
  base="${src##*/}"
  stem="${base%.*}"
  dst="$OUT_DIR/$stem.md"

  read converted skipped failed < "$TMP"

  # Skip if dst is newer than src (cheap rebuild)
  if [ -f "$dst" ] && [ "$dst" -nt "$src" ]; then
    skipped=$((skipped + 1))
    printf '%s %s %s\n' "$converted" "$skipped" "$failed" > "$TMP"
    continue
  fi

  printf 'convert: %s -> %s\n' "$src" "$dst"
  # shellcheck disable=SC2086
  if markitdown $EXTRA_ARGS "$src" -o "$dst"; then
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
