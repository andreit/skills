# Alternative Mermaid renderers

Choose your renderer based on where the diagram will live and what's installed. All produce the same SVG (or PNG/PDF) from the same source.

## Decision table

| Situation | Reach for |
|---|---|
| Local dev, one-off render | `mmdc` (npm) |
| CI, batch rendering | `mmdc` (Docker) or `mmdr` (Rust, faster) |
| No install, need URL-embeddable image | [mermaid.ink](https://mermaid.ink) |
| No install, multiple diagram languages | [kroki.io](https://kroki.io) |
| Live-preview iteration | mermaid.live (web) or a MCP server (see `references/mcp-servers.md`) |
| Self-hosted render service | kroki (Docker) or `TomWright/mermaid-server` |
| Preview inside VS Code | `bierner.markdown-mermaid` extension |
| Preview inside JetBrains IDE | Mermaid plugin (id 20146) |
| SSR in a Node.js pipeline | `mermaid-isomorphic` |
| Generate diagrams inside an LLM agent | MCP server (see `references/mcp-servers.md`) |

## `mermaid.live` — the canonical live editor

<https://mermaid.live>

Web IDE with **Code**, **Configuration**, and **Preview** panels. Autosaves to browser storage. Exports PNG / SVG / Markdown. Sharing works via a `pako:`-encoded URL — the diagram is deflate-compressed and base64-encoded into the fragment, so anyone with the link sees the same diagram.

Use it for:
- Interactive iteration when you don't have a local renderer.
- "Share this diagram with me" — copy-paste the URL.
- Testing on the latest Mermaid before shipping.
- Preview `develop.git.mermaid.live` for pre-release features.

The URL format is used by mermaid.ink and by the `hustcc/mcp-mermaid` server, so you can share encoded diagrams anywhere:

```
https://mermaid.live/edit#pako:<base64-encoded-diagram>
```

## `mermaid.ink` — URL-based render service

<https://mermaid.ink>

Public Puppeteer-backed renderer. Encode a diagram using the `pako:` scheme (deflate + urlsafe base64 — same as mermaid.live) and GET it as an image:

```
https://mermaid.ink/img/pako:<encoded>      # PNG
https://mermaid.ink/svg/pako:<encoded>      # SVG
https://mermaid.ink/pdf/pako:<encoded>      # PDF
```

Query params:
- `?type=png|jpeg|webp` — force format
- `?bgColor=FF00FF` — hex background (no `#`), or `?bgColor=!white` for named
- `?theme=dark|forest|neutral|default` — force theme
- `?width=N` — target width
- `?scale=1..3` — deviceScaleFactor

Use it for:
- Embedding a Mermaid diagram as an `<img>` in a page that doesn't natively render Mermaid (Slack, Discord, forums, email).
- Zero-install rendering in a script:
  ```sh
  # After computing $PAKO from your .mmd file
  curl -o out.png "https://mermaid.ink/img/pako:$PAKO"
  ```

Caveats:
- Public service — rate-limited, may throttle in bursts.
- Not offline-safe. If mermaid.ink goes down, embedded images break.
- Diagrams are visible in the URL — no privacy for sensitive content.

Encoding a diagram (Node.js example):

```js
import pako from 'pako';
import { toString as u8ToString } from 'uint8arrays/to-string';

const source = 'flowchart LR\n A --> B';
const compressed = pako.deflate(source, { level: 9 });
const b64 = Buffer.from(compressed).toString('base64')
  .replace(/\+/g, '-').replace(/\//g, '_');
const url = `https://mermaid.ink/img/pako:${b64}`;
```

Python:

```python
import base64, zlib

source = "flowchart LR\n A --> B"
compressed = zlib.compress(source.encode(), 9)
b64 = base64.urlsafe_b64encode(compressed).decode().rstrip("=")
url = f"https://mermaid.ink/img/pako:{b64}"
```

## `kroki.io` — multi-language render service

<https://kroki.io>

Renders ~25 diagram languages (Mermaid, PlantUML, GraphViz, BlockDiag, C4-PlantUML, D2, Erd, ExcaliDraw, Nomnoml, Structurizr, SvgBob, TikZ, Vega, WaveDrom, …). HTTP API:

```sh
# POST (any size)
curl -X POST -H 'Content-Type: text/plain' \
    --data-binary '@diagram.mmd' \
    https://kroki.io/mermaid/svg > diagram.svg

# GET (deflate+base64 encoded, small diagrams only)
curl "https://kroki.io/mermaid/svg/<encoded>" > diagram.svg
```

Output formats vary by diagram type — for Mermaid: `svg`, `png`, `pdf`, `jpeg`, `base64`.

Use it for:
- Multi-language docs pipelines (some diagrams are Mermaid, some are PlantUML, some are D2).
- Self-hosted in-house render service — pull the Docker image (`yuzutech/kroki`).
- CI with no npm.

## Self-host

**Kroki:**

```sh
docker run -p 8000:8000 yuzutech/kroki
# Now: curl -X POST --data-binary '@d.mmd' http://localhost:8000/mermaid/svg
```

Kroki delegates Mermaid rendering to a companion `yuzutech/kroki-mermaid` container.

**`TomWright/mermaid-server`:** thin Docker service that wraps `mmdc`. Simpler than kroki if you only need Mermaid.

```sh
docker run -p 8080:80 tomwright/mermaid-server
curl -X POST --data-binary '@d.mmd' http://localhost:8080/generate
```

## `mmdr` — Rust renderer

<https://github.com/1jehuang/mermaid-rs-renderer>

Native Rust, no browser. 100–1400× faster than `mmdc`. Great for large batch jobs of simple `flowchart` / `sequence` / `class` diagrams.

```sh
cargo install mermaid-rs-renderer
# or: brew install mmdr

mmdr -i input.mmd -o output.svg
```

Not feature-complete — always verify output before switching over. Doesn't support newer diagram types or some layout quirks.

## VS Code extensions

- **`bierner.markdown-mermaid`** — inline preview in the built-in Markdown preview (Cmd+Shift+V). Zero config.
- **`bpruitt-goddard.mermaid-markdown-syntax-highlighting`** — syntax highlighting for `.mmd` files and fenced blocks.
- **`tomoyukim.vscode-mermaid-editor`** — dedicated `.mmd` editor with side-by-side preview.
- **`vstirbu.vscode-mermaid-preview`** — dedicated preview panel.
- **`Gruntfuggly.mermaid-export`** — export commands (SVG/PNG/PDF).

Install pattern: `code --install-extension bierner.markdown-mermaid`.

## JetBrains IDE plugins

- **Mermaid** — <https://plugins.jetbrains.com/plugin/20146-mermaid>. Preview `.mmd` and fenced blocks in IntelliJ, WebStorm, PyCharm, etc.
- **Mermaid Studio** — includes MCP export.

## Other editors

- **Zed** — `zed-mermaid` extension.
- **Emacs** — `mermaid-mode` for syntax + `ob-mermaid` for Org-mode Babel eval. Requires local `mmdc`.
- **Vim / Neovim** — `craigmac/vim-mermaid` for syntax; use `mmdc` externally for rendering.

## Node.js SSR

**`mermaid-isomorphic`** (<https://github.com/remcohaszing/mermaid-isomorphic>) — renders Mermaid in a Playwright browser instance from a Node process. Used by `remark-mermaidjs` and `rehype-mermaid` to pre-render diagrams at build time.

Pattern:

```js
import { createMermaidRenderer } from 'mermaid-isomorphic';

const renderer = createMermaidRenderer();
const [result] = await renderer(['flowchart LR\n A --> B']);
console.log(result.svg);
```

## Community online editors (commercial)

- **Mermaid Chart** — <https://mermaid.ai> — the official commercial editor from the Mermaid team. AI-assisted authoring, real-time collab, VS Code + JetBrains + Confluence + Notion + Google Docs integrations.
- **Mermaid Studio** — <https://mermaidstudio.dev> — JetBrains-oriented editor with MCP export.
- **markchart.app** (macOS), **mermaidflow.app** (visual editor with export).

## When to pick each

- **Editing interactively without installing anything** → mermaid.live.
- **Rendering diagrams for a Slack post** → mermaid.ink URL (fastest) or `mmdc` (offline).
- **CI in a container** → `minlag/mermaid-cli` (Docker) or kroki self-host.
- **Batch render 1000 flowcharts** → `mmdr` (Rust, fast) if features are simple; else `mmdc` with `-j 8`.
- **Multi-language docs (Mermaid + PlantUML + D2)** → kroki.
- **Live-preview from inside an editor** → VS Code or JetBrains extension.
- **Agent-driven diagram generation** → MCP server (see `references/mcp-servers.md`).
