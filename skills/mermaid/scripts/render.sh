#!/usr/bin/env sh
# render.sh — render a Mermaid diagram to SVG / PNG / PDF.
#
# Usage:
#   scripts/render.sh <input.mmd> <output.svg|png|pdf> [--theme <t>] [--bg <color>]
#
# Strategy (first available):
#   1) local mmdc            — full featured, best quality
#   2) npx mmdc              — on-demand, needs npm
#   3) kroki.io (curl POST)  — SVG/PNG only, no PDF, needs internet
#
# Defaults:
#   theme      = default
#   background = transparent (svg/png) or white (pdf; ignored)
#
# Extras:
#   Sets --no-sandbox for Puppeteer if running as root or in a container,
#   using a temp puppeteer-config.json.

set -eu

usage() {
  cat >&2 <<'EOF'
Usage: render.sh <input> <output> [--theme <default|dark|forest|neutral|base>]
                                  [--bg <color-or-transparent>]
                                  [--config <mermaid-config.json>]

  <input>    .mmd or .mermaid file
  <output>   .svg / .png / .pdf (extension picks format)

Options:
  --theme    Built-in theme name (default: default)
  --bg       Background color: transparent | white | #hex (default: transparent)
  --config   Path to a mermaid-config.json for themeVariables / per-diagram opts
EOF
  exit 2
}

[ $# -ge 2 ] || usage

INPUT="$1"
OUTPUT="$2"
shift 2

THEME="default"
BG="transparent"
CONFIG=""

while [ $# -gt 0 ]; do
  case "$1" in
    --theme)  THEME="$2"; shift 2 ;;
    --bg)     BG="$2"; shift 2 ;;
    --config) CONFIG="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "error: unknown option '$1'" >&2; usage ;;
  esac
done

[ -f "$INPUT" ] || { echo "error: input file not found: $INPUT" >&2; exit 2; }

# Determine output format from extension
FMT=""
case "$OUTPUT" in
  *.svg) FMT="svg" ;;
  *.png) FMT="png" ;;
  *.pdf) FMT="pdf" ;;
  *) echo "error: output must end in .svg, .png, or .pdf" >&2; exit 2 ;;
esac

# ---------- Puppeteer sandbox flag when running as root or in container ----------
maybe_puppeteer_config() {
  # Create a temp puppeteer-config.json with --no-sandbox if running as root
  # or if a common container marker is present.
  if [ "$(id -u 2>/dev/null || echo 1000)" = "0" ] || [ -f "/.dockerenv" ] || [ -n "${CI:-}" ]; then
    PUP_CONFIG=$(mktemp -t puppeteer-config.XXXX)
    cat > "$PUP_CONFIG" <<'EOF'
{ "args": ["--no-sandbox", "--disable-setuid-sandbox"] }
EOF
    echo "$PUP_CONFIG"
  fi
}

# ---------- render via mmdc (local or npx) ----------
render_mmdc() {
  cmd="$1"
  shift
  PUP_CFG=$(maybe_puppeteer_config)
  ARGS="-i $INPUT -o $OUTPUT -t $THEME -b $BG"
  [ -n "$CONFIG" ] && ARGS="$ARGS -c $CONFIG"
  [ -n "$PUP_CFG" ] && ARGS="$ARGS -p $PUP_CFG"

  # shellcheck disable=SC2086
  if [ "$cmd" = "npx" ]; then
    npx -y -p @mermaid-js/mermaid-cli mmdc $ARGS
  else
    mmdc $ARGS
  fi
  RC=$?
  [ -n "$PUP_CFG" ] && rm -f "$PUP_CFG"
  return $RC
}

# ---------- render via kroki.io ----------
render_kroki() {
  if [ "$FMT" = "pdf" ]; then
    echo "error: kroki fallback does not support PDF output (use mmdc)." >&2
    return 1
  fi
  echo "note: rendering via kroki.io (mmdc not available)" >&2
  # POST source, get image
  # kroki honors bgColor via a query param on some endpoints; not universal
  http_code=$(curl -sS -o "$OUTPUT" -w "%{http_code}" \
      -X POST -H "Content-Type: text/plain" \
      --data-binary "@$INPUT" \
      "https://kroki.io/mermaid/$FMT")
  case "$http_code" in
    200) echo "wrote: $OUTPUT" >&2; return 0 ;;
    *)
      echo "kroki.io returned HTTP $http_code" >&2
      cat "$OUTPUT" >&2 2>/dev/null || true
      rm -f "$OUTPUT"
      return 1
      ;;
  esac
}

# ---------- dispatch ----------
if command -v mmdc >/dev/null 2>&1; then
  echo "==> rendering with local mmdc (theme=$THEME, bg=$BG)" >&2
  render_mmdc mmdc
elif command -v npx >/dev/null 2>&1; then
  echo "==> rendering with npx mmdc (theme=$THEME, bg=$BG)" >&2
  render_mmdc npx
elif command -v curl >/dev/null 2>&1; then
  render_kroki
else
  cat >&2 <<'EOF'
error: no renderer available. Install one of:
  - mmdc:   npm install -g @mermaid-js/mermaid-cli
  - npx:    (ships with npm)
  - curl:   for kroki.io fallback (SVG/PNG only)
EOF
  exit 2
fi
