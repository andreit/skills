# Rate limits, seats and edit access

What the Figma MCP server allows per plan and seat, how to spend quota, and when to use REST instead. Figma may change these numbers.

Source: https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/

## Limits (read tools)

| Plan / seat | Calls | Per minute |
|---|---|---|
| Starter plan, or View/Collab seat on any plan | 20/month | n/a |
| Full/Dev seat, Professional | 200/day | 10 |
| Full/Dev seat, Organization | 200/day | 15 |
| Full/Dev seat, Enterprise | 600/day | 20 |
| Education plans | 200/day (same as Professional Full/Dev) | 10 |

Limits apply to tools that **read** data from Figma. Tools that write to files are said to be exempt, but the page does not list every write tool.

| Exempt (confirmed) | Notes |
|---|---|
| `whoami`, `create_new_file`, `add_code_connect_map` | Listed on the rate-limits page |
| `generate_figma_design` | Listed as exempt on the tools page |
| `use_figma` | Exemption **unconfirmed**; budget it as if limited |

## Edit access

Canvas writes need a Full seat and edit permission on the file; Dev seats get the higher read quota but are read-only. The user must belong to the plan that owns the file. Starter plans and View/Collab seats have 20 calls/month, so plan any work around that budget.

## Budgeting

- `get_metadata` once on a large frame, then one parallel batch of `get_design_context` on the chosen children.
- Reuse responses within the session; do not re-fetch unchanged nodes.
- Do not re-screenshot unchanged nodes.
- Batch IDs: `download_assets` takes up to 20 nodes per call.

## REST limits

Source: https://developers.figma.com/docs/rest-api/rate-limits/

REST has its own tiered limits per token, so it is **not** an unlimited escape hatch for View/Collab seats or Starter-plan files.

| Tier | Endpoints (`figma_api.py`) | View/Collab seat | Dev/Full seat |
|---|---|---|---|
| 1 | `file`, `nodes`, `images` | up to 20/month | 10-20/min by plan |
| 2 | `comments` and comment writes, dev resources, `variables` (read) | up to 5/min | 25-100/min by plan |
| 3 | `components`, `styles`, `variables-write` | up to 10/min | 50-150/min by plan |

Requests to a file in a Starter plan get Starter limits regardless of the caller's seat. A 429 makes the script exit 3; report the wait to the user.

## Switch to REST

Use `scripts/figma_api.py` (see `rest-api.md`) when the MCP server is absent, quota is exhausted (daily or per-minute), or the job is bulk reads or exports, within the REST limits above. REST cannot create or edit canvas nodes; if canvas writes are needed and quota is gone, stop and report the wait.
