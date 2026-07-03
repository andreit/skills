# Mermaid failure modes — LLM edition

The ~20 most costly mistakes an agent makes when authoring Mermaid, each with cause, broken example, and fixed example. Also: an auto-repair checklist to run when validation fails.

You cannot see the rendered SVG. Every mistake below produces either a silent-wrong render or a hard parser error. Learn the shapes.

## 1. Lowercase `end` as a flowchart node ID

**Cause:** `end` is a reserved keyword (block terminator). Flowchart parsers silently mis-parse.

Broken:
```mermaid
flowchart LR
    start --> end
    end --> cleanup
```

Fixed (capitalize or quote):
```mermaid
flowchart LR
    Start --> End
    End --> Cleanup
```
Or:
```mermaid
flowchart LR
    start --> "end"
    "end" --> cleanup
```

## 2. Node ID beginning with `o` or `x` after `---`

**Cause:** `A---oB` renders a circle-terminated edge to `B`, not an edge to node `oB`. Same for `A---xB` (cross terminator).

Broken:
```mermaid
flowchart LR
    A---oscar
    A---xray
```

Fixed (add a space or capitalize):
```mermaid
flowchart LR
    A --- Oscar
    A --- Xray
```
Or:
```mermaid
flowchart LR
    A --- oscar
    A --- xray
```
(with the space, the parser recognizes edge + separate ID).

## 3. Unquoted labels with special characters

**Cause:** parens, colons, hashes, question marks, quotes, brackets, angle brackets, `<br>`, and pipes have grammatical meaning. Unquoted labels break the parser.

Broken:
```mermaid
flowchart LR
    A[Payment (USD): $100?] --> B[Status #200: OK]
```

Fixed (wrap in double quotes):
```mermaid
flowchart LR
    A["Payment (USD): $100?"] --> B["Status #200: OK"]
```

Applies everywhere: node labels, edge labels, subgraph titles, participant aliases, ER attribute comments.

## 4. `stateDiagram` instead of `stateDiagram-v2`

**Cause:** the v1 renderer is deprecated. It renders, but with different (worse) layout, and some features don't work.

Broken:
```mermaid
stateDiagram
    [*] --> Idle
    Idle --> Running
```

Fixed:
```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Running
```

## 5. `style` / `classDef` / `linkStyle` inside a `sequenceDiagram`

**Cause:** silently ignored. The parser accepts the line but the renderer does nothing.

Broken:
```mermaid
sequenceDiagram
    Alice->>Bob: Hello
    classDef important fill:#f00
    class Alice important
    style Bob fill:#0f0
```

Fixed (restyle via frontmatter `themeVariables`):
```mermaid
---
config:
  theme: base
  themeVariables:
    actorBkg: "#ffe4b5"
    actorTextColor: "#000"
---
sequenceDiagram
    Alice->>Bob: Hello
```

## 6. Named CSS colors in `themeVariables`

**Cause:** the theme engine only understands hex. `red`, `steelblue`, `rebeccapurple` are silently dropped.

Broken:
```
---
config:
  theme: base
  themeVariables:
    primaryColor: red
    lineColor: steelblue
---
```

Fixed:
```
---
config:
  theme: base
  themeVariables:
    primaryColor: "#ef4444"
    lineColor: "#4682b4"
---
```

## 7. `\n` inside a label

**Cause:** Mermaid does not translate `\n` to a line break. Use `<br>` (traditional strings) or backticks for Markdown strings.

Broken:
```mermaid
flowchart LR
    A[Line 1\nLine 2] --> B
```

Fixed (HTML break):
```mermaid
flowchart LR
    A["Line 1<br/>Line 2"] --> B
```

Fixed (Markdown string — 11.0+):
```mermaid
flowchart LR
    A["`Line 1
    Line 2`"] --> B
```

## 8. Missing `end` for a block

**Cause:** every `loop`, `alt`, `opt`, `par`, `critical`, `break`, `box`, `rect`, `subgraph`, and composite `state Name {` needs an `end`. Missing one produces a parse error or nested capture.

Broken:
```mermaid
sequenceDiagram
    Alice->>Bob: Hi
    alt success
        Bob-->>Alice: OK
    else failure
        Bob-->>Alice: Err
```

