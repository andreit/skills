#!/usr/bin/env sh
# new-skill.sh — scaffold a new skill from templates/SKILL.md.template
set -eu

usage() {
  echo "Usage: $0 <skill-name>" >&2
  echo "  skill-name must match ^[a-z0-9]+(-[a-z0-9]+)*\$" >&2
  exit 2
}

[ $# -eq 1 ] || usage
NAME="$1"

# Validate name
echo "$NAME" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || {
  echo "error: invalid skill name '$NAME' (must match ^[a-z0-9]+(-[a-z0-9]+)*\$)" >&2
  exit 1
}

# Locate repo root (directory containing this script's parent)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_DIR="$ROOT/skills/$NAME"
TEMPLATE="$ROOT/templates/SKILL.md.template"
TEST_FILE="$ROOT/tests/$NAME.md"

[ -e "$SKILL_DIR" ] && { echo "error: $SKILL_DIR already exists" >&2; exit 1; }
[ -f "$TEMPLATE" ] || { echo "error: template missing at $TEMPLATE" >&2; exit 1; }

mkdir -p "$SKILL_DIR/scripts" "$SKILL_DIR/references" "$SKILL_DIR/assets"

# Substitute name into template
sed "s/SKILL_NAME/$NAME/g" "$TEMPLATE" > "$SKILL_DIR/SKILL.md"

# Scaffold test file
mkdir -p "$ROOT/tests"
cat > "$TEST_FILE" <<EOF
# Tests: $NAME

## Should trigger

- TODO: prompt that should load this skill.

## Should NOT trigger

- TODO: prompt that should not load this skill.
EOF

# Keep empty subdirs tracked
for d in scripts references assets; do
  [ -d "$SKILL_DIR/$d" ] && [ -z "$(ls -A "$SKILL_DIR/$d")" ] && : > "$SKILL_DIR/$d/.gitkeep"
done

echo "Created:"
echo "  $SKILL_DIR/SKILL.md"
echo "  $TEST_FILE"
echo ""
echo "Next: edit SKILL.md, then run ./scripts/lint.sh --write-marketplace"
