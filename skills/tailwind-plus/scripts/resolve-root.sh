#!/usr/bin/env sh
# resolve-root.sh — locate the Tailwind Plus asset root on disk.
#
# Usage: resolve-root.sh [--root <path>]
# Prints absolute path to stdout on success. Exits non-zero with an error on stderr otherwise.
set -eu

ROOT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-}"; shift 2 ;;
    -h|--help)
      cat <<EOF
Usage: $0 [--root <path>]

Resolution order:
  1. --root <path> argument
  2. \$TAILWIND_PLUS_ROOT
  3. ~/Projects/tailwind-plus
  4. ~/tailwind-plus
EOF
      exit 0 ;;
    *) echo "error: unknown argument '$1'" >&2; exit 2 ;;
  esac
done

candidates="${ROOT:-} ${TAILWIND_PLUS_ROOT:-} $HOME/Projects/tailwind-plus $HOME/tailwind-plus"

for c in $candidates; do
  [ -z "$c" ] && continue
  if [ -d "$c/ui-blocks" ] || [ -d "$c/ui-kit" ] || [ -d "$c/templates" ]; then
    printf '%s\n' "$c"
    exit 0
  fi
done

echo "error: could not locate a Tailwind Plus root (looked at: $candidates)" >&2
echo "hint: pass --root <path> or set TAILWIND_PLUS_ROOT" >&2
exit 1