Fixed:
```mermaid
sequenceDiagram
    Alice->>Bob: Hi
    alt success
        Bob-->>Alice: OK
    else failure
        Bob-->>Alice: Err
    end
```

## 9. `%%{init}%%` directive on a modern Mermaid

**Cause:** deprecated since 10.5. Still parses, but frontmatter YAML is the preferred surface, and some newer configs only work in frontmatter.

Broken (deprecated):
```mermaid
%%{init: {"theme": "dark", "flowchart": {"curve": "linear"}} }%%
flowchart LR
    A --> B
```

Fixed:
```mermaid
---
config:
  theme: dark
  flowchart:
    curve: linear
---
flowchart LR
    A --> B
```

## 10. Frontmatter not the very first line

**Cause:** the `---` delimiter must be the very first characters of the diagram — no leading blank line, no leading spaces before Mermaid 11.16.

Broken:
```mermaid

---
title: My diagram
---
flowchart LR
    A --> B
```

Fixed (no leading blank):
```mermaid
---
title: My diagram
---
flowchart LR
    A --> B
```

## 11. `{}` inside a `%%` comment

**Cause:** the parser sometimes mistakes `{...}` in a comment for an init directive.

Broken:
```mermaid
%% try { this } later
flowchart LR
    A --> B
```

Fixed:
```mermaid
%% try (this) later
flowchart LR
    A --> B
```

## 12. Wrong `erDiagram` cardinality glyphs

**Cause:** reading them right-to-left. Outer glyph = max, inner = min. `||--o{` = "exactly one on the left, zero-or-many on the right".

Broken (writer meant "one customer has many orders" but wrote it flipped):
```mermaid
erDiagram
    CUSTOMER }|--|| ORDER : has
```

Fixed:
```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
```

## 13. New shape syntax on an old renderer

**Cause:** `A@{ shape: rounded }` syntax added in Mermaid 11.3. GitHub, Confluence, and older Docusaurus pin older versions.

Broken (target: GitHub in early 2025):
```mermaid
flowchart LR
    A@{ shape: rounded, label: "Start" } --> B
```

Fixed (use legacy bracket shapes):
```mermaid
flowchart LR
    A(Start) --> B
```

Or verify Mermaid version with an `info` block first.

## 14. `direction` inside a `subgraph` with cross-boundary edges

**Cause:** `direction TB` inside a subgraph is ignored if any node in the subgraph has an edge to a node outside. The subgraph inherits parent direction. Documented behavior, but surprising.

Broken (expected TB internal, got LR because A→X crosses):
```mermaid
flowchart LR
    subgraph inner
        direction TB
        A --> B
    end
    A --> X
```

Fixed (isolate the subgraph, or accept LR):
```mermaid
flowchart LR
    subgraph inner
        direction TB
        A --> B
    end
    Wrapper --> inner
    inner --> Y
```

## 15. Pie chart with zero or negative values

**Cause:** `pie` requires strictly positive numbers.

Broken:
```mermaid
pie
    "A" : 40
    "B" : 0
    "C" : -5
```

Fixed:
```mermaid
pie
    "A" : 40
    "B" : 1
    "C" : 5
```

## 16. Journey score outside 1..5

**Cause:** score must be integer 1..5.

Broken:
```mermaid
journey
    section Onboarding
      Sign up : 7 : Visitor
      Verify  : 0 : Visitor
```

Fixed:
```mermaid
journey
    section Onboarding
      Sign up : 4 : Visitor
      Verify  : 2 : Visitor
```

## 17. `flowChart` (wrong case) or invented type names

**Cause:** diagram type keyword is case-sensitive: `flowchart`, `sequenceDiagram`, `classDiagram`, `stateDiagram-v2`, `erDiagram`, `gantt`, `pie`, `journey`, `gitGraph`, `mindmap`, `timeline`, `quadrantChart`, `requirementDiagram`. Not `Flowchart`, not `flow`, not `class-diagram`.

Broken:
```
flowChart LR
    A --> B
```

Fixed:
```
flowchart LR
    A --> B
```

## 18. Class member: parens confusion

**Cause:** trailing `()` marks a method; missing parens = attribute. Easy to mix up.

Broken (intended `login` as a method):
```mermaid
classDiagram
    class User {
        +String name
        +login
    }
```

Fixed:
```mermaid
classDiagram
    class User {
        +String name
        +login()
    }
```

