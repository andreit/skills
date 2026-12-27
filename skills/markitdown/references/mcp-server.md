# `markitdown-mcp` (MCP server)

`markitdown-mcp` is a thin [Model Context Protocol](https://modelcontextprotocol.io) wrapper around the core MarkItDown library. It is the **preferred surface for agent invocations** when the harness supports MCP, because the agent can call it directly with no shell or subprocess setup.

## Install

```sh
pip install 'markitdown-mcp==0.0.1a9'
```

This pulls `markitdown[all]>=0.1.10,<2.0` transitively, so every built-in converter is available out of the box. It also installs `mcp>=2.1.1,<3.0.0`.

## What it exposes

**Exactly one tool:**

```
convert_to_markdown(uri: str) -> str
```

- **Description:** "Convert a resource described by an `http:`, `https:`, `file:` or `data:` URI to markdown."
- **Argument:** `uri` — any `http:`, `https:`, `file:`, or `data:` URI. Local paths must be wrapped as `file:///absolute/path`.
- **Returns:** the converted Markdown string.

Internally it calls `MarkItDown(enable_plugins=...).convert_uri(uri).markdown`.

## CLI ↔ MCP feature gap

The MCP server is intentionally minimal. Anything not in the table below requires the CLI or Python API:

| Feature | CLI | MCP |
|---|---|---|
| Local files | path arg or stdin | only via `file://` URI |
| HTTP(S) URLs | not directly | yes |
| `data:` URIs | not via flag | yes |
| Stdin streaming | yes | no |
| Hints (`-x`, `-m`, `-c`) | yes | no |
| Azure Document Intelligence | `-d -e <endpoint>` | **no** |
| Azure Content Understanding | `--use-cu --cu-endpoint` | **no** |
| LLM image captions | no | no (Python only) |
| Custom converters | via plugin entry-point | via plugin entry-point |
| Plugin enablement | `--use-plugins` | `MARKITDOWN_ENABLE_PLUGINS=true` env var |
| `--keep-data-uris` | yes | no |
| Concurrency | one-shot per process | many parallel tool calls per server |

For Azure backends, image captions, or hint-based detection, drop down to the CLI or Python.

## Running the server

| Transport | Command | When to use |
|---|---|---|
| **STDIO** (default) | `markitdown-mcp` | Local agent harness launches the process and talks over stdin/stdout — the common case |
| **Streamable HTTP + SSE** | `markitdown-mcp --http --host 127.0.0.1 --port 3001` | Multiple clients or remote-style integration |

Flags:

- `--http` — enable HTTP/SSE transport (default: STDIO)
- `--sse` — deprecated alias for `--http`
- `--host HOST` — default `127.0.0.1` (only with `--http`)
- `--port PORT` — default `3001` (only with `--http`)

In HTTP mode the server exposes:

- `GET /sse` — SSE transport endpoint
- `POST /messages/` — SSE messages endpoint
- `/mcp` — Streamable HTTP endpoint

The server **logs a loud warning** if you bind to a non-localhost interface — it has **no authentication** and runs with your user's privileges. Don't expose it without a reverse proxy or a Docker sandbox.

## Plugin enablement

```sh
MARKITDOWN_ENABLE_PLUGINS=true markitdown-mcp
```

Accepts `true`, `1`, `yes` (case-insensitive). With plugins on, the server picks up any third-party converter exposed via the `markitdown.plugin` entry-point group (e.g. `markitdown-ocr`).

## Docker

A `Dockerfile` ships in the `markitdown-mcp` package directory.

```sh
docker build -t markitdown-mcp:latest .

# STDIO from inside the container
docker run -it --rm markitdown-mcp:latest

# Mount a local directory so file:// URIs can reach your files
docker run -it --rm -v /Users/me/data:/workdir markitdown-mcp:latest
```

## Registering with agent harnesses

### OpenCode

Edit your `opencode.json` (project) or `~/.config/opencode/opencode.json` (user) to add a `markitdown` MCP server. Use the **local STDIO** shape unless you have a reason to run HTTP:

```json
{
  "mcp": {
    "markitdown": {
      "type": "local",
      "command": ["markitdown-mcp"],
      "enabled": true
    }
  }
}
```

Or, for a server you run manually with `markitdown-mcp --http`:

```json
{
  "mcp": {
    "markitdown": {
      "type": "remote",
      "url": "http://localhost:3001/mcp",
      "enabled": true
    }
  }
}
```

After saving, restart OpenCode. The `convert_to_markdown` tool should appear in the tool list. If you need to confirm exact OpenCode MCP schema fields, use the bundled `customize-opencode` skill.

### Claude Desktop (`claude_desktop_config.json`)

```json
{
  "mcpServers": {
    "markitdown": {
      "command": "markitdown-mcp"
    }
  }
}
```

Or via Docker with a mounted workdir:

```json
{
  "mcpServers": {
    "markitdown": {
      "command": "docker",
      "args": ["run", "--rm", "-i", "-v", "/Users/me/data:/workdir", "markitdown-mcp:latest"]
    }
  }
}
```

### Cursor, VS Code, generic MCP clients

Every MCP-capable client supports a similar shape. Set `command` to `markitdown-mcp` (STDIO) or point at `http://localhost:3001/mcp` (HTTP). Refer to the client's MCP docs for exact key names.

## Debugging

Use the official MCP Inspector:

```sh
npx @modelcontextprotocol/inspector
```

Connect via:

- **STDIO** — set the command to `markitdown-mcp`.
- **HTTP** — point at `http://localhost:3001/mcp`.

The Inspector will list tools (you should see exactly `convert_to_markdown`), let you invoke them with arbitrary URIs, and surface server logs.

## Security checklist

- Never bind `--host` to anything other than `127.0.0.1` without a fronting auth proxy.
- Treat `convert_to_markdown(uri)` as a **fetcher**: the server will retrieve any `http(s):` URL the agent passes. If your agent runs untrusted prompts, sandbox the server in Docker.
- `file://` URIs let the server read any file the process user can read. Run as a least-privileged user if file system isolation matters.
- Plugins run arbitrary Python loaded from installed packages. Pin your plugin set; don't enable plugins by default in shared environments.
