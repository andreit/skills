#!/usr/bin/env sh
# install.sh — symlink each skill in skills/ into a harness skills directory.
#
# OpenCode, Gemini CLI, and GitHub Copilot CLI honor the universal
# `.agents/skills/` path as a cross-tool interoperability alias, so one install
# target reaches all three. Claude Code does NOT read `.agents/skills/` — it
# discovers skills under `~/.claude/skills/` (user) or `./.claude/skills/`
# (project), so it needs its own target (`--target claude`). See:
#   - https://opencode.ai/docs/skills
#   - https://geminicli.com/docs/cli/skills/
#   - https://docs.github.com/en/copilot/concepts/agents/about-agent-skills
#   - https://docs.claude.com/en/docs/claude-code/skills

set -eu

SCOPE="user"
TARGET_NAME="agents"
DRY_RUN=0
FORCE=0
TARGET_DIR=""

usage() {
  cat >&2 <<EOF
Usage: $0 [options]

Options:
  --target <t>       agents (default) | claude
                       agents -> .agents/skills  (OpenCode, Gemini, Copilot)
                       claude -> .claude/skills  (Claude Code)
  --scope <s>        user (default) | project
                       user    -> \$HOME/<target>
                       project -> ./<target>
  --target-dir <p>   Override the install directory entirely (advanced).
                     Useful for a harness-specific path like
                     ~/.config/opencode/skills or ~/.gemini/skills.
  --force            Replace existing entries at the target.
  --dry-run          Print what would happen without doing it.
  -h, --help         Show this help.

Examples:
  $0                                    # ~/.agents/skills (OpenCode/Gemini/Copilot)
  $0 --target claude                    # ~/.claude/skills (Claude Code)
  $0 --target claude --scope project    # ./.claude/skills
  $0 --scope project                    # ./.agents/skills
  $0 --target-dir ~/.config/opencode/skills   # OpenCode-only install
EOF
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target)     TARGET_NAME="${2:-}"; shift 2 ;;
    --scope)      SCOPE="${2:-}"; shift 2 ;;
    --target-dir) TARGET_DIR="${2:-}"; shift 2 ;;
    --force)      FORCE=1; shift ;;
    --dry-run)    DRY_RUN=1; shift ;;
    -h|--help)    usage 0 ;;
    *) echo "unknown arg: $1" >&2; usage 2 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$ROOT/skills"

[ -d "$SKILLS_DIR" ] || { echo "error: $SKILLS_DIR not found" >&2; exit 1; }

case "$TARGET_NAME" in
  agents) TARGET_LEAF=".agents/skills" ;;
  claude) TARGET_LEAF=".claude/skills" ;;
  *) echo "error: --target must be 'agents' or 'claude'" >&2; exit 2 ;;
esac

if [ -n "$TARGET_DIR" ]; then
  # Expand a leading ~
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

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf 'DRY: %s\n' "$*"
  else
    eval "$@"
  fi
}

run "mkdir -p \"$TARGET\""

count=0
for skill in "$SKILLS_DIR"/*/; do
  [ -d "$skill" ] || continue
  name="$(basename "$skill")"
  src="$SKILLS_DIR/$name"
  dst="$TARGET/$name"

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ "$FORCE" -eq 1 ]; then
      run "rm -rf \"$dst\""
    else
      echo "skip: $dst already exists (use --force to replace)"
      continue
    fi
  fi

  run "ln -s \"$src\" \"$dst\""
  echo "linked: $dst -> $src"
  count=$((count + 1))
done

echo ""
echo "Installed $count skill(s) into $TARGET."
[ "$DRY_RUN" -eq 1 ] && echo "(dry-run; nothing was changed)"
