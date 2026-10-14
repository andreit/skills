# Canvas writes with `use_figma` (condensed)

Fallback rules for writing to Figma files when the official skill is not installed. `use_figma` runs plain JavaScript against the Figma plugin API. REST cannot create or edit canvas nodes, so this is the only route. Writes need a Full seat and edit access to the file. Confirm first (`destructive-ops.md`).

## Rules

- Inspect existing content before writing.
- Code runs with top-level `await`. Send data back with `return`; `console.log` output is not returned; `figma.notify` throws.
- Colors are 0-1 `{r,g,b}`; opacity goes on the paint. Fills and strokes are read-only arrays: clone, modify, reassign.
- `await figma.loadFontAsync(...)` before any text edit; check style names with `figma.listAvailableFontsAsync()`.
- Use `await figma.setCurrentPageAsync(page)` once per call (the sync setter throws). For multi-page work, issue parallel calls.
- Use auto layout for containers. Append the child before setting `HUG`/`FILL`; call `resize()` before `layoutSizing*`.
- Return every created or mutated node ID. Nothing persists between calls, so pass IDs as literals.
- Set `variable.scopes` explicitly on new variables.
- Place new top-level nodes away from (0,0) to avoid overlap.
- On error, follow the `safeToRetryWithoutCanvasRead` hint in the response.
- Screenshot (`get_screenshot`) once after composing and once after a fix.

## FigJam and Slides

Remote server only for the write tools. Official skills: `figma-generate-diagram`, `figma-use-figjam`, `figma-use-slides`.

| Task | Route |
|---|---|
| New diagram (flowchart, Gantt, state, sequence, architecture, ERD) | `generate_diagram` from Mermaid (use the `mermaid` skill if available) or a plain description; return the link. Other types: `use_figma` |
| Read a FigJam board | `get_figjam` (XML plus screenshots) |
| Edit FigJam or Slides content | `use_figma` with the rules above |
| New blank FigJam or Slides file | `create_new_file` (lands in drafts) |

Full rules: official `figma-use` skill, which is mandatory before `use_figma` when installed.
