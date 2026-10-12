# Destructive and costly operations

Every operation below needs **explicit user confirmation** first. State the exact target (file, node, comment) and get a clear yes before running. If an operation cannot be undone, say so.

| Operation | Why confirm | Undo |
|---|---|---|
| `use_figma` mutations on files not created in this session | Edits real team work | Version history |
| Deleting nodes, pages or components | Breaks instances and layouts | Version history |
| Variable or collection changes in shared libraries | Published consumers may update | Version history (consumers may already have updated) |
| `add_code_connect_map` / `send_code_connect_mappings` on shared components | Changes mappings others rely on | Remap |
| `create_new_file` with team or org placement | Clutters a shared space | Delete the file |
| `generate_image` | Spends AI credits | Not refundable |
| Weave runs (out of scope) | Spend credits | Not refundable |
| REST `comment-delete` | Removes a comment and its thread | **Not undoable** |
| REST `reaction-delete` | Removes a reaction | Re-add |
| REST `dev-resource-delete` | Removes a link | Re-create |
| REST `variables-write` | Bulk change to variables | Version history |

REST write commands dry-run by default; show the output, then re-run with `--yes` only after the user agrees. Lower-risk writes (`comment-post`, `reaction-post`) still need the user to approve the text.
