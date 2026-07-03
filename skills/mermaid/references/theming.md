# Mermaid theming

Everything you need to style, brand, or theme a Mermaid diagram — frontmatter config, built-in themes, `themeVariables`, per-diagram styling (`classDef` / `style` / `linkStyle` / `:::`), layout engines, `look`, accessibility.

## Three configuration surfaces (in order of preference)

1. **`mermaid.initialize()`** — site-wide, set by the integrator (Docusaurus, MkDocs, HTML page). Owns the `secure` keys (`securityLevel`, `startOnLoad`, `maxTextSize`, `secure`, `maxEdges`) that frontmatter can't override.
2. **Frontmatter `config:` YAML** (Mermaid ≥ 10.5) — per-diagram, set by the author. **Preferred for everything you can control.**
3. **`%%{init: {…}}%%` directive** — deprecated since 10.5. Still parses. Do not use in new diagrams.

## Frontmatter shape

Frontmatter must be the very first characters of the diagram — no leading blank line.

```
---
title: Payment flow
config:
  theme: base
  look: classic
  layout: dagre
  fontFamily: "Inter, system-ui, sans-serif"
  themeVariables:
    primaryColor: "#0ea5e9"
    primaryTextColor: "#0f172a"
    primaryBorderColor: "#0369a1"
    lineColor: "#334155"
    secondaryColor: "#e0f2fe"
    tertiaryColor: "#f1f5f9"
  flowchart:
    curve: basis
    nodeSpacing: 50
    rankSpacing: 60
---
flowchart LR
    A[Start] --> B[End]
```

