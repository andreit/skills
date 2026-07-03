# Mermaid diagram types — decision table and reference

Mermaid 11 ships ~30 diagram types. Pick by intent, not novelty. If unsure, prefer the safe-11 subset (renders on almost every host including GitHub, GitLab, Notion, Obsidian, and Confluence). Anything ending in `-beta` is version-gated and may not render everywhere.

## Decision table

| You want to show… | Use | Category |
|---|---|---|
| A process or workflow (branching, decisions, loops) | `flowchart` | safe-11 |
| An interaction over time between actors / services | `sequenceDiagram` | safe-11 |
| Modes of a system and transitions between them | `stateDiagram-v2` | safe-11 |
| Classes, inheritance, or an OO/type model | `classDiagram` | safe-11 |
| A database schema or ER model | `erDiagram` | safe-11 |
| A schedule with tasks, sections, dependencies | `gantt` | safe-11 |
| A non-technical user journey (steps × satisfaction × actor) | `journey` | safe-11 |
| Percentages / distribution / part-of-whole | `pie` | safe-11 |
| Git branching history for a repo or feature flow | `gitGraph` | safe-11 |
| A hierarchy / brainstorm / concept map | `mindmap` | safe-11 |
| A chronology of events grouped in eras | `timeline` | safe-11 |
| A 2×2 matrix (Eisenhower, BCG, effort/impact) | `quadrantChart` | 10.9+ |
| A requirement / element / relationship model (SysML) | `requirementDiagram` | 10.x |
| C4 model (context / container / component / dynamic / deployment) | `C4Context` / `C4Container` / etc. | experimental |
| Bar and line charts on X/Y axes | `xychart-beta` | 10.9+ |
| Flow diagram from source/target/value triples | `sankey-beta` | 10.3+ |
| Author-controlled block grid layout | `block-beta` | 11.0+ |
| Network packet bit fields | `packet-beta` | 11.0+ |
| Kanban board (columns × cards) | `kanban` | 11.x |
| Cloud / service topology with icons | `architecture-beta` | 11.1+ |
| Radar / spider chart | `radar-beta` | 11.6+ |
| Hierarchical nested rectangles sized by value | `treemap-beta` | 11.13+ |
| Set-membership diagram (2 or 3 circles) | `venn-beta` | 11.15+ |
| Fishbone (cause & effect) | `ishikawa` | 11.15+ |
| Event modeling swimlanes | `eventmodeling` | 11.15+ |
| Wardley map | `wardley-beta` | 11.15+ |
| Cynefin decision framework | `cynefin-beta` | 11.16+ |
| Filesystem / directory tree | `treeView-beta` | 11.16+ |
| Standalone swimlane layout | `swimlane` | 11.16+ |
| Syntax / grammar diagrams (BNF, EBNF, ABNF, PEG) | `railroad-*-beta` | 11.16+ |
| Meta: print the renderer's Mermaid version | `info` | any |

**Version-gate rule of thumb:** anything with `-beta` is unsafe to ship to GitHub or older-Docusaurus without checking the renderer's actual Mermaid version (drop an `info` diagram in the target host to see).

## Common header lines

Every diagram may start with an optional YAML frontmatter (Mermaid ≥ 10.5). The `---` must be the very first characters of the block.

```
---
title: Human title shown above the diagram
config:
  theme: default            # default | neutral | dark | forest | base
  look: classic             # classic | handDrawn | neo
  layout: dagre             # dagre (default) | elk
  themeVariables:
    primaryColor: "#0ea5e9"
---
<diagramType>
    ...
```

Accessibility (works on every diagram type — always emit these; **these lines go *after* the diagram-type keyword, not in the frontmatter**):

```
<diagramType>
    accTitle: Short title for screen readers
    accDescr: One-sentence description of what the diagram shows.
    ...
```

Or multi-line:

```
<diagramType>
    accDescr {
      Longer description
      across multiple lines.
    }
    ...
```

