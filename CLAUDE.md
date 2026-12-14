@AGENTS.md

## Claude Code specifics

- Claude Code reads only `.claude/skills/`, never the universal `.agents/skills/`, so local installs use `./scripts/install.sh --target claude`. It follows the symlinks. Newly installed skills appear only in a new session.
- Test marketplace changes with `./scripts/test-install.sh <skill>`; it isolates its config, so it never touches your own plugins.
