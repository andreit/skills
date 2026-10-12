# FigJam and Slides

Diagrams, FigJam boards and slide decks through the Figma MCP server. Needs the remote server for the write tools.

| Task | Route |
|---|---|
| New diagram (flowchart, Gantt, state, sequence, architecture, ERD) | `generate_diagram` from Mermaid or a plain description |
| Read a FigJam board | `get_figjam` (XML plus screenshots) |
| Edit FigJam content | `use_figma`; defer to official `figma-use-figjam` |
| Edit Slides | `use_figma`; defer to official `figma-use-slides` |
| New blank FigJam or Slides file | `create_new_file` (lands in drafts) |

## Diagram flow

1. Draft the diagram in Mermaid using this repo's `mermaid` skill; validate the syntax.
2. Call `generate_diagram` by name with the Mermaid (or a description).
3. Return the resulting link to the user.
4. Only the listed diagram types are supported; for others, use `use_figma`.

`use_figma` writes follow `canvas-write.md` and `destructive-ops.md`.
