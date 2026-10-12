# Figma MCP tool catalog

One line per tool in scope, grouped by use. "Remote-only" = yes: remote server only (desktop lacks it); no: available on both. Call tools by exact name.

Source: https://developers.figma.com/docs/figma-mcp-server/tools-and-prompts/

## Read

| Tool | Does | Remote-only |
|---|---|---|
| `whoami` | Email, plans, seat types (rate-limit exempt) | yes |
| `get_design_context` | Design context and code for a layer/selection; main design-to-code tool | no |
| `get_metadata` | Sparse XML outline of a selection; top-level pages if no `nodeId` | no |
| `get_screenshot` | PNG screenshot of one node | no |
| `get_variable_defs` | Variables and styles used in a selection | no |
| `search_design_system` | Search libraries for components, variables, styles (multiple queries) | yes |
| `get_libraries` | Subscribed and available libraries | yes |
| `download_assets` | Temporary URLs for exports or source images; max 20 nodes per call; scale 0.01-4x; PNG/JPG/SVG/PDF | yes |
| `get_figjam` | FigJam diagram to XML with screenshots (FigJam files only) | no |

## Write

| Tool | Does | Remote-only |
|---|---|---|
| `use_figma` | General create/edit/inspect for Design, FigJam and Slides via plugin JS | yes |
| `generate_figma_design` | Send live web UI to Figma as design layers; needs edit access on existing files | yes |
| `create_new_file` | Blank Design, FigJam or Slides file; goes to drafts (asks team/org if several) | yes |
| `upload_assets` | Upload PNG, JPG, GIF or WebP images, 10 MB max each | yes |
| `generate_image` | Raster image, downloadable within 7 days, not placed on canvas; spends AI credits | yes |

## Code Connect

| Tool | Does | Remote-only |
|---|---|---|
| `get_code_connect_map` | Node ID to code component mappings (filter `clientFrameworks`, `clientLanguages`) | no |
| `add_code_connect_map` | Map a node to a code component (rate-limit exempt) | no |
| `get_code_connect_suggestions` | Suggest mappings (Figma-prompted flow) | no |
| `send_code_connect_mappings` | Confirm suggested mappings | no |
| `get_context_for_code_connect` | Component metadata for Code Connect templates | yes |

## FigJam and Slides

| Tool | Does | Remote-only |
|---|---|---|
| `generate_diagram` | FigJam diagram from Mermaid or text: flowchart, Gantt, state, sequence, architecture, ERD | yes |
| `get_figjam` | Read a FigJam board | no |
| `use_figma` | Edit FigJam and Slides content | yes |

## Prompt

| Prompt | Does |
|---|---|
| `create_design_system_rules` | Generates a rule file giving agents design-system and codebase context; save it under `rules/` or `instructions/`. Not every client supports MCP prompts. |

## Out of scope

Weave tools (`weave_*`), shaders, generative plugins, and motion tools: use the matching official skills (`figma-shaders`, `figma-generative-plugins`, `figma-use-motion`, ...).
