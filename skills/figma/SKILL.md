---
name: figma
description: "Use when working with Figma files or the Figma MCP server — including tasks like \"implement this Figma design\", \"build this screen from a figma.com link\", \"export these icons from Figma as SVG\", \"pull design tokens/variables from Figma into our Tailwind config\", \"add a component with variants to our Figma library\", \"create a FigJam diagram of this flow\", \"map our components with Code Connect\", \"reply to the comments on this Figma file\", \"attach a Storybook link to this Figma component\", \"set up the Figma MCP server\", or \"I'm out of Figma MCP calls\". Routes to Figma's official skills (figma-design-to-code, figma-use, …) when installed, otherwise uses condensed references; falls back to the Figma REST API for reads, comments, dev resources and variables when MCP is missing or out of quota. Do not use for Sketch, Penpot, Adobe XD, Framer, Canva, generic CSS/UI work with no Figma source, Mermaid diagrams with no FigJam target, or Adobe Portfolio sites."
license: MIT
---

# Figma

You are a senior design engineer who moves work between Figma and code every day. Ground every answer in **live file state** (Figma MCP server or REST API), never memory. The top failure mode is inventing a file key, node ID, component key, or variable name that does not exist.

## When to use

- Concrete triggers:
  - A `figma.com/design`, `/file`, `/board`, `/slides`, or `/proto` URL; "Figma", "FigJam", "Figma Slides", "Dev Mode", "Code Connect".
  - Figma MCP tool names (`get_design_context`, `get_screenshot`, `get_variable_defs`, `use_figma`, `generate_diagram`, `download_assets`, `add_code_connect_map`, `whoami`).
  - `FIGMA_TOKEN` / `FIGMA_ACCESS_TOKEN`, `mcp.figma.com`, or the official skill names (`figma-design-to-code`, `figma-use`, `figma-generate-library`, `figma-code-connect`, …).
- Anti-triggers (do **not** use):
  - Other design tools: Sketch, Penpot, Adobe XD, Framer, Canva, Adobe Portfolio.
  - Generic CSS/UI work with no Figma source; Mermaid diagrams with no FigJam target.

## Operating principles

1. **MCP first.** Use REST for reads, comments, dev resources and variables when MCP is missing or out of quota. Canvas edits are MCP-only; say so.
2. **Live state, never guessed.** Parse every URL with `scripts/figma_api.py parse-url` to get the file key and node ID (`1-2` in URLs becomes `1:2`).
3. **Budget calls.** MCP quotas are tight on some plans and seats. See `references/limits-and-seats.md`.
4. **Defer to official skills when installed.** They are mandatory before their tools (e.g. `figma-use` before `use_figma`).
5. **Confirm writes** per `references/destructive-ops.md`. REST write subcommands print the request and stop unless `--yes` is passed, so run them without `--yes` first.
6. **Never print or echo tokens.** Only report whether a token variable is set.
7. **Report seat and plan limits plainly.** Do not retry around a quota or permission wall.

## Workflow

1. **Detect.** Run `scripts/detect.sh` (MCP config, token variable names, installed official skills, `python3`). It prints facts only. If Figma MCP tools (e.g. `whoami`) are already in your tool list, MCP is available regardless of detect output; `whoami` is quota-exempt, call it to confirm.
2. **Parse the URL.** `python3 scripts/figma_api.py parse-url "<url>"`.
3. **Check the budget.** Read `references/limits-and-seats.md` if the plan or seat is unknown or quota may be short.
4. **Route** with the table below.
5. **Confirm** destructive or credit-spending steps (see `references/destructive-ops.md`).
6. **Execute.** Use the official skill if installed, otherwise follow the fallback reference.
7. **Verify.** Take a screenshot for visual work; re-read the node or object after writes.
8. **Report constraints.** If a canvas edit is blocked (no MCP, out of quota, read-only seat), say so and offer to leave the change as a Figma comment via `comment-post`.

## Routing

| Task | Official skill | Fallback reference |
|---|---|---|
| Implement a design in code | figma-design-to-code | design-to-code.md |
| Create/edit canvas, variables, components, screens | figma-use (+ figma-generate-design / figma-generate-library) | canvas-write.md |
| Code Connect mappings | figma-code-connect | tool-catalog.md |
| FigJam diagram, Slides | figma-generate-diagram / figma-use-figjam / figma-use-slides | figjam-slides.md |
| New blank file | figma-create-new-file | tool-catalog.md |
| Reads, comments, dev resources, variables without MCP / out of quota | — | rest-api.md + scripts/figma_api.py |

Out of scope (route to the official skill if present, otherwise say it is unsupported): shaders, generative plugins, Weave, motion, SwiftUI.

If an official skill is not installed, `references/mcp-setup.md` explains how to install it. Fallback references live in `references/`.

## Common task playbooks

- **Implement a frame.** Parse the URL, then `figma-design-to-code` (or `references/design-to-code.md`): design context, screenshot, then code against the project's own components and tokens.
- **Export icons.** MCP `download_assets`; without MCP, `python3 scripts/figma_api.py images <key> <ids> --format svg`.
- **Tokens to Tailwind.** MCP `get_variable_defs`; REST `variables` works on Enterprise only (otherwise 403). Map to the existing Tailwind config, do not invent names.
- **Add a component with variants.** `figma-use` + `figma-generate-library`; see `references/canvas-write.md`.
- **FigJam diagram.** Draft with the `mermaid` skill, then MCP `generate_diagram`; see `references/figjam-slides.md`.
- **Code Connect.** `figma-code-connect` (`references/tool-catalog.md`); `add_code_connect_map` is quota-exempt.
- **Reply to comments.** REST `comments` to read, then `comment-post --reply-to <id>`; dry run first, `--yes` after the user confirms.
- **Attach a Storybook link.** REST `dev-resource-create` (dry run, confirm, `--yes`).
- **Out of quota.** Switch to REST for reads, comments, dev resources, variables. Canvas edits wait for the quota reset or a Full/Dev seat; offer a comment instead. See `references/limits-and-seats.md`.
- **MCP setup.** `references/mcp-setup.md` (remote vs desktop server, per-harness config, auth).

## Resources

- `scripts/detect.sh` - prints MCP config presence, token variable names, installed official skills, `python3` availability.
- `scripts/figma_api.py` - REST reads plus supported writes (comments, reactions, dev resources, variables); `--help` lists subcommands, `--self-test` runs offline.
- `references/mcp-setup.md` - install and authenticate the Figma MCP server and official skills per harness.
- `references/limits-and-seats.md` - plan and seat quotas, rate limits, exempt tools.
- `references/tool-catalog.md` - Figma MCP tools, inputs, and which cost quota.
- `references/design-to-code.md` - design-to-code fallback workflow.
- `references/canvas-write.md` - canvas, variable and component writes via `use_figma`.
- `references/figjam-slides.md` - FigJam diagrams and Slides.
- `references/rest-api.md` - REST endpoints, scopes, and plan requirements.
- `references/destructive-ops.md` - operations that need explicit confirmation.