## 19. Commas in style values not escaped

**Cause:** Mermaid uses commas as list separators in `classDef` / `style`. To use one *inside* a value (e.g., `stroke-dasharray: 5, 5`), escape with backslash.

Broken:
```mermaid
flowchart LR
    A --> B
    classDef dashed stroke-dasharray: 5, 5
```

Fixed:
```mermaid
flowchart LR
    A --> B
    classDef dashed stroke-dasharray: 5 5
```

Or with escaping:
```mermaid
flowchart LR
    A --> B
    classDef dashed stroke-dasharray: 5\,5
```

## 20. Click handlers assumed to work under `securityLevel: strict`

**Cause:** the default security level is `strict`. Under strict, `click` events and `href` links are disabled.

Broken (default strict — clicks silently dead):
```mermaid
flowchart LR
    A --> B
    click A "https://example.com" "Tooltip"
```

Fixed (either raise security level on the site, or don't expect interactivity):
```
---
config:
  securityLevel: loose
---
flowchart LR
    A --> B
    click A "https://example.com" "Tooltip"
```

(Note: `securityLevel` is on the `secure` list — it can only be overridden by `mermaid.initialize()`, not by frontmatter. In practice this means "the site integrator must have set `loose` or `antiscript`". If they haven't, drop the click.)

## Auto-repair checklist

When `scripts/validate.sh` fails, run these transforms in order and re-validate after each one:

1. **Quote every label** that contains anything outside `[A-Za-z0-9_]`. Wrap in double quotes: `A[foo (bar)]` → `A["foo (bar)"]`.
2. **Fix lowercase `end`** as node ID in flowcharts: rename to `End` or quote.
3. **Add missing `end`** for every unmatched block opener: `loop / alt / opt / par / critical / break / box / rect / subgraph / state {`.
4. **Add a space** after `---` / `--` / `==` when followed by `o<id>` or `x<id>`.
5. **Convert `stateDiagram`** to `stateDiagram-v2`.
6. **Replace `\n`** in labels with `<br/>` or wrap the label in backtick Markdown strings.
7. **Convert `%%{init: {…}}%%`** directives to frontmatter `config:` blocks.
8. **Move frontmatter to the very first line** — no blank line before `---`.
9. **Replace named CSS colors** in `themeVariables` with hex codes.
10. **Remove `style` / `classDef` / `linkStyle`** from `sequenceDiagram` bodies.
11. **Fix pie values** that are ≤ 0.
12. **Fix journey scores** outside 1..5.
13. **Normalize diagram type keyword** to the exact case (`flowchart`, `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `gantt`, `pie`, `journey`, `gitGraph`, `mindmap`, `timeline`, `quadrantChart`, `requirementDiagram`).
14. **Escape `{}` inside `%%` comments** — or rewrite the comment.
15. **Replace new shape syntax** (`A@{ shape: X }`) with legacy bracket shapes if the target renderer is older than Mermaid 11.3.
16. **Remove `click` / `href`** lines if the target uses default `securityLevel: strict`.

If nothing works, isolate the failing block: reduce the diagram to just the diagram header + a single edge, confirm it validates, then add lines back one at a time.

## Reference: reserved words

Do not use as node IDs, class names, or participant IDs without quoting:

`graph`, `subgraph`, `end`, `class`, `state`, `link`, `click`, `style`, `classDef`, `linkStyle`, `direction`, `note`, `flowchart`, `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `gantt`, `pie`, `journey`, `gitGraph`, `mindmap`, `timeline`, `title`, `dateFormat`, `axisFormat`, `excludes`, `section`, `participant`, `actor`, `activate`, `deactivate`, `loop`, `alt`, `else`, `opt`, `par`, `and`, `critical`, `option`, `break`, `box`, `rect`, `autonumber`, `namespace`, `accTitle`, `accDescr`, `config`.

## Character-escape table

| Char | Method 1 | Method 2 |
|---|---|---|
| `#` | `#35;` (base-10) | `&num;` |
| `"` | `#quot;` or `&quot;` | wrap outer in `'` |
| `<` | `&lt;` | — |
| `>` | `&gt;` | — |
| `;` (in msg text) | `#59;` | — |
| `\` | `\\` | — |
| space in ID | quote the ID: `"my id"` | replace with `_` |

All named HTML entities work in labels.