(Note: `mindmap` doesn't tolerate `accTitle` / `accDescr` inside its strict-indent body. For mindmaps, omit them or set the title via frontmatter only.)

## Minimum viable syntax — safe-11 subset

### flowchart

```
flowchart LR
    A[Rectangle] --> B(Rounded)
    B --> C{Diamond}
    C -->|Yes| D[(Cylinder)]
    C -->|No| E((Circle))
    subgraph group1 [Optional label]
        direction TB
        D --> E
    end
```

- Directions: `TB` (== `TD`), `BT`, `LR`, `RL`.
- Node shapes: `[]` rectangle, `()` rounded, `([])` stadium, `[[]]` subroutine, `[()]` cylinder, `((()))` doublecircle, `>` asymmetric, `{}` rhombus/diamond, `{{}}` hexagon, `[/\]` `[\/]` trapezoid, `[/[/\]]` parallelogram. Modern (11.3+) shape syntax: `A@{ shape: rect, label: "Text" }` with 30+ shape names.
- Edges: `-->` arrow, `---` line, `-.->` dotted, `==>` thick, `--x` line + cross, `-)` async. Labels: `A -->|"label"| B` or `A -- label --> B`.
- Subgraphs: `subgraph id [Display]` … `end`. Nested OK. `direction TB` inside sets orientation, but is ignored if any edge crosses the boundary.

### sequenceDiagram

```
sequenceDiagram
    participant U as User
    participant A as App
    participant D as Database

    U->>A: Login (creds)
    activate A
    A->>D: Query user
    D-->>A: Row
    A-->>U: JWT
    deactivate A

    Note over A,D: cached for 5m
    loop every minute
        A->>D: heartbeat
    end
    alt success
        A-->>U: OK
    else failure
        A-->>U: 500 Error
    end
```

- Arrows: `->` no arrow, `-->` dotted no arrow, `->>` line + arrow, `-->>` dotted + arrow, `<<->>` bidirectional (11.0+), `-x` `--x` line + cross, `-)` `--)` async.
- `activate` / `deactivate` (or `+` / `-` suffix on the arrow) toggles the lifebar.
- `Note left of|right of|over A[,B]: text`.
- Blocks: `loop`, `alt/else`, `opt`, `par/and`, `critical/option`, `break`, `box`, `rect` — every one needs `end`.
- **`style`, `classDef`, `linkStyle` are silently ignored here.** Restyle via frontmatter `themeVariables` only.

### classDiagram

```
classDiagram
    class Animal {
        +int age
        +String gender
        +isMammal() bool
        +mate()
    }
    class Duck {
        +String beakColor
        +swim()
        +quack()
    }
    <<Interface>> Swimmer
    Animal <|-- Duck
    Swimmer <|.. Duck
```

- Relationships: `<|--` inheritance, `*--` composition, `o--` aggregation, `-->` association, `--` link, `..>` dependency, `..|>` realization, `..` dashed link. Append `: label` for role/multiplicity: `Animal "1" --> "*" Duck : owns`.
- Member visibility prefix: `+` public, `-` private, `#` protected, `~` package.
- Trailing `()` marks a method; without it it's an attribute.
- Generics with `~T~`: `class List~T~`. Namespaces via `namespace Foo { class Bar }` or dot notation `namespace Foo.Bar` (11.15+).

### stateDiagram-v2

```
stateDiagram-v2
    [*] --> Idle
    Idle --> Processing : start
    Processing --> Done : finish
    Processing --> Failed : error
    Done --> [*]
    Failed --> Idle : retry

    state Processing {
        [*] --> Validating
        Validating --> Persisting
        Persisting --> [*]
    }
```

- `[*]` is start (when at the top) or end (when at the bottom).
- Composite states with `state Name { … }`.
- Choice pseudostate: `<<choice>>`, fork/join: `<<fork>>` / `<<join>>`.
- Concurrent regions inside a composite state separated by `--`.
- Notes: `note left of Idle : text` or `note right of ...`.
- **Always use `stateDiagram-v2`**, not `stateDiagram`.

### erDiagram

```
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ LINE_ITEM : contains
    CUSTOMER {
        int    id     PK
        string name
        string email  UK "unique"
        int    age?
    }
    ORDER {
        int    id       PK
        int    customer FK
        date   placed_at
    }
```

- Cardinality (outer = max, inner = min): `|o` zero-or-one, `||` exactly-one, `}o` zero-or-many, `}|` one-or-many. Read left-to-right — the outer glyph on the *left* describes the relationship's *right* side.
- Relationship line: `--` identifying, `..` non-identifying.
- Attribute lines: `type name [PK|FK|UK] ["comment"]`. Optional attribute suffix `?` added in 11.16+.
- Direction: `direction LR` (or TB / BT / RL) as an in-body statement.

### gantt

```
gantt
    title Q3 Roadmap
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d
    excludes    weekends

    section Discovery
    User interviews    :done,    d1, 2026-07-01, 10d
    Draft PRD          :active,  d2, after d1, 5d

    section Build
    API                :         b1, after d2, 15d
    UI                 :         b2, after d2, 20d
    Ship               :milestone, m1, after b2, 0d
```

- Task syntax: `label : [tag,]* id, start, duration|end`. Tags: `done`, `active`, `crit`, `milestone`. `id` is optional.
- Start can be: `YYYY-MM-DD`, `after <id>`, or `after <id1> <id2>` (max of).
- End can be: `YYYY-MM-DD`, `<n>d` / `<n>w` / `<n>h`, or `until <id>` (10.3+).
- `excludes weekends|<date>` skips *within* tasks. `weekend friday` (11.0+) treats Fri+Sat as weekend.

### pie

```
pie
    title Cart contents
    "Widgets" : 40
    "Gadgets" : 25
    "Sprockets" : 15
    "Other" : 5
```

- Every value must be a positive number > 0.
- Legend placement + donut hole: `config.pie` block (11.16+).

### journey

```
journey
    title Onboarding
    section Sign up
      Land on homepage : 4 : Visitor
      Read docs       : 5 : Visitor
      Create account  : 3 : Visitor, Support
    section First run
      Import data     : 2 : User
      See dashboard   : 5 : User
```

- Score is an integer 1..5 (higher = happier).
- Actors after the score are comma-separated.

### gitGraph

```
gitGraph LR:
    commit id: "init"
    branch develop
    checkout develop
    commit
    commit
    checkout main
    merge develop tag: "v1.0"
    cherry-pick id: "abc"
```

- Direction on the header: `gitGraph LR:` / `gitGraph TB:` / `gitGraph BT:` (BT added 11.0+).
- Statements: `commit`, `branch <name>`, `checkout <name>`, `merge <name>`, `cherry-pick id: "<sha>"`.
- Commit types: `commit type: NORMAL` (default), `HIGHLIGHT`, `REVERSE`. Tags: `commit tag: "v1"`.

### mindmap

```
mindmap
  root((Mermaid))
    Diagrams
      Flowchart
      Sequence
      Class
    Themes
      default
      dark
      forest
    Renderers
      Browser
      mmdc
      Kroki
```

- Indentation defines hierarchy (2 spaces per level).
- Root node shape: `((text))` cloud, `(text)` rounded, `[text]` square, `))text((` bang.
- Icons: `::icon(fa fa-book)` (FontAwesome).

### timeline

```
timeline
    title Company history
    section Founding
        2018 : "Idea sketched on a napkin"
        2019 : "Incorporated"
    section Growth
        2021 : "Series A"
             : "First 10 customers"
        2023 : "Series B"
```

- `section` groups events into eras.
- Multiple events per date: continue with `:` on subsequent lines.
- Direction (11.14+): `direction LR|TD`.

## Per-type gotchas

| Type | Gotcha |
|---|---|
| `flowchart` | Lowercase `end` as node ID silently breaks. Node ID starting with `o` or `x` after `---` becomes a circle/cross edge. |
| `sequenceDiagram` | `style` / `classDef` / `linkStyle` silently ignored. Every block needs `end`. Participant names can't contain `<br>`. |
| `classDiagram` | `size` is an attribute, `size()` is a method — parens matter. Duplicate class names differing only by generic type not supported. |
| `stateDiagram-v2` | Old `stateDiagram` renders but is deprecated — use `-v2`. |
| `erDiagram` | Cardinality reads left-to-right, outer = max. `}|--||` means "many on the left, exactly one on the right". |
| `gantt` | `excludes weekends` skips inside tasks; consecutive tasks over a weekend show gaps. Task IDs cannot have spaces. |
| `pie` | Values must be > 0. No negatives. |
| `journey` | Scores must be integers 1..5. |
| `gitGraph` | Direction is postfix-colon: `gitGraph LR:`, not `gitGraph LR`. |
| `mindmap` | Indentation must be consistent (2 spaces). Root shape `((text))` looks like a cloud but is called "circle". |
| `timeline` | Section headings must be alone on a line. |
| `quadrantChart` | Points must be in `[0..1] × [0..1]`. |
| `architecture-beta` | Icons need `service <id>(iconify-icon)`. Register the iconify pack first. |

## Choosing between similar types

- **`flowchart` vs `architecture-beta`** — for a cloud topology diagram, `architecture-beta` looks great in a modern renderer but breaks on older GitHub. Fall back to `flowchart TB` with clustered subgraphs for hosts.
- **`sequenceDiagram` vs `flowchart`** — messages ordered in time → sequence. Branching / decisions / no time order → flowchart. Sequence rendering can get tall; consider `flowchart` if there are 20+ steps.
- **`gantt` vs `timeline`** — task durations / dependencies → `gantt`. Events at points in time → `timeline`.
- **`journey` vs `flowchart`** — subjective satisfaction across steps → `journey`. Objective process flow → `flowchart`.
- **`stateDiagram-v2` vs `flowchart`** — modes and transitions (finite state machine) → state. General branching → flowchart. State diagrams enforce single-start / single-end semantics.
- **`erDiagram` vs `classDiagram`** — persisted data model → ER. Runtime OO model → class.

## Version gates — where each type first shipped

Compiled from Mermaid release notes. If your target renderer is older than the gate, the diagram won't parse.

- Frontmatter `config` block: **10.5+**
- Sankey: **10.3+**
- Sequence bidirectional `<<->>` `<<-->>`: **11.0+**
- Architecture: **11.1+**
- New flowchart shapes (`A@{ shape: X }`) + icon/image shapes: **11.3+**
- Radar: **11.6+**
- Packet `+N` bit-count: **11.7+**
- Kanban: **11.x**
- Root-level `htmlLabels` (diagram-level deprecated): **11.12.3+**
- Treemap: **11.13+**
- Timeline `direction`: **11.14+**
- Event modeling, class nested namespaces (dot notation): **11.15+**
- Venn 3-circle, Ishikawa, Wardley, Cynefin, TreeView, Swimlane, Railroad: **11.15/11.16+**

If in doubt, drop an `info` diagram into the target and read the version.
