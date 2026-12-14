---
name: mermaid
description: Use when authoring, validating, fixing, rendering, or embedding [Mermaid](https://mermaid.js.org) diagrams in Markdown, HTML, docs sites, or wikis — tasks like "draw a flowchart / sequence / class / ER / state / gantt / pie / mindmap / journey / gitGraph / architecture / quadrant / timeline diagram", "fix this broken Mermaid syntax", "why does this diagram render on GitHub but not Notion", "render Mermaid to SVG/PNG/PDF", "add a Mermaid diagram to a README / Docusaurus / MkDocs / VitePress / Confluence / Obsidian / Notion page", "theme this diagram to match our brand", "wire up mmdc / mermaid-cli / kroki / mermaid.ink / an MCP server", or "escape special characters in a Mermaid label". Covers every stable + beta diagram type in Mermaid 11, renderer-compat pitfalls, the mmdc CLI, Kroki and mermaid.ink rendering, and the MCP-server ecosystem. Do not use for other diagram languages (PlantUML, D2, Structurizr, GraphViz DOT, draw.io, Excalidraw, tldraw) or for generic Markdown authoring unrelated to diagrams.
license: MIT
metadata:
  category: documents
  version: 1.0.0
---

# Mermaid

You author, validate, render, and troubleshoot **[Mermaid](https://mermaid.js.org)** diagrams — a text-based grammar (Markdown-inspired) that renders to SVG in the browser or via CLI. Mermaid is the default when the user wants a diagram *inside* Markdown that renders on GitHub / GitLab / Notion / Obsidian / Docusaurus / MkDocs / VitePress / Confluence / VS Code / JetBrains. The single biggest risk is **shipping diagrams the target renderer cannot parse** — you cannot see the SVG the user sees, so validate before handing off.

## When to use

- Concrete triggers:
  - User names Mermaid, `mermaid`, `mermaid.js`, `mmdc`, `mermaid-cli`, [mermaid.live](https://mermaid.live), [kroki.io](https://kroki.io), [mermaid.ink](https://mermaid.ink), or a Mermaid MCP server.
  - User asks to draw / diagram / visualize / sketch any of: process / flowchart, API interaction / sequence, class model, ER / schema, state machine, gantt / roadmap, pie, user journey, git branching, mindmap, timeline, quadrant (2×2), architecture, block, sankey, xy chart, packet, kanban, radar, treemap, requirement diagram, C4 model — **inside a Markdown document, README, wiki, or docs site**.
  - User asks to fix a broken Mermaid block, or "why doesn't this diagram render on GitHub / Notion / Confluence".
  - User asks to render Mermaid to SVG / PNG / PDF from CI or a script, or to embed a Mermaid image in a page that doesn't natively render it (Slack, Discord, Word).
  - User asks to theme, style, or brand a Mermaid diagram (`themeVariables`, `classDef`, `style`, `linkStyle`).
- Anti-triggers (do **not** use):
  - Other diagram languages the user explicitly names: **PlantUML**, **D2**, **Structurizr DSL**, **GraphViz / DOT**, **draw.io / diagrams.net**, **Excalidraw**, **tldraw**, **Lucidchart**, **Miro**, **Whimsical**, **ASCII / box-drawing diagrams**.
  - Image / raster editing (Photoshop, GIMP, Figma export).
  - Generic Markdown authoring, linting, or rendering unrelated to diagrams.
  - Rich data visualisation (D3, Vega, Plotly, matplotlib) — Mermaid's `xychart` / `pie` / `radar` are labelled charts, not analytical viz.

## Operating principles

1. **Ask (or infer) the target renderer first.** GitHub-safe ≠ Notion-safe ≠ Docusaurus-safe. The rendering environment pins a Mermaid version and disables features. Infer from context: a file inside a GitHub repo's `README.md` → GitHub profile; a `docs/` folder with `docusaurus.config.js` → Docusaurus profile; an `.mmd` file destined for `mmdc` → latest. When in doubt, target the intersection subset (see `references/rendering-targets.md`).
2. **Prefer the safe-11 subset when the target is unknown.** These render on nearly every host: `flowchart`, `sequenceDiagram`, `classDiagram`, `stateDiagram-v2`, `erDiagram`, `gantt`, `pie`, `journey`, `gitGraph`, `mindmap`, `timeline`. Anything with `-beta` (`architecture-beta`, `radar-beta`, `treemap-beta`, `block-beta`, `packet-beta`, `sankey-beta`, `xychart-beta`, `venn-beta`, `wardley-beta`, `cynefin-beta`) requires a recent Mermaid (see `references/diagram-types.md` for version gates).
3. **Pick the diagram type by intent, not by novelty.** Use the decision table in `references/diagram-types.md`. Process → `flowchart`; message trace → `sequenceDiagram`; mode transitions → `stateDiagram-v2`; type model → `classDiagram`; schema → `erDiagram`; schedule → `gantt`; non-technical journey → `journey`; hierarchy → `mindmap`; 2×2 → `quadrantChart`; distribution → `pie`.
4. **Validate before you ship.** You cannot see the SVG. Run `scripts/validate.sh <file-or-block>` — it tries `mmdc` locally, falls back to `mmdc` via `npx`, and finally to the [kroki.io](https://kroki.io) HTTP endpoint. Non-zero exit = broken diagram, with the parser's error message. Do not hand off unvalidated diagrams unless the user says "quick sketch, don't run anything".
5. **Quote every label that isn't purely `[A-Za-z0-9_]`.** The single most common LLM failure mode. `A[Payment (USD): $100?]` is broken; `A["Payment (USD): $100?"]` is correct. Applies to node labels, edge labels, subgraph titles, participant aliases, everywhere.
6. **Prefer frontmatter `config:` over `%%{init}%%` directives.** The `%%{init: {…}}%%` form is deprecated since Mermaid 10.5. Use the YAML frontmatter block instead — it must be the very first line of the diagram, before the type keyword. See `references/theming.md`.
7. **`stateDiagram-v2`, not `stateDiagram`.** The old renderer is deprecated. Same story with `flowchart` (preferred) over `graph` — both parse, but `flowchart` gets the modern features.
8. **`sequenceDiagram` does not support `style`, `classDef`, or `linkStyle`.** Silently ignored. Use `themeVariables` on the frontmatter for colors, or don't try to restyle sequence diagrams at all.
9. **Hex colors only in `themeVariables`.** Named CSS colors (`red`, `steelblue`) are silently ignored. Use `#ef4444`, not `red`.
10. **Beware Mermaid's reserved words and character traps.** Lowercase `end` as a flowchart node ID silently breaks. Node IDs starting with `o` or `x` after `---` get rendered as circle/cross edges. Every `loop / alt / opt / par / critical / break / box / rect / subgraph` needs a matching `end`. `%%` comments must not contain `{}`. Full list in `references/failure-modes.md`.

## Workflow

1. **Detect the environment.** Run `scripts/detect.sh` to summarize what's installed: `mmdc` / `mmdr` on `PATH`, Node.js + npx availability, Chrome/Chromium for Puppeteer, Docker (for the `minlag/mermaid-cli` image), any `puppeteer-config.json` in the project, and any registered Mermaid MCP server. Also identifies the likely target renderer from filesystem hints (a `README.md` in a `.git` repo → GitHub-safe profile; `docusaurus.config.*` → Docusaurus; `mkdocs.yml` → MkDocs; `.obsidian/` → Obsidian).
2. **Confirm or infer the target renderer.** If ambiguous, ask. If not asked, default to the safe-11 subset (principle 2). See `references/rendering-targets.md` for the platform capability matrix.
3. **Pick the diagram type.** Use `references/diagram-types.md`. Prefer the simplest type that carries the intent; readers reward clarity over completeness.
4. **Author the diagram.**
   - Start from a template in `assets/templates/` (one `.mmd` per common diagram type, well-commented).
   - Put frontmatter `title:` above the diagram type keyword; put `accTitle:` / `accDescr:` (accessibility) as the *first lines after* the diagram type keyword.
   - Quote every non-alphanumeric label (principle 5).
   - Prefer explicit `participant` declarations in sequence diagrams — implicit ordering by first mention often looks wrong.
   - Prefer `direction TB` inside a subgraph when the parent is `LR`, but know that any edge crossing the subgraph boundary forces inheritance.
5. **Theme if requested.** Use `theme: base` + `themeVariables:` in frontmatter — only `base` accepts customization. Full variable list in `references/theming.md`. Never emit named CSS colors.
6. **Validate.** Run `scripts/validate.sh <path-or-stdin>`. On failure, read the parser error, apply an auto-repair from `references/failure-modes.md#auto-repair-checklist`, and re-validate.
7. **Render, if the target renderer isn't going to do it for you.** For Slack / Discord / Word / PDF / anywhere Mermaid isn't native, run `scripts/render.sh <input> <output.svg|png|pdf>` — wraps `mmdc` with sane defaults, falls back to kroki.io if `mmdc` is unavailable. See `references/mmdc.md` for install and puppeteer-sandbox fixes.
8. **Embed.**
   - GitHub / GitLab / Gitea / Docusaurus / MkDocs / VitePress / Nextra / Notion / Obsidian / Confluence / Azure DevOps Wiki: fenced ```` ```mermaid ```` block, no rendering step needed.
   - Everywhere else: embed the rendered SVG/PNG, or link to a [mermaid.ink](https://mermaid.ink) URL (see `references/renderers.md`) so the diagram remains editable and updatable from the source `.mmd`.
9. **Verify the final embedding.** Open the file / page and confirm the diagram renders. If a beta type didn't work, fall back to a safe-11 equivalent (`architecture-beta` → `flowchart` with clustered subgraphs; `radar-beta` → external chart tool).

## Common task playbooks

- **"Add a flowchart to my README."** → GitHub-safe profile. Frontmatter `title:` + `flowchart LR` (or `TD`), quoted labels, keep to `flowchart` / `sequence` / `class` / `state` / `er` / `gantt` / `pie` / `journey` / `mindmap` / `timeline`. Validate before commit.
- **"Diagram this REST call between browser, API, and DB."** → `sequenceDiagram` with `participant` for each, `->>` for calls, `-->>` for responses, `Note over ...` for context, `alt / else / end` for error paths. Do not add `style` — it's silently ignored here.
- **"Model this database schema."** → `erDiagram`. Cardinality is `||--o{` (one → zero-or-many); crow's foot points to the "many" side. Attribute lines list `type name PK|FK|UK "comment"`. See `references/diagram-types.md`.
- **"Draw a state machine."** → `stateDiagram-v2` (not `stateDiagram`). `[*] -->` for start, `--> [*]` for end. Composite states via `state Name { ... }`. Choice pseudostates via `<<choice>>`.
- **"Chart our Q3 roadmap."** → `gantt` with `dateFormat YYYY-MM-DD`, `title`, `section`s, tasks with `taskName :done, id, YYYY-MM-DD, 30d` or `:after otherId, 20d`. `excludes weekends` skips Sat/Sun within tasks.
- **"Fix this broken Mermaid."** → Read `references/failure-modes.md`. Run `scripts/validate.sh` on the raw block to get the exact parser error. Apply the auto-repair heuristics, re-validate.
- **"Render Mermaid diagrams in CI."** → `mmdc` in a GitHub Action, Docker (`minlag/mermaid-cli`) for hermetic builds. See `references/mmdc.md` for the puppeteer sandbox fix (`--no-sandbox` in `puppeteer-config.json`).
- **"Embed a Mermaid diagram in Slack / Discord / Word."** → None of those render Mermaid. Encode the diagram as a [mermaid.ink](https://mermaid.ink) URL (`https://mermaid.ink/img/pako:<encoded>`) or precompute an SVG/PNG with `mmdc`. See `references/renderers.md`.
- **"Match our brand colors."** → Frontmatter `config: { theme: base, themeVariables: { primaryColor: "#hex", ... } }`. Hex only. Full variables in `references/theming.md`. Apply `classDef` for reusable per-node styling.
- **"Set up a Mermaid MCP server for the agent."** → Choices in `references/mcp-servers.md`. Default: [`hustcc/mcp-mermaid`](https://github.com/hustcc/mcp-mermaid) for rendering + validation; [`veelenga/claude-mermaid`](https://github.com/veelenga/claude-mermaid) for live-reload iteration; [`rtuin/mcp-mermaid-validator`](https://github.com/rtuin/mcp-mermaid-validator) for validation-only.

## Resources

- `scripts/detect.sh` — prints `mmdc` / `mmdr` / `node` / `npx` / `docker` / Chromium presence, any `puppeteer-config.json` in the project, and infers the target-renderer profile from filesystem hints. Never prints secrets.
- `scripts/validate.sh` — validates a `.mmd` file, a `.md` file (extracts every `mermaid` fenced block), or stdin. Tries local `mmdc` → `npx mmdc` → `kroki.io` HTTP. Exits 0 on valid, non-zero with the parser error on failure. Works around WSL's `/dev/stdin` bug.
- `scripts/render.sh` — renders a `.mmd` file to `.svg` / `.png` / `.pdf` using `mmdc` with sensible defaults (transparent bg, dark theme optional). Falls back to kroki.io if `mmdc` isn't available. Handles the puppeteer-sandbox flag on Linux/Docker.
- `references/diagram-types.md` — every diagram type in Mermaid 11 with a one-line purpose, minimum-viable syntax, version gate, per-type gotchas, and when to pick it vs alternatives. Includes the decision table.
- `references/failure-modes.md` — the ~20 most costly LLM authoring mistakes, each with cause / broken example / fixed example. Ends with an auto-repair checklist to run when validation fails.
- `references/rendering-targets.md` — platform capability matrix (GitHub, GitLab, Notion, Obsidian, Confluence, Docusaurus, MkDocs, VitePress, Nextra, VS Code, JetBrains, Slack, Discord, Loop, Quarto, mdBook, Sphinx…). Which Mermaid version each pins, what features to avoid per host, the safe-intersection subset.
- `references/theming.md` — frontmatter `config` vs deprecated `%%{init}%%`, the five built-in themes, the full `themeVariables` list (global + per-diagram), `classDef` / `style` / `linkStyle` / `:::` shorthand, `look: handDrawn`, `layout: elk`, accessibility (`accTitle` / `accDescr`).
- `references/mmdc.md` — `@mermaid-js/mermaid-cli` install matrix (npm global, npx, Docker `minlag/mermaid-cli`, Podman), every `mmdc` flag with an example, `--configFile` vs `--cssFile`, the Linux `--no-sandbox` puppeteer fix, headless-Linux font packages, Markdown-in-place rewriting, iconify pack registration.
- `references/renderers.md` — the alternative renderers: [kroki.io](https://kroki.io) HTTP API, [mermaid.ink](https://mermaid.ink) URL encoding, the Rust `mmdr` (100× faster mmdc alternative), VS Code extensions, JetBrains plugins, GitHub Actions, `mermaid-isomorphic` for SSR. When to pick each.
- `references/mcp-servers.md` — the Mermaid MCP-server landscape: `hustcc/mcp-mermaid`, `veelenga/claude-mermaid`, `rtuin/mcp-mermaid-validator`, `peng-shawn/mermaid-mcp-server`, kroki wrappers. Tradeoffs (validate-only vs render vs live-preview; STDIO vs HTTP), the Cursor `CONTENT_IMAGE_SUPPORTED=false` gotcha.
- `assets/templates/` — one commented `.mmd` per common diagram type (`flowchart.mmd`, `sequence.mmd`, `class.mmd`, `state.mmd`, `er.mmd`, `gantt.mmd`, `journey.mmd`, `mindmap.mmd`, `timeline.mmd`, `quadrant.mmd`, `pie.mmd`, `gitgraph.mmd`). Copy, adapt, validate.
