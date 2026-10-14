# Figma skill — design

> Revised after a five-person review panel; the code is authoritative where this spec differs. Changes: `figjam-slides.md` was folded into `canvas-write.md`; the Resources section was removed; rate-limited is now exit 3; comments and dev resources always go through REST.

Date: 2026-10-12
Status: approved in brainstorming; pending written-spec review

## Intent

Add a `figma` skill to this repo that makes any compatible harness competent at Figma work
(design-to-code, canvas writes, FigJam/Slides, Code Connect) via the official Figma MCP server,
without duplicating Figma's own official skills.

**User decisions**
- Role: **umbrella router** (like `skills/github`) — detect setup, budget rate limits, route each task
  to the matching official Figma skill, fall back to condensed guidance when it is not installed.
- Fallback when MCP is unavailable or out of quota: **REST API script** covering all REST reads plus the
  writes REST supports (comments, reactions, dev resources, variables). Canvas/node edits have no REST
  endpoint and stay MCP-only.

**Success criteria**
- `./scripts/lint.sh` passes; `SKILL.md` ≤150 lines.
- Trigger prompts in `tests/figma.md` route to the skill; anti-triggers do not.
- `scripts/figma_api.py --self-test` passes with no network and no token.
- No duplication of Plugin API rule sets beyond a short condensed fallback.

## Research basis

- Figma MCP server: remote `https://mcp.figma.com/mcp` (OAuth) and desktop/local server (selection-based
  prompting only works on desktop). Tool list: https://developers.figma.com/docs/figma-mcp-server/tools-and-prompts/
- Clients catalog (OpenCode-compatible clients, Claude Code, Copilot CLI, Gemini/Antigravity, …):
  https://www.figma.com/mcp-catalog/
- Rate limits (https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/): Starter plan or
  View/Collab seats → 20 tool calls/month; Full/Dev seat on Pro/Org → 200/day, Enterprise → 600/day;
  per-minute caps 10/15/20 (Pro/Org/Ent). The limit targets read tools; confirmed exempt:
  `add_code_connect_map`, `create_new_file`, `whoami` (rate-limits page) and `generate_figma_design`
  (tools page). `use_figma` exemption is **unconfirmed** — docs must say so, not assert it.
