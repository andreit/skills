# Figma REST API fallback

`scripts/figma_api.py` (Python 3 stdlib) covers all REST reads and the writes REST supports. Use it when MCP is absent or out of quota, or for bulk reads and exports. REST cannot create or edit canvas nodes; use MCP `use_figma` for that.

Source: https://developers.figma.com/docs/rest-api/

## MCP vs. REST

| Capability | MCP | REST |
|---|---|---|
| Reads (files, nodes, images, components, styles) | yes | yes |
| Create/edit canvas nodes | yes (`use_figma`) | no |
| Variables | yes | Enterprise only; POST needs Enterprise full member with edit access to the file |
| Comments | read | read and write |
| Dev resources | no | write may need a Dev/Full seat |
| New files, diagrams, Code Connect | yes | no |

## Commands

Token: set `FIGMA_TOKEN` in the shell or a secrets manager. Never paste it into chat or commit it; the script never prints it. Create the token with only the scopes needed.

| Command | Purpose | Scope |
|---|---|---|
| `parse-url URL` | Extract file key and node ID | none |
| `file KEY [--depth N]` | File tree | `file_content:read` |
| `nodes KEY IDS [--depth N]` | Specific nodes | `file_content:read` |
| `images KEY IDS [--format png\|jpg\|svg\|pdf] [--scale S]` | Render nodes to signed URLs | `file_content:read` |
| `components KEY`, `styles KEY` | Published components / styles | `file_content:read` |
| `comments KEY [--as-md]` | Read comments | `file_comments:read` |
| `dev-resources KEY [--node-ids IDS]` | Read dev resources | `file_dev_resources:read` |
| `variables KEY [--published]` | Read variables | `file_variables:read` |
| `comment-post KEY MSG [--node-id ID] [--reply-to ID]`, `reaction-post KEY CID EMOJI` | Write comments, reactions | `file_comments:write` |
| `comment-delete KEY CID`, `reaction-delete KEY CID EMOJI` | Delete them | `file_comments:write` |
| `dev-resource-create KEY NODE NAME URL`, `dev-resource-update ID [--name] [--url]`, `dev-resource-delete KEY ID` | Manage dev resources | `file_dev_resources:write` |
| `variables-write KEY PAYLOAD` | Bulk write variables | `file_variables:write` |

Run any command with `--help`; `--self-test` runs offline checks.

## URL rules

- Use `parse-url` on pasted links. Node IDs in URLs use dashes (`1-2`); the API wants colons (`1:2`).
- Branch links carry a branch key; most reads work on it, but dev resources and `variables --published` need the main file key.

## Gotchas

- `images` returns signed URLs that expire; download them promptly.
- Only the author can delete a comment or reaction.
- Replies to replies are not allowed.
- `variables-write` takes the bulk envelope (`variableCollections`, `variableModes`, `variables`, `variableModeValues`), applied in that order.
- Exit code 2 means rate-limited; report the wait to the user.
- A 403 from `variables` or `variables-write` usually means a non-Enterprise plan (or, for writes, not an Enterprise full member with edit access). Use MCP `get_variable_defs` to read and `use_figma` to write.

## Write flow

Write subcommands print the request and exit unless `--yes` is given.

1. Run without `--yes`; show the dry-run JSON to the user.
2. Get explicit confirmation (`destructive-ops.md`).
3. Re-run with `--yes`.