**Rules:**
- YAML is case-sensitive; indentation is 2 spaces.
- Values containing `:` or `#` should be quoted.
- Misspelled keys silently fail.
- The `title:` at the top level is diagram-agnostic and always allowed.
- `config:` accepts the full [Mermaid config object](https://mermaid.js.org/config/schema-docs/config.html) except keys in `secure`.

## Built-in themes

Pass one to `theme:`:

- **`default`** — Mermaid's original clean look. Purple/blue palette. Widest cross-platform support.
- **`neutral`** — grayscale. Good for print, low-contrast contexts.
- **`dark`** — inverted colors for dark UIs.
- **`forest`** — green palette.
- **`base`** — **the only theme that respects `themeVariables`.** Use this whenever you want to customize colors.

If `theme` is unset, Mermaid uses whatever the integrator's `mermaid.initialize()` set (usually `default`).

## `themeVariables` — global

Only meaningful with `theme: base`. Hex only — named CSS colors are silently dropped.

| Variable | Purpose | Default (base) |
|---|---|---|
| `background` | Canvas background | `#f4f4f4` |
| `primaryColor` | Node fill, drives many derived colors | `#fff4dd` |
| `primaryTextColor` | Node label color (derived from `darkMode`) | derived |
| `primaryBorderColor` | Node border | derived from `primaryColor` |
| `secondaryColor` | Alternate fill | derived |
| `secondaryBorderColor` | Alternate border | derived |
| `secondaryTextColor` | Alternate label color | derived |
| `tertiaryColor` | Third fill | derived |
| `tertiaryBorderColor` | Third border | derived |
| `tertiaryTextColor` | Third label color | derived |
| `noteBkgColor` | Note background | `#fff5ad` |
| `noteTextColor` | Note text | `#333` |
| `noteBorderColor` | Note border | derived |
| `lineColor` | Edge / link color | derived |
| `textColor` | Fallback text color | derived |
| `mainBkg` | Main background (alias) | derived |
| `errorBkgColor` | Error node background | derived |
| `errorTextColor` | Error node text | derived |
| `fontFamily` | Global font | derived |
| `fontSize` | Global font size (px) | `16` |
| `darkMode` | Assume dark background (adjusts contrast) | `false` |

## `themeVariables` — per-diagram

**Flowchart:** `nodeBorder`, `clusterBkg`, `clusterBorder`, `defaultLinkColor`, `titleColor`, `edgeLabelBackground`, `nodeTextColor`.

**Sequence:** `actorBkg`, `actorBorder`, `actorTextColor`, `actorLineColor`, `signalColor`, `signalTextColor`, `labelBoxBkgColor`, `labelBoxBorderColor`, `labelTextColor`, `loopTextColor`, `activationBorderColor`, `activationBkgColor`, `sequenceNumberColor`.

**State:** `labelColor`, `altBackground`.

**Class:** `classText`.

**User Journey:** `fillType0` … `fillType7`.

**Timeline / section-styled:** `cScale0` … `cScale11`, `cScaleLabel0` … `cScaleLabel11`.

**Git graph:** `git0` … `git7` (branch colors), `gitBranchLabel0` … `gitBranchLabel7`, `commitLabelColor`, `commitLabelBackground`, `commitLabelFontSize`, `tagLabelColor`, `tagLabelBackground`, `tagLabelBorder`, `tagLabelFontSize`, `gitInv0` … `gitInv7`.

**Pie:** `pie1` … `pie12`, `pieTitleTextSize` (25px), `pieTitleTextColor`, `pieSectionTextSize`, `pieSectionTextColor`, `pieLegendTextSize`, `pieLegendTextColor`, `pieStrokeColor` (black), `pieStrokeWidth` (2px), `pieOuterStrokeWidth`, `pieOuterStrokeColor`, `pieOpacity` (0.7).

**Quadrant / XY / Radar / Sankey / Treemap:** each namespaced (e.g. `xyChart.titleColor`, `radar.axisColor`).

## Per-node / per-edge styling (flowchart, class, state)

Not available in `sequenceDiagram` — silently ignored.

### `style` — direct

```mermaid
flowchart LR
    A --> B
    style A fill:#f9f,stroke:#333,stroke-width:4px,color:#fff
    style B fill:#eee
```

Comma-separated CSS-like properties. Escape a literal comma in a value with `\,` (e.g., `stroke-dasharray: 5\,5`).

### `classDef` + `class` — reusable classes

```mermaid
flowchart LR
    A --> B
    A --> C
    classDef important fill:#f00,stroke:#000,stroke-width:2px,color:#fff
    classDef default fill:#eee
    class A important
    class B,C default
```

Or the `:::` shorthand:

```mermaid
flowchart LR
    A:::important --> B:::default
    A --> C
    classDef important fill:#f00,color:#fff
    classDef default fill:#eee
```

### `linkStyle` — edge styling by index

```mermaid
flowchart LR
    A --> B
    A --> C
    A --> D
    linkStyle 0 stroke:#f00,stroke-width:2px
    linkStyle 1,2 stroke:#0f0,stroke-width:1px
    linkStyle default stroke:#999
```

### Edge IDs (Mermaid 11.4+)

Give edges IDs, then class them:

```mermaid
flowchart LR
    A e1@--> B
    A e2@--> C
    class e1 important
    classDef important stroke:#f00,stroke-width:3px
```

Also enables edge animation (11+):

```mermaid
flowchart LR
    A e1@--> B
    e1@{ animate: true, animation: fast }
```

## Layout engine

Set `layout:` in frontmatter:

- **`dagre`** (default) — mermaid's original layout. Fast, works everywhere.
- **`elk`** — Eclipse Layout Kernel. Better for large, complex flowcharts. **Opt-in** — integrator must register `@mermaid-js/layout-elk`. In Docusaurus this happens automatically in recent versions; in a custom HTML page you must:

  ```js
  import elkLayouts from '@mermaid-js/layout-elk';
  mermaid.registerLayoutLoaders(elkLayouts);
  ```

Without registration, `layout: elk` silently falls back to `dagre`.

ELK-specific tuning:

```
---
config:
  layout: elk
  elk:
    mergeEdges: true
    nodePlacementStrategy: LINEAR_SEGMENTS
---
```

## `look` — visual style (Mermaid 11+)

Set `look:` in frontmatter:

- `classic` (default) — clean lines, standard shapes.
- `handDrawn` — Excalidraw-like sketchy look. Fun for informal diagrams.
- `neo` — a newer polished look (v11+, flowchart & state only).

`handDrawnSeed: <int>` — set a seed for reproducible hand-drawn results.

## Accessibility (every diagram type)

Always emit these — they go *after* the diagram-type keyword, **not** inside the frontmatter:

```
flowchart LR
    accTitle: Payment authorization flow
    accDescr: Sequence diagram showing user, app, and Stripe API. Success and error branches.

    A --> B
```

Or multi-line:

```
flowchart LR
    accDescr {
      Multi-line
      description
      goes here.
    }
    A --> B
```

Screen readers read these as the diagram's title and description.

Exception: `mindmap` doesn't tolerate `accTitle` / `accDescr` inside its strict-indent body.

## Custom CSS (for HTML embedding)

If you control the host page, add custom CSS that targets Mermaid's classes:

```html
<style>
  .mermaid .node rect { fill: #f0f9ff; stroke: #0369a1; }
  .mermaid .edgeLabel { background-color: transparent; }
</style>
```

Or via `mmdc --cssFile custom.css`. Not portable across renderers.

## Common theming recipes

### Brand-matched flowchart

```
---
config:
  theme: base
  themeVariables:
    primaryColor: "#0ea5e9"
    primaryTextColor: "#ffffff"
    primaryBorderColor: "#0369a1"
    lineColor: "#0284c7"
    secondaryColor: "#e0f2fe"
    tertiaryColor: "#f1f5f9"
    fontFamily: "Inter, sans-serif"
---
flowchart LR
    A[Client] --> B[API]
    B --> C[(Database)]
```

### Dark-mode flowchart

```
---
config:
  theme: dark
---
flowchart LR
    A --> B
```

### High-contrast for print

```
---
config:
  theme: neutral
  themeVariables:
    fontSize: 18
---
flowchart TB
    A --> B
```

### Sequence diagram in brand colors

```
---
config:
  theme: base
  themeVariables:
    actorBkg: "#0ea5e9"
    actorTextColor: "#ffffff"
    actorBorder: "#0369a1"
    signalColor: "#334155"
    signalTextColor: "#0f172a"
    labelBoxBkgColor: "#f1f5f9"
---
sequenceDiagram
    Alice->>Bob: Hello
```

### Hand-drawn look

```
---
config:
  look: handDrawn
  handDrawnSeed: 42
  theme: neutral
---
flowchart LR
    A[Idea] --> B[Prototype]
    B --> C[Product]
```

## What silently doesn't work

- `theme: base` with named CSS colors → colors dropped.
- `style`, `classDef`, `linkStyle` inside `sequenceDiagram` / `journey` / `pie` → ignored.
- `themeVariables` under `theme: default` (or dark/forest/neutral) → ignored. Only `base` respects them.
- Frontmatter with a leading blank line (pre-11.16) → dropped, diagram may still render but without config.
- `securityLevel` in frontmatter — cannot be overridden here. Site integrator only.

## `theme-factory` interop

If the user also uses the [`theme-factory`](https://github.com/anomalyco/opencode/tree/main/skills/theme-factory) skill (10 preset themes for artifacts), map its theme to `themeVariables` by extracting primary/secondary/text hex codes and pasting into a `theme: base` frontmatter block.
