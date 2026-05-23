#!/usr/bin/env sh
# find.sh — search Tailwind Plus UI Blocks + Catalyst by filename keyword.
#
# Usage: find.sh <keyword> [--root <path>] [--ext jsx|tsx|all]
# Prints matching file paths, grouped by surface.
set -eu

KEYWORD=""
ROOT_ARG=""
EXT="all"

while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG="$2"; shift 2 ;;
    --ext)  EXT="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 <keyword> [--root <path>] [--ext jsx|tsx|all]"; exit 0 ;;
    -*) echo "error: unknown flag '$1'" >&2; exit 2 ;;
    *)
      if [ -z "$KEYWORD" ]; then KEYWORD="$1"; else
        echo "error: unexpected arg '$1'" >&2; exit 2
      fi
      shift ;;
  esac
done

[ -n "$KEYWORD" ] || { echo "error: <keyword> required" >&2; exit 2; }

HERE="$(cd "$(dirname "$0")" && pwd)"
if [ -n "$ROOT_ARG" ]; then
  ROOT="$("$HERE/resolve-root.sh" --root "$ROOT_ARG")"
else
  ROOT="$("$HERE/resolve-root.sh")"
fi

case "$EXT" in
  jsx) PATTERN='*.jsx' ;;
  tsx) PATTERN='*.tsx' ;;
  all) PATTERN='*' ;;
  *) echo "error: --ext must be jsx|tsx|all" >&2; exit 2 ;;
esac

search() {
  label="$1"; dir="$2"
  [ -d "$dir" ] || return 0
  matches="$(find "$dir" -type f -iname "$PATTERN" -ipath "*${KEYWORD}*" 2>/dev/null | sort)"
  if [ -n "$matches" ]; then
    printf '\n== %s ==\n' "$label"
    printf '%s\n' "$matches"
  fi
}

search "UI Blocks · marketing (React)"      "$ROOT/ui-blocks/marketing-v4/react"
search "UI Blocks · application-ui (React)" "$ROOT/ui-blocks/application-ui-v4/react"
search "UI Blocks · ecommerce (React)"      "$ROOT/ui-blocks/ecommerce-v4/react"
search "Catalyst UI Kit (TypeScript)"       "$ROOT/ui-kit/catalyst-ui-kit/typescript"
