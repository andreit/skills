# Rate limits, seats and edit access

What the Figma MCP server allows per plan and seat, how to spend quota, and when to use REST instead. Figma may change these numbers.

Source: https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/

## Limits (read tools)

| Plan | View / Collab seat | Full / Dev seat |
|---|---|---|
| Starter | Monthly cap | Monthly cap (the page describes it as the upgrade case) |
| Professional | Monthly cap | 200/day, 10/min |
| Organization | Monthly cap | 200/day, 15/min |
| Enterprise | Monthly cap | 600/day, 20/min |

The monthly cap for Starter and View/Collab seats is **6 tool calls/month** in this skill's notes; the current official page says **20 per month**. Treat it as "very small", and do not plan work around it. Education plans: 200/day, 10/min.

Limits apply to tools that **read** data from Figma. Tools that write to files are said to be exempt, but the page does not list every write tool.

| Exempt (confirmed) | Notes |
|---|---|
| `whoami`, `create_new_file`, `add_code_connect_map` | Listed on the rate-limits page |
| `generate_figma_design` | Listed as exempt on the tools page |
| `use_figma` | Exemption **unconfirmed**; budget it as if limited |

## Edit access

Starter, View and Collab seats are effectively read-only for this skill: they have a handful of calls and cannot sensibly write. Writes need edit permission on the file and a Full seat. The user must belong to the plan that owns the file.

## Budgeting

- `get_metadata` once on a large frame, then one parallel batch of `get_design_context` on the chosen children.
- Reuse responses within the session; do not re-fetch unchanged nodes.
- Do not re-screenshot unchanged nodes.
- Batch IDs: `download_assets` takes up to 20 nodes per call.

## Switch to REST

Use `scripts/figma_api.py` (see `rest-api.md`) when the MCP server is absent, quota is exhausted (daily or per-minute), or the job is bulk reads or exports. REST cannot create or edit canvas nodes; if canvas writes are needed and quota is gone, stop and report the wait.
