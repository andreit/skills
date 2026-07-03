#!/usr/bin/env sh
# validate.sh — validate a Mermaid diagram without shipping a bad one.
#
# Usage:
#   scripts/validate.sh path/to/diagram.mmd
#   scripts/validate.sh path/to/doc.md              # extracts every ```mermaid block
#   cat diagram.mmd | scripts/validate.sh -         # reads stdin
#   scripts/validate.sh -c "flowchart LR\n A --> B" # inline source
#
# Strategy (fail-fast, first working method wins):
#   1) local mmdc            — fastest, best error messages
#   2) npx mmdc              — one-time download if npm is available
#   3) kroki.io HTTP POST    — no local dependencies; requires curl
#
# Exit codes:
#   0 = valid
#   1 = invalid (parser error printed)
#   2 = usage error / no validator available
#
# WSL quirk: uses `-i -` not /dev/stdin for stdin input.

set -eu

usage() {
  cat >&2 <<'EOF'
Usage: validate.sh <file> | <file>.md | - | -c "<mermaid source>"

Options:
  <file>          Path to .mmd, .mermaid, or .md (extracts fenced blocks)
  -               Read Mermaid source from stdin
  -c "<source>"   Inline Mermaid source (single argument)

Exit codes:
  0  valid
  1  invalid (parser error printed)
  2  usage error or no validator available
EOF
  exit 2
}

[ $# -ge 1 ] || usage

# ---------- collect diagrams into a working dir ----------
WORKDIR=$(mktemp -d 2>/dev/null || mktemp -d -t mermaid-validate)
trap 'rm -rf "$WORKDIR"' EXIT INT TERM

extract_blocks() {
  # Extract every ```mermaid ... ``` block from a Markdown file
  # into separate .mmd files. Uses awk for POSIX portability.
  file="$1"
  out_dir="$2"
  awk -v out="$out_dir" '
    /^```mermaid/ {
      in_block = 1
      count++
      out_file = out "/block-" count ".mmd"
      next
    }
    /^```/ && in_block {
      in_block = 0
      close(out_file)
      next
    }
    in_block {
      print >> out_file
    }
  ' "$file"
  # Return count via echo
  find "$out_dir" -maxdepth 1 -name "block-*.mmd" -type f | wc -l | tr -d ' '
}

# Parse argument
case "$1" in
  -c)
    [ $# -ge 2 ] || usage
    printf '%s\n' "$2" > "$WORKDIR/input.mmd"
    ;;
  -)
    cat > "$WORKDIR/input.mmd"
    ;;
  -h|--help)
    usage
    ;;
  *)
    [ -f "$1" ] || { echo "error: file not found: $1" >&2; exit 2; }
    # If it looks like Markdown, extract fenced blocks
    case "$1" in
      *.md|*.markdown|*.mdx)
        COUNT=$(extract_blocks "$1" "$WORKDIR")
        if [ "$COUNT" = "0" ]; then
          echo "warning: no \`\`\`mermaid blocks found in $1" >&2
          exit 0
        fi
        ;;
      *)
        cp "$1" "$WORKDIR/input.mmd"
        ;;
    esac
    ;;
esac

# ---------- pick a validator ----------
VALIDATOR=""
if command -v mmdc >/dev/null 2>&1; then
  VALIDATOR="mmdc"
elif command -v npx >/dev/null 2>&1; then
  VALIDATOR="npx"
elif command -v curl >/dev/null 2>&1; then
  VALIDATOR="kroki"
else
  cat >&2 <<'EOF'
error: no validator available. Install one of:
  - mmdc:   npm install -g @mermaid-js/mermaid-cli
  - npx:    (ships with npm)
  - curl:   for kroki.io fallback (requires internet)
EOF
  exit 2
fi

# ---------- validate each diagram ----------
FAILED=0
TOTAL=0

validate_one_mmdc() {
  input="$1"
  # -q quiet, don't need the output. Use /dev/null on macOS/Linux.
  # Use temp output because mmdc requires -o.
  err_file="$WORKDIR/err-$$.log"
  if mmdc -i "$input" -o "$WORKDIR/out.svg" -q 2> "$err_file" >/dev/null; then
    return 0
  else
    cat "$err_file" >&2
    return 1
  fi
}

validate_one_npx() {
  input="$1"
  err_file="$WORKDIR/err-$$.log"
  if npx -y -p @mermaid-js/mermaid-cli mmdc -i "$input" -o "$WORKDIR/out.svg" -q 2> "$err_file" >/dev/null; then
    return 0
  else
    cat "$err_file" >&2
    return 1
  fi
}

# URL-safe base64 (POSIX-portable)
url_safe_b64() {
  # Reads binary from stdin, prints urlsafe-base64 to stdout.
  # macOS `base64` and GNU `base64` differ; both accept stdin, both output
  # standard base64. We tr the alphabet and strip padding.
  base64 | tr -d '\n' | tr '+/' '-_' | tr -d '='
}

validate_one_kroki() {
  input="$1"
  # kroki POST endpoint: /mermaid/svg
  # Successful validation returns 200 with SVG body; failure returns 400 with error text.
  err_file="$WORKDIR/err-$$.log"
  http_code=$(curl -sS -o "$WORKDIR/kroki-out" -w "%{http_code}" \
      -X POST -H "Content-Type: text/plain" \
      --data-binary "@$input" \
      https://kroki.io/mermaid/svg 2> "$err_file" || echo "000")
  case "$http_code" in
    200) return 0 ;;
    *)
      echo "kroki.io returned HTTP $http_code:" >&2
      # Response body usually has the parser error
      cat "$WORKDIR/kroki-out" >&2 2>/dev/null || true
      cat "$err_file" >&2 2>/dev/null || true
      return 1
      ;;
  esac
}

# Iterate over all .mmd files in the workdir (either 1 or many)
for input_file in "$WORKDIR"/input.mmd "$WORKDIR"/block-*.mmd; do
  [ -f "$input_file" ] || continue
  TOTAL=$((TOTAL + 1))
  base=$(basename "$input_file")
  echo "==> validating $base" >&2

  case "$VALIDATOR" in
    mmdc)  validate_one_mmdc "$input_file"  || FAILED=$((FAILED + 1)) ;;
    npx)   validate_one_npx "$input_file"   || FAILED=$((FAILED + 1)) ;;
    kroki) validate_one_kroki "$input_file" || FAILED=$((FAILED + 1)) ;;
  esac
done

echo "" >&2
if [ "$FAILED" -gt 0 ]; then
  echo "validate: $FAILED of $TOTAL diagram(s) failed (validator: $VALIDATOR)" >&2
  exit 1
fi
echo "validate: all $TOTAL diagram(s) valid (validator: $VALIDATOR)" >&2
exit 0
