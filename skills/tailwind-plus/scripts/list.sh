#!/usr/bin/env sh
# list.sh — print the catalog tree for a Tailwind Plus surface.
#
# Usage: list.sh <surface> [--root <path>]
#   surface: marketing | application-ui | ecommerce | catalyst | templates
set -eu

SURFACE=""
ROOT_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT_ARG="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 <marketing|application-ui|ecommerce|catalyst|templates> [--root <path>]"; exit 0 ;;
    -*) echo "error: unknown flag '$1'" >&2; exit 2 ;;
    *) SURFACE="$1"; shift ;;
  esac
done

[ -n "$SURFACE" ] || { echo "error: surface required" >&2; exit 2; }

HERE="$(cd "$(dirname "$0")" && pwd)"
if [ -n "$ROOT_ARG" ]; then
  ROOT="$("$HERE/resolve-root.sh" --root "$ROOT_ARG")"
else
  ROOT="$("$HERE/resolve-root.sh")"
fi

case "$SURFACE" in
  marketing)      DIR="$ROOT/ui-blocks/marketing-v4/react" ;;
  application-ui) DIR="$ROOT/ui-blocks/application-ui-v4/react" ;;
  ecommerce)      DIR="$ROOT/ui-blocks/ecommerce-v4/react" ;;
  catalyst)       DIR="$ROOT/ui-kit/catalyst-ui-kit/typescript" ;;
  templates)      DIR="$ROOT/templates" ;;
  *) echo "error: unknown surface '$SURFACE'" >&2; exit 2 ;;
esac

[ -d "$DIR" ] || { echo "error: $DIR not found" >&2; exit 1; }

# Two-level listing keeps output manageable.
find "$DIR" -maxdepth 2 -mindepth 1 \( -type d -o -type f \) \
  | sed "s|^$DIR/||" \
  | sort
