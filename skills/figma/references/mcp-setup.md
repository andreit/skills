# Figma MCP setup

How to connect a harness to the Figma MCP server, verify it, and install the official `figma-*` skills. Prefer the remote server: it has the write tools (`use_figma`, `generate_diagram`, `create_new_file`, ...) and link-based prompts.

Source: https://developers.figma.com/docs/figma-mcp-server/remote-server-installation/

## Remote vs. desktop

| | Remote (recommended) | Desktop |
|---|---|---|
| URL | `https://mcp.figma.com/mcp` | `http://localhost:3845/mcp` |
| Enable | Add to harness config; OAuth in the host on first call | Figma desktop app, Dev Mode, enable the MCP server |
| Prompting | Link to a frame or layer | Selection-based (or link) |
| Tools | All, including remote-only tools and writes | Subset; remote-only tools missing (see `tool-catalog.md`) |
| Needs | Network, OAuth | Desktop app running |

## Per-harness config

Only Claude Code and the generic remote URL are stated on the official install page. The other three are the harness's standard remote-MCP shape plus the Figma URL; verify with the harness's own docs if the connection fails.

| Harness | Config | Status |
|---|---|---|
| Claude Code | `claude mcp add --transport http figma https://mcp.figma.com/mcp` (add `--scope user` for all projects) | Official page |
| OpenCode (`opencode.json`) | `{"mcp": {"figma": {"type": "remote", "url": "https://mcp.figma.com/mcp", "enabled": true}}}` | UNVERIFIED against Figma docs (OpenCode is not in the catalog) |
| Gemini CLI (`settings.json`) | `{"mcpServers": {"figma": {"httpUrl": "https://mcp.figma.com/mcp"}}}` | UNVERIFIED against Figma docs |
| Copilot CLI (user MCP config, or `/mcp add`) | `{"mcpServers": {"figma": {"type": "http", "url": "https://mcp.figma.com/mcp"}}}` | UNVERIFIED against Figma docs |
| Generic JSON (VS Code shape) | `{"servers": {"figma": {"url": "https://mcp.figma.com/mcp", "type": "http"}}}` | Official page |

Figma states that only clients listed in its MCP catalog can connect (UNVERIFIED against Figma docs). If OAuth is refused for an unlisted client, fall back to the REST script (`rest-api.md`).

## Verify

1. Start a new session (tools appear only in new sessions).
2. First tool call opens OAuth in the browser; approve it.
3. Call `whoami`. It returns email, plans and seat types and is exempt from rate limits.
4. Check the seat: Full or Dev seat is needed for useful quota and for writes (`limits-and-seats.md`).

## Official skills

Install from a checkout of `github.com/figma/mcp-server-guide`, pinned to a tag or commit: copy or symlink each `skills/figma-*` directory into the harness skills directory (`.agents/skills/` or the harness equivalent). The repo also ships Claude/Cursor plugin manifests and a Gemini extension; see its README. Do not use `npx`-style installers.

Skills named there: `figma-use`, `figma-use-figjam`, `figma-use-slides`, `figma-design-to-code`, `figma-generate-design`, `figma-generate-diagram`, `figma-generate-library`, `figma-code-connect`, `figma-create-new-file`, plus motion, shader, SwiftUI and generative-plugin skills (out of scope here).

## Troubleshooting

| Symptom | Fix |
|---|---|
| Figma tools missing | Restart the session; confirm config with `scripts/detect.sh` |
| 403 / no access | File not shared with the authenticated user, or the seat lacks access; check `whoami` |
| Desktop server unreachable | Figma desktop app not running, or MCP server not enabled in Dev Mode |
| OAuth loop | Re-authenticate in the harness's MCP UI; client may not be in the Figma catalog |
