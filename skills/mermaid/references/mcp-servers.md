# Mermaid MCP servers

Model Context Protocol servers that let an agent generate, validate, and render Mermaid inline during a session. Pick one based on what the agent needs (validate-only vs render vs live-preview) and what transport the harness supports.

## Comparison

| Server | Repo | What it exposes | Transports | Best for |
|---|---|---|---|---|
| **`hustcc/mcp-mermaid`** | <https://github.com/hustcc/mcp-mermaid> | `generate` → base64 / svg / mermaid / file / `svg_url` / `png_url` (mermaid.ink). AI-designed validation loop for self-correction. | STDIO, SSE, streamable HTTP | Default: rendering + validation with the most output options. |
| **`veelenga/claude-mermaid`** | <https://github.com/veelenga/claude-mermaid> | `mermaid_preview` (live-reload browser via WebSocket on port 3737) + `mermaid_save` (svg/png/pdf). | STDIO | Iterative refinement — the agent renders, human sees browser update, agent refines. |
| **`rtuin/mcp-mermaid-validator`** | <https://github.com/rtuin/mcp-mermaid-validator> | `validateMermaid` → returns valid + base64 PNG, or structured error. | STDIO | Validation-only. Cleanest design. |
| **`peng-shawn/mermaid-mcp-server`** | <https://github.com/peng-shawn/mermaid-mcp-server> | `generate` via Puppeteer (PNG/SVG). | STDIO | Cursor compatible (`CONTENT_IMAGE_SUPPORTED=false`). |
| **`abekdwight/mermaid-mcp-server`** | <https://github.com/abekdwight/mermaid-mcp-server> | Validate + render. | STDIO | Lightweight alternative. |
| **`GittyBurstein/mermaid-mcp-server`** | <https://github.com/GittyBurstein/mermaid-mcp-server> | Generates diagrams from repo scans, renders via Kroki. | STDIO | Reverse-engineering codebases into diagrams. |
| **`antoinebou12/uml-mcp`** | <https://github.com/antoinebou12/uml-mcp> | UML-focused, broader than Mermaid (PlantUML, Structurizr, D2). | STDIO | Multi-language UML pipelines. |
| **`utain/kroki-mcp`** | <https://github.com/utain/kroki-mcp> | Wraps kroki.io — Mermaid, PlantUML, GraphViz, D2, and 20+ more. | STDIO | Multi-language diagram rendering. |
| **`Gyeom/md2confluence-mcp`** | <https://github.com/Gyeom/md2confluence-mcp> | Uploads Markdown → Confluence, auto-converts Mermaid to images. | STDIO | Confluence publishing pipelines. |
| **`bnomei/nereid`** | <https://github.com/bnomei/nereid> | Rust TUI + MCP for interactive exploration. | STDIO | Terminal-oriented workflows. |
| **Mermaid Studio MCP** | <https://mermaidstudio.dev> | Official commercial. | STDIO / HTTP | Commercial support + Mermaid Chart integration. |

## Default recommendation

**Start with `hustcc/mcp-mermaid`.** It's the most-starred (600+), supports the most output formats, has a validation loop built-in, and supports all three transports.

Install:

```sh
# STDIO transport (recommended for local agent harnesses)
npx -y @hustcc/mcp-mermaid
```

Register in the harness's MCP config. Example for a config that loads MCP servers from a JSON block:

```json
{
  "mcpServers": {
    "mermaid": {
      "command": "npx",
      "args": ["-y", "@hustcc/mcp-mermaid"]
    }
  }
}
```

Then the agent gets a `generate` tool that takes:
- `code` — the Mermaid source
- `output_type` — `svg` / `png` / `base64` / `file` / `svg_url` / `png_url` / `mermaid`
- `theme` — `default` / `neutral` / `dark` / `forest`
- `backgroundColor` — hex or CSS color

## For iterative preview: `veelenga/claude-mermaid`

The agent renders, the human sees the diagram update in a browser tab in real time, the agent iterates. Best UX for "make this diagram look right" workflows.

```sh
npx -y @veelenga/claude-mermaid
```

Tools:
- `mermaid_preview` — renders and opens/updates a browser tab (WebSocket live reload on port 3737+)
- `mermaid_save` — save to a path

Uses `preview_id` to update the same tab across multiple refinements. Reuse the ID for iteration; use different IDs for concurrent diagrams.

## For validate-only: `rtuin/mcp-mermaid-validator`

If you just want the agent to confirm syntax before shipping (no rendering), this is the cleanest option.

```sh
npx -y @rtuin/mcp-mermaid-validator
```

Returns `{ valid: true, png_base64: "..." }` or a structured `{ error: "..." }`.

## Cursor caveat: `CONTENT_IMAGE_SUPPORTED=false`

Cursor does not accept inline images from MCP servers. If you're deploying to Cursor:

```json
{
  "mcpServers": {
    "mermaid": {
      "command": "npx",
      "args": ["-y", "mermaid-mcp-server"],
      "env": {
        "CONTENT_IMAGE_SUPPORTED": "false"
      }
    }
  }
}
```

With this flag set, the server returns URLs or file paths instead of inline base64 images. `peng-shawn/mermaid-mcp-server` and `hustcc/mcp-mermaid` both honor this convention.

## Transport choice

- **STDIO** — the default for local agent harnesses (OpenCode, Cursor, Claude Desktop, VS Code Copilot). Simplest.
- **SSE (Server-Sent Events)** — for hosted / remote harnesses that connect over HTTP.
- **Streamable HTTP** — the newer streaming transport; more efficient than SSE for large outputs.

If unsure, use STDIO.

## When you don't need an MCP server

MCP servers add value when the agent needs to:
1. Validate before showing invalid diagrams to the user.
2. Render diagrams into images for a specific target (Slack, Discord, forums).
3. Iterate with visual feedback (live preview).

If the agent's target is GitHub / Docusaurus / any Mermaid-native platform, no MCP server is required — just emit the fenced ```` ```mermaid ```` block. Use `scripts/validate.sh` (in this skill) for quick offline validation via `mmdc`.

## Registering with common harnesses

**OpenCode / Claude Desktop / VS Code Copilot** — edit the harness config file, add an `mcpServers` entry:

```json
{
  "mcpServers": {
    "mermaid": {
      "command": "npx",
      "args": ["-y", "@hustcc/mcp-mermaid"]
    }
  }
}
```

**Cursor** — same shape, add `"env": {"CONTENT_IMAGE_SUPPORTED": "false"}`.

**Claude Code / Anthropic Skills harness** — some Anthropic-first skills bundle the MCP server invocation. See `veelenga/claude-mermaid` for an example bundling both a SKILL.md and an MCP server together.

## Debugging

- **Verify the server starts:** run `npx -y @hustcc/mcp-mermaid` in a terminal; STDIO servers wait for JSON-RPC on stdin.
- **Verify the harness sees it:** most harnesses log MCP tool discovery at startup.
- **Verify rendering:** send a trivial `flowchart LR\n A --> B` diagram; if it returns a valid SVG/PNG, the wiring is correct.
- **Version drift:** each MCP server pins its own Mermaid version. If diagrams work in mermaid.live but fail in the MCP, check `node_modules/mermaid/package.json` in the server's install.
