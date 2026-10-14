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

The remote server only accepts clients in Figma's MCP catalog (figma.com/mcp-catalog; new clients can join the waitlist). OpenCode and Gemini CLI are not in it: if OAuth is refused, use the desktop server or the REST script (`rest-api.md`). Snippet shapes below are checked against each client's own MCP docs.

| Harness | Config |
|---|---|
| Claude Code | `claude plugin install figma@claude-plugins-official` (bundles MCP + official skills), or `claude mcp add --transport http figma https://mcp.figma.com/mcp` (add `--scope user` for all projects) |
| OpenCode (`opencode.json`) | `{"mcp": {"figma": {"type": "remote", "url": "https://mcp.figma.com/mcp", "enabled": true}}}`, then `opencode mcp auth figma` |
| Gemini CLI | `gemini extensions install https://github.com/figma/mcp-server-guide`, then `/mcp auth figma` |
| Copilot CLI (user MCP config, or `/mcp add`) | `{"mcpServers": {"figma": {"type": "http", "url": "https://mcp.figma.com/mcp", "tools": ["*"]}}}` |
| Generic JSON (VS Code shape) | `{"servers": {"figma": {"url": "https://mcp.figma.com/mcp", "type": "http"}}}` |

Desktop server: Figma's page shows the loopback IP form of the URL; `localhost:3845` reaches the same local server.

## Verify

1. Start a new session (tools appear only in new sessions).
2. First tool call opens OAuth in the browser; approve it.
3. Call `whoami`. It returns email, plans and seat types and is exempt from rate limits.
4. Check the seat: a Full or Dev seat gets useful quota; canvas writes need a Full seat (Dev is read-only). See `limits-and-seats.md`.

## Official skills

Install from a checkout of `github.com/figma/mcp-server-guide`, pinned to a tag or commit: copy or symlink each `skills/figma-*` directory into the harness skills directory (`.agents/skills/` or the harness equivalent). The Claude Code plugin above installs them too; for the Gemini extension see the repo README. Do not use `npx`-style installers.

Skills named there: `figma-use`, `figma-use-figjam`, `figma-use-slides`, `figma-design-to-code`, `figma-generate-design`, `figma-generate-diagram`, `figma-generate-library`, `figma-code-connect`, `figma-create-new-file`, plus motion, shader, SwiftUI and generative-plugin skills (out of scope here).

## Troubleshooting

| Symptom | Fix |
|---|---|
| Figma tools missing | Restart the session; confirm config with `scripts/detect.sh` |
| 403 / no access | File not shared with the authenticated user, or the seat lacks access; check `whoami` |
| Desktop server unreachable | Figma desktop app not running, or MCP server not enabled in Dev Mode |
| OAuth loop | Re-authenticate in the harness's MCP UI; client may not be in the Figma catalog |
