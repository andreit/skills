#!/usr/bin/env sh
# uninstall.sh — remove symlinks created by install.sh.
#
# Only removes symlinks that point back into this repo's skills/ directory.
# Regular files and unrelated symlinks are left alone.

set -eu

SCOPE="user"
TARGET_NAME="agents"
DRY_RUN=0
TARGET_DIR=""

usage() {
  cat >&2 <<EOF
Usage: $0 [options]

  --target <t>       agents (default) | claude  (must match the install target)
  --scope <s>        user (default) | project
  --target-dir <p>   Override the install directory (must match the one used at install time).
  --dry-run          Print without removing.
  -h, --help
EOF
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target)     TARGET_NAME="${2:-}"; shift 2 ;;
    --scope)      SCOPE="${2:-}"; shift 2 ;;
    --target-dir) TARGET_DIR="${2:-}"; shift 2 ;;
    --dry-run)    DRY_RUN=1; shift ;;
    -h|--help)    usage 0 ;;
    *) echo "unknown arg: $1" >&2; usage 2 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$ROOT/skills"

case "$TARGET_NAME" in
  agents) TARGET_LEAF=".agents/skills" ;;
  claude) TARGET_LEAF=".claude/skills" ;;
  *) echo "error: --target must be 'agents' or 'claude'" >&2; exit 2 ;;
esac

if [ -n "$TARGET_DIR" ]; then
  case "$TARGET_DIR" in
    "~"|"~/"*) TARGET_DIR="$HOME${TARGET_DIR#~}" ;;
  esac
  TARGET="$TARGET_DIR"
else
  case "$SCOPE" in
    user)    TARGET="$HOME/$TARGET_LEAF" ;;
    project) TARGET="$PWD/$TARGET_LEAF" ;;
    *) echo "error: --scope must be 'user' or 'project'" >&2; exit 2 ;;
  esac
fi

[ -d "$TARGET" ] || { echo "nothing to do: $TARGET does not exist"; exit 0; }

count=0
for entry in "$TARGET"/*; do
  [ -L "$entry" ] || continue
  resolved="$(readlink "$entry")"
  case "$resolved" in
    "$SKILLS_DIR"/*)
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "DRY: rm $entry"
      else
        rm "$entry"
        echo "removed: $entry"
      fi
      count=$((count + 1))
      ;;
  esac
done

echo ""
echo "Removed $count symlink(s) from $TARGET."
