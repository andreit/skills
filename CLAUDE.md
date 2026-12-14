@AGENTS.md

## Claude Code specifics

- Claude Code reads only `.claude/skills/`, never the universal `.agents/skills/`, so local installs use `./scripts/install.sh --target claude`. It follows the symlinks. Newly installed skills appear only in a new session.
- `./scripts/test-install.sh` uses its own throwaway config, so it never touches your installed plugins.
