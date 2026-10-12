# Design to code (condensed)

Fallback workflow for turning a Figma frame into code when the official skill is not installed. Needs the MCP server (`mcp-setup.md`); mind the quota (`limits-and-seats.md`).

1. Call `get_design_context` for the node with a screenshot. The screenshot is the visual target, never an asset to embed.
2. If the response is sparse, match child node IDs against the screenshot, then fetch the visible children in one parallel batch (use `get_metadata` first for large frames).
3. Returned code defaults to React + Tailwind. Treat it as a prototype: adapt it to the project's stack, components and responsive layout, not absolute positioning.
4. Look in the project and installed design libraries for components and tokens first and reuse them. Never hardcode a value that has a token. Use `get_variable_defs` for the tokens.
5. A Code Connect mapping wins: use the mapped component (`get_code_connect_map`).
6. Download every static asset (`download_assets`). Leave no temporary Figma asset URLs in code. Do not redraw SVGs.
7. Verify only the requested scope against the screenshot. Note out-of-scope mismatches without fixing them.

Optional: run the `create_design_system_rules` prompt once per project to save conventions.

Full rules: official `figma-design-to-code` skill.
