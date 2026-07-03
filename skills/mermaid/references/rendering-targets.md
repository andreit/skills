# Rendering targets — Mermaid platform compatibility matrix

Mermaid renders differently depending on the host. Same diagram source, three different results. Pick a target profile before you write.

## Platform matrix

| Platform | Native? | Pinned Mermaid | Fenced block? | Notes |
|---|---|---|---|---|
| **GitHub** (issues, PRs, wikis, `.md`) | Yes | Rolling (~v10–v11) | ` ```mermaid ` | No arbitrary CSS. `securityLevel: strict`. Verify with `info` diagram. |
| **GitLab** | Yes | Pinned per release | ` ```mermaid ` | Similar restrictions to GitHub. |
| **Gitea / Forgejo** | Yes | Follows their release | ` ```mermaid ` | |
| **Bitbucket Cloud** | No | — | — | Marketplace plugins only. |
| **Azure DevOps Wiki** | Yes | ~v10 | ` ```mermaid ` | |
| **Notion** | Yes | Internal (unversioned) | ` ```mermaid ` | Newer diagram types (`architecture-beta`, `radar-beta`, `treemap-beta`) may not render. Older type coverage. |
| **Obsidian** | Yes | Tracks Mermaid | ` ```mermaid ` | Great fidelity. Themes follow the Obsidian theme. |
| **Confluence (Atlassian)** | No native | Depends on plugin | — | Marketplace plugins vary; each pins a different Mermaid version. |
| **HackMD / Slab** | Yes | ~v10 | ` ```mermaid ` | |
| **Slidev** | Yes | Tracks slidev release | ` ```mermaid ` | |
| **Docusaurus** | Yes (via `@docusaurus/theme-mermaid`) | v11 in v3.10+ | ` ```mermaid ` | Enable in `docusaurus.config.js`: `themes: ['@docusaurus/theme-mermaid']`, `markdown.mermaid: true`. Supports `layout: elk` opt-in. |
| **MkDocs Material** | Yes (via `pymdownx.superfences`) | v11 via CDN | ` ```mermaid ` | Only auto-themes 5 diagram types (flowchart, sequence, class, state, ER). |
| **VitePress** | Plugin `vitepress-plugin-mermaid` | v11 | ` ```mermaid ` | |
| **Nextra** | Yes | v10+ | ` ```mermaid ` | |
| **mdBook** | Plugin `mdbook-mermaid` | Varies | ` ```mermaid ` | |
| **Sphinx** | Plugin `sphinxcontrib-mermaid` | Varies | `.. mermaid::` directive | |
| **Jekyll** | Plugin `jekyll-mermaid` | Varies | ` ```mermaid ` | |
| **Quarto** | Yes | Follows Quarto release | ` ```{mermaid} ` | |
| **VS Code Preview** | No (needs extension) | Rolling | ` ```mermaid ` | Install `bierner.markdown-mermaid` for inline preview. |
| **JetBrains IDEs** | No (needs plugin) | Varies | ` ```mermaid ` | Install plugin ID `20146-mermaid`. |
| **Zed** | Plugin `zed-mermaid` | | ` ```mermaid ` | |
| **Emacs** | `mermaid-mode`, `ob-mermaid` | Requires local `mmdc` | Org-mode | |
| **Vim / Neovim** | `craigmac/vim-mermaid` (syntax) | Syntax only | Needs external renderer | |
| **Reveal.js** | Plugin `reveal.js-mermaid-plugin` | Varies | ` ```mermaid ` | |
| **Slack** | No | — | — | Use [mermaid-preview.com](https://mermaid-preview.com) unfurl bot, or pre-render with `mmdc` / mermaid.ink. |
| **Discord** | No | — | — | No integration. Share mermaid.ink URLs or PNG screenshots. |
| **Microsoft Teams** | No | — | — | No integration. |
| **Microsoft Loop** | Yes (recent) | v10+ | ` ```mermaid ` | |
| **Google Docs** | Add-on ("mermaid" in Workspace Marketplace) | Varies | | |
| **Standard Notes, Joplin, Zettlr, Typora, Inkdrop, NotesHub, Deepdwn, MonsterWriter, Outline, LiveBook** | Native | Rolling | ` ```mermaid ` | |
| **mermaid.live** (Live Editor) | Yes | Latest stable (11.16+) | Web IDE | Reference target for "should render everywhere modern". Preview `develop.git.mermaid.live` for pre-release. |

## Profile: what's safe to ship where

### GitHub-safe (default when target is unknown)

Use only the **safe-11 subset** of diagram types:

- `flowchart`, `sequenceDiagram`, `classDiagram`, `stateDiagram-v2`, `erDiagram`, `gantt`, `pie`, `journey`, `gitGraph`, `mindmap`, `timeline`

Avoid:
- `-beta` diagrams (`architecture`, `radar`, `treemap`, `packet`, `sankey`, `xychart`, `block`, `venn`, `cynefin`, `wardley`, `ishikawa`, `eventmodeling`, `swimlane`, `treeView`, `railroad`)
- New (11.3+) shape syntax `A@{ shape: X }`
- Animated edges `e1@{ animate: true }`
- `<br>` in edge labels (blocked under `strict` security)
- `click` handlers and `href` (disabled under `strict`)
- `securityLevel: loose` / `sandbox` (site sets this, you can't)

Themes: use `theme: default | neutral | dark | forest`. Custom `themeVariables` work under `theme: base`.

### Docusaurus-safe

Everything GitHub-safe, plus:
- `-beta` types if the project is on Mermaid v11.1+ (check `node_modules/mermaid/package.json`)
- `layout: elk` if `@mermaid-js/layout-elk` is registered
- `look: handDrawn`

### MkDocs-Material-safe

Same as GitHub-safe. MkDocs Material auto-themes only `flowchart`, `sequenceDiagram`, `classDiagram`, `stateDiagram-v2`, `erDiagram`. Others render with default theme regardless of your Material theme.

### Notion-safe

Stick to the safe-11 subset. Themes are ignored — Notion applies its own styling. `<br>` in labels sometimes fails. Newer diagram types may render as raw text.

### Obsidian-safe

Everything GitHub-safe. Obsidian tracks Mermaid closely, so newer types often work. Community themes may override your `themeVariables`.

### Confluence-safe

Depends on which plugin is installed. Ask the user or fall back to pre-rendered SVGs.

### "Modern renderer" (Docusaurus v3.10+, MkDocs latest, Notion recent, mermaid.live)

- All safe-11 types plus stable `-beta` diagrams (`architecture-beta`, `radar-beta`, `treemap-beta`, `sankey-beta`, `xychart-beta`, `block-beta`, `kanban`)
- New shape syntax (`A@{ shape: X }`)
- Frontmatter `config:` blocks

## Version-check trick: the `info` diagram

Drop this into the target host to reveal its Mermaid version:

```mermaid
info
```

Renders as: **v11.x.x** (or v10.x.x for older hosts). Use this to decide whether you can ship `-beta` types.

## Rendering environment gotchas

- **GitHub HTML labels:** `<br>` and other HTML in labels is stripped or escaped under `securityLevel: strict` (the GitHub default). Wrap the label in double quotes with `<br/>` inside — sometimes it works, sometimes it doesn't. Fallback: split into two nodes.
- **GitHub `<title>` frontmatter:** works in most fenced blocks, but very old GitHub renderers ignored the frontmatter. If a diagram has a title but the target is unclear, use `flowchart LR` with a heading above the fenced block instead.
- **MkDocs Material theming:** the docs-site theme sets fonts/colors that override `themeVariables`. To force a custom theme, use `theme: base` + hex `themeVariables` **and** wrap the diagram in `<div class="no-mermaid-styles">…</div>` (Material-specific escape hatch, check plugin config).
- **Docusaurus with ELK layout:** ELK is opt-in — you must register it in `docusaurus.config.js`. Without registration, `layout: elk` falls back to `dagre` silently.
- **Notion diagram size limits:** very large diagrams (>500 nodes) sometimes fail to render. Break into multiple diagrams if you hit this.
- **Obsidian `mermaid` block inside a callout:** works with a leading `> ` on every line, but some plugins re-parse and break. If it fails, un-nest.
- **VS Code preview cache:** after editing, `Cmd+Shift+P` → "Markdown: Refresh Preview" to force re-render.

## Embedding when native rendering isn't available

For Slack, Discord, Word, PDF handouts, forum posts, email — anywhere Mermaid isn't native — pre-render:

**Option A: `mmdc` local render.** Produces SVG/PNG/PDF file, then embed. See `references/mmdc.md`.

**Option B: mermaid.ink URL.** No install; the diagram is encoded into a URL and rendered by the mermaid.ink service. Great for share-a-link, but the diagram is not offline-safe (service can go down).

```
https://mermaid.ink/img/pako:<base64-encoded-diagram>
```

Encoding is `pako` (deflate + urlsafe base64) — the same format `mermaid.live` uses in its share URLs. Copy from mermaid.live, or use one of the helper libraries.

**Option C: kroki.io.** Similar to mermaid.ink but supports many diagram languages. Self-hostable via Docker. See `references/renderers.md`.

**Option D: precompute in CI.** GitHub Actions like `neenjaw/compile-mermaid-markdown-action` render every `mermaid` block to SVG at commit time and swap in `<img>` tags — ideal for platforms that fully lack Mermaid support.

## When in doubt

1. If the target is a GitHub-native platform (GitHub, GitLab, Notion, Obsidian, Confluence): use the **safe-11 subset**, safe themes, no `-beta` types, no new shape syntax.
2. If the target is a docs site (Docusaurus, MkDocs, VitePress, Nextra): safe-11 works everywhere. `-beta` types work in recent versions — check.
3. If the target is a live preview / editor (mermaid.live, VS Code with extension, JetBrains): assume latest Mermaid. Everything works.
4. If the target is unknown or mixed: **safe-11 subset**.

The safest diagram in existence, for any Mermaid renderer ever shipped:

```mermaid
flowchart LR
    A[Start] --> B[End]
```