- REST API write capability (https://developers.figma.com/docs/rest-api/scopes/): `file_comments:write`
  (comments + reactions), `file_dev_resources:write` (Dev seat), `file_variables:write` (Enterprise full
  members only), `webhooks:write`. No endpoint creates or edits nodes — canvas writes are Plugin API /
  MCP `use_figma` only.
- Official skills in `github.com/figma/mcp-server-guide/skills`: figma-use, figma-design-to-code,
  figma-generate-design, figma-generate-library, figma-code-connect, figma-create-new-file,
  figma-generate-diagram, figma-use-figjam, figma-use-slides, figma-use-motion, figma-implement-motion,
  figma-swiftui, figma-shaders, figma-generative-plugins. Each declares itself a mandatory prerequisite
  before its MCP tool (e.g. `figma-use` before `use_figma`).

## Approach

Route by official skill name; if not installed, read our condensed `references/<task>.md`, which
links to the official repo for the full rules. Rejected: always-own-references (drifts, ignores better
guidance) and an installer that fetches official skills (network/supply-chain step, scan-unfriendly).

## Files

```
skills/figma/
  SKILL.md
  scripts/detect.sh
  scripts/figma_api.py
  references/
    mcp-setup.md
    limits-and-seats.md
    tool-catalog.md
    design-to-code.md
    canvas-write.md
    figjam-slides.md
    rest-api.md
    destructive-ops.md
tests/figma.md
```

### SKILL.md (≤150 lines)

Frontmatter: `name: figma`, `license: MIT`, quoted `description` starting "Use when …" with concrete
triggers (figma.com URLs, "implement this Figma design", "export icons from Figma", "create a FigJam
diagram", "sync tokens/variables", "Code Connect", "set up the Figma MCP") and anti-triggers (Sketch,
Penpot, Adobe XD, Framer, Canva, generic CSS/UI work with no Figma source, Mermaid-only diagrams with
no FigJam target).

Sections, mirroring `skills/github/SKILL.md`: When to use · Operating principles · Workflow · Routing
table · Common task playbooks · Resources.

Operating principles:
1. Prefer MCP; use the REST script when MCP is missing or out of quota (reads, comments, dev resources,
   variables). Canvas edits are MCP-only — say so instead of attempting a workaround.
2. Never invent file keys, node IDs, component keys, or variable names — parse them from the URL or read them live.
3. Budget calls: `get_metadata` before large frames, then one parallel batch of `get_design_context` on children.
4. Defer to official skills when installed; they are the source of truth for their tools.
5. Confirm before writes to shared/team files and before anything that spends AI/Weave credits (see `references/destructive-ops.md`).
6. Never print tokens.
7. Report seat/plan limits plainly instead of working around them.

Workflow:
1. Run `scripts/detect.sh`.
2. Parse the Figma URL: `figma.com/(design|file|board|slides)/<fileKey>/...?node-id=<a>-<b>` → nodeId `<a>:<b>`. Branch URLs use the branch key.
3. Check budget (`references/limits-and-seats.md`).
4. Route via table.
5. Confirm destructive or credit-spending steps.
6. Verify (screenshot for visual work, re-read for writes).
7. Report constraints.

Routing table:

| Task | Official skill | Fallback reference |
|---|---|---|
| Implement a design in code | figma-design-to-code | design-to-code.md |
| Create/edit canvas, variables, components, screens | figma-use (+ figma-generate-design / figma-generate-library) | canvas-write.md |
| Code Connect mappings | figma-code-connect | tool-catalog.md |
| FigJam diagram, Slides | figma-generate-diagram / figma-use-figjam / figma-use-slides | figjam-slides.md |
| New blank file | figma-create-new-file | tool-catalog.md |
| Reads, comments, dev resources, variables without MCP / out of quota | — | rest-api.md + scripts/figma_api.py |

Out of scope (route to the official skill if present, otherwise say it is unsupported): shaders,
generative plugins, Weave, motion, SwiftUI.

### scripts/detect.sh (POSIX sh, executable)

Prints only facts, never secret values:
- MCP config presence mentioning `figma` in common harness config locations (OpenCode, Gemini CLI,
  Copilot CLI, Claude Code; user and project scope), and whether remote (`mcp.figma.com`) or desktop
  (localhost) is configured.
- Whether a Figma token env var is set (names only: `FIGMA_TOKEN`, `FIGMA_ACCESS_TOKEN`).
- Which official `figma-*` skills are installed in the known skills directories.
- `python3` availability for the REST script.
Always exits 0.

### scripts/figma_api.py (Python 3 stdlib, executable)

- Read subcommands: `file <key> [--depth N]`, `nodes <key> <ids>`, `images <key> <ids> [--format png|svg|pdf|jpg] [--scale N]`,
  `variables <key>` (local variables; Enterprise-only, 403 → explain), `components <key>`, `styles <key>`,
  `comments <key>`, `dev-resources <key> [--node-ids ...]`, `parse-url <url>`.
- Write subcommands (each requires `--yes`; without it, print the method, path and body that would be
  sent and exit 0 — a built-in dry run):
  - `comment-post <key> <message> [--node-id ID] [--reply-to COMMENT_ID]` → `POST /v1/files/:key/comments`
  - `comment-delete <key> <comment_id>` → `DELETE /v1/files/:key/comments/:id`
  - `reaction-post|reaction-delete <key> <comment_id> <emoji>` → `/v1/files/:key/comments/:id/reactions`
  - `dev-resource-create <key> <node_id> <name> <url>` → `POST /v1/dev_resources`
  - `dev-resource-update <id> [--name] [--url]` → `PUT /v1/dev_resources`
  - `dev-resource-delete <key> <id>` → `DELETE /v1/files/:key/dev_resources/:id`
  - `variables-write <key> <payload.json>` → `POST /v1/files/:key/variables` (bulk envelope passed through
    as-is; Enterprise-only)
  - Exact request shapes are verified against the official endpoint docs during implementation.
- Base URL `https://api.figma.com/v1`; header `X-Figma-Token`.
- Token loaded via a `load_secret()` helper that reads `FIGMA_TOKEN` (fallback `FIGMA_ACCESS_TOKEN`); never printed; clear error if missing.
- Output: JSON to stdout.
- Errors: 429 → honor `Retry-After` once, then exit 2 with message. 403/404 → name the likely cause (missing write scope, Dev seat, Enterprise-only, wrong key). Other errors → exit 1.
- `--self-test`: assert-based checks of URL parsing (design/file/board URLs, `node-id` dash→colon, branch URLs, missing node-id) and that a write without `--yes` performs no request. No network.
- Skipped: webhooks (`webhooks:write`) — not design work; add if a use case appears.

### references/

- `mcp-setup.md`: remote vs. desktop trade-offs; per-harness config snippets (OpenCode `opencode.json`, Gemini CLI settings, Copilot CLI, Claude Code `claude mcp add`); OAuth flow; enabling desktop server in the Figma app; troubleshooting.
- `limits-and-seats.md`: limit table, exempt tools, budgeting tactics, when to switch to REST, REST tier limits note.
- `tool-catalog.md`: read / write / Code Connect / FigJam tools, one line each, remote-only flags, `create_design_system_rules` prompt.
- `design-to-code.md`: condensed rules (request a screenshot as the visual target; sparse response → drill into children in parallel; adapt the returned React+Tailwind code to the project stack; reuse existing components/tokens; Code Connect wins; download all assets, no temporary Figma URLs; verify against the screenshot). Link to the official skill.
- `canvas-write.md`: top Plugin API rules (return values, top-level await, colors 0–1, clone fills, load fonts before text edits, `setCurrentPageAsync` once per call, auto-layout before HUG/FILL, return all node IDs, explicit variable scopes, position away from 0,0, `safeToRetryWithoutCanvasRead`). Link to official `figma-use`.
- `figjam-slides.md`: `generate_diagram` (pairs with this repo's `mermaid` skill for source), FigJam reads via `get_figjam`, Slides via `use_figma`.
- `rest-api.md`: MCP-vs-REST capability table (REST cannot edit nodes), endpoint table, PAT scopes per subcommand (read: `file_content:read`, `file_comments:read`, `file_dev_resources:read`, `file_variables:read`; write: `file_comments:write`, `file_dev_resources:write`, `file_variables:write`) with least-privilege advice, plan/seat gates (variables = Enterprise, dev resources = Dev seat), `figma_api.py` usage, URL parsing rules, images endpoint returns signed URLs that expire.
- `destructive-ops.md`: confirm list: any `use_figma` mutation on a file the user didn't create in this session, deletions, variable/collection changes in shared libraries, `send_code_connect_mappings`/`add_code_connect_map` on shared components, `generate_image` (AI credits), Weave runs, `create_new_file` team placement; REST `comment-delete`
(not undoable), `variables-write` (bulk, shared library impact), `dev-resource-delete`. With undo notes
(version history covers canvas/variables, not comments).

### tests/figma.md

Should trigger: implementing a Figma frame from a URL; "pull design tokens from this Figma file into
Tailwind config"; "export these icons from Figma as SVG"; "create a FigJam flowchart of our auth flow";
"add a Button component with variants to my Figma library"; "set up the Figma MCP server in OpenCode";
"I'm out of Figma MCP calls, can you still read this file?"; "map our React components with Code Connect";
"reply to the design review comments on this Figma file"; "attach the Storybook link to this Figma component
as a dev resource".

Should not trigger: Sketch, Penpot, Adobe XD, Framer, Canva tasks; "write CSS for a card" without a
Figma source; "draw a Mermaid sequence diagram" with no FigJam target; Adobe Portfolio site edits.

## Error handling

- MCP missing → offer setup (`mcp-setup.md`) or REST reads.
- Quota exhausted → say so, switch to REST for reads; writes are blocked until quota resets or the plan changes.
- Official skill missing → condensed reference, plus a one-line pointer to install the official skills.
- REST 403 on variables → Enterprise-only; suggest MCP `get_variable_defs` (read) / `use_figma` (write).
- Canvas edit requested with MCP out of quota or absent → state that REST cannot edit nodes; offer to queue the change as a Figma comment instead.

## Testing

- `./scripts/lint.sh` green.
- `skills/figma/scripts/figma_api.py --self-test` passes.
- `sh -n skills/figma/scripts/detect.sh` and a run in this repo exits 0 and prints no secret values.
- Manual: install with `--target claude`, try two trigger and two anti-trigger prompts in a new session.
