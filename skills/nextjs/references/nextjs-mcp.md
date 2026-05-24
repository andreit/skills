# next-devtools-mcp

Next.js 16+ exposes an MCP endpoint at `/_next/mcp` inside the dev server. The `next-devtools-mcp` package bridges coding agents to it.

## Install (if missing)

```json
// .mcp.json at project root
{
  "mcpServers": {
    "next-devtools": {
      "command": "npx",
      "args": ["-y", "next-devtools-mcp@latest"]
    }
  }
}
```

Then start `npm run dev` (or `pnpm dev` / `yarn dev` / `bun dev`). The MCP auto-discovers running Next.js instances by port.

## Discovery flow

1. **`nextjs_init`** (call first when starting a Next.js session) — resets baseline, enforces docs-first routing.
2. **`nextjs_index`** — discovers running dev servers, lists every MCP tool each server exposes with its input schema. If auto-discovery returns nothing, ask the user for the port and retry with `port`.
3. **`nextjs_call`** with `port`, `toolName`, optional `args` (object, not string; omit entirely when not needed).
4. **`nextjs_docs`** — fetch a specific doc by path. Derive paths from `nextjs-docs://llms-index` resource.

## Core dev-server tools (via `nextjs_call`)

| Tool | Use for |
|---|---|
| `get_errors` | Current build / runtime / type errors. Call after every meaningful change. |
| `get_routes` | All routes grouped by router type. Dynamic segments shown as `[param]` / `[...slug]`. |
| `get_page_metadata` | Per-page route + component + rendering info. |
| `get_project_metadata` | Project structure, dev URL, config snapshot. |
| `get_logs` | Path to dev log file (browser console + server output). |
| `get_server_action_by_id` | Resolve a Server Action ID back to its source file + function name. |

## Higher-level helpers

- **`upgrade_nextjs_16`** — runs the official codemod (needs clean git working tree), then walks manual fixes. Covers async dynamic APIs, config migration, image defaults, removed/deprecated APIs, React 19 compatibility.
- **`enable_cache_components`** — migrates project to Cache Components mode. Adds Suspense boundaries, `'use cache'` directives, `cacheLife`/`cacheTag`, `generateStaticParams`. Verifies via browser automation.
- **Browser automation (`browser_eval` and the `playwright_browser_*` family)** — navigate, snapshot, evaluate JS, capture console messages, take screenshots. **Required** for verifying real rendering (curl misses JS, hydration, suspense).

## Decision rules

- **Need to know what's broken right now?** `nextjs_call get_errors`. Don't read source files first.
- **Need to know which routes exist?** `nextjs_call get_routes`. Don't grep `app/`.
- **Verifying a fix?** Navigate the affected route with browser tools, then `get_errors` again, then `console_messages` for client-side warnings.
- **Conceptual Next.js question?** `nextjs_docs` with the right path. Never paraphrase from memory.
- **Upgrading or enabling cache components?** Use the dedicated `upgrade_nextjs_16` / `enable_cache_components` tools — they encode the up-to-date migration steps.

## Anti-patterns

- Passing `args` as a JSON string to `nextjs_call`. It must be a plain object.
- Passing `args: {}` when the tool takes no parameters — omit the field entirely.
- Calling `get_errors` once and assuming the state is stable — Fast Refresh updates change it continuously.
