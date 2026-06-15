# Docs

Source: `gdocs/docs_tools.py`. Per-service page: https://workspacemcp.com/google-docs. Reference: https://workspacemcp.com/docs#google-docs. Service key: `docs`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `get_doc_content` | Core | Plain text content. |
| `create_doc` | Core | New doc with optional initial content. |
| `modify_doc_text` | Core | Insert / replace / format text. |
| `search_docs` | Extended | Find docs by name. |
| `find_and_replace_doc` | Extended | Global find + replace. **Destructive.** |
| `list_docs_in_folder` | Extended | List docs in a Drive folder. |
| `insert_doc_elements` | Extended | Insert table / list / page_break. |
| `update_paragraph_style` | Extended | Heading, alignment, line spacing, list type. |
| `get_doc_as_markdown` | Extended | Export as Markdown (preserves comments optionally). |
| `export_doc_to_pdf` | Extended | Save as PDF to Drive. |
| `insert_doc_image` | Complete | Image from Drive file ID or public URL. |
| `update_doc_headers_footers` | Complete | Headers / footers. |
| `batch_update_doc` | Complete | Multiple operations atomically. |
| `inspect_doc_structure` | Complete | Element tree + `total_length`. |
| `create_table_with_data` | Complete | Populated table from 2D string list. |
| `debug_table_structure` | Complete | Per-cell index dump for an existing table. |
| `list_document_comments` | Complete | List comments. |
| `manage_document_comment` | Complete | Create / reply / resolve. |
| `manage_doc_tab` | Complete (README) | Create / rename / delete / populate tabs. |

## OAuth scopes

- `readonly` → `documents.readonly` (+ `drive.readonly` for folder listing)
- `full` → `documents`

## Indexing — segment-aware, 1-based (mostly)

This is the **single biggest source of bugs** when editing Docs. Rules from the upstream API (https://developers.google.com/docs/api/concepts/structure):

1. The document has multiple **segments**: the body, plus a separate segment for each header, footer, and footnote.
2. Inside each segment, every character has an integer index.
3. The body's first character is at **index 1** (not 0). The end-of-segment marker is at `total_length`.
4. Insertion happens *before* the index you give; replacement covers `start_index` through `end_index - 1`.
5. Tables have their own nested indexing — each cell is a sub-segment.

**Practical rule: always call `inspect_doc_structure` before editing indices you can't compute.**

The MCP's tool descriptions occasionally say "0-based" for `modify_doc_text`. Treat that as a documentation quirk — the underlying API is 1-based and the safe approach is to inspect first.

## Editing patterns

### Append text to the end

```
1. inspect_doc_structure → note total_length (call it T)
2. modify_doc_text:
   document_id: …
   start_index: T - 1   (insert before the trailing newline)
   text: "New paragraph\n"
```

### Replace a known phrase globally

```
find_and_replace_doc:
  document_id: …
  find_text: "v1"
  replace_text: "v2"
  match_case: true
```

**Confirm with the user first** — this is global.

### Insert a heading and a list

```
1. modify_doc_text — insert "## Plan\n\n- step 1\n- step 2\n"
2. update_paragraph_style on the heading range — heading_level=2
3. insert_doc_elements — element_type="list", list_type="UNORDERED", index covering the list items
```

In practice, do this with `batch_update_doc` so the indices don't shift mid-sequence.

### Atomic multi-step edit with `batch_update_doc`

```json
{
  "operations": [
    { "insertText": { "location": { "index": 1 }, "text": "Heading\n" } },
    { "updateParagraphStyle": {
        "range": { "startIndex": 1, "endIndex": 8 },
        "paragraphStyle": { "namedStyleType": "HEADING_1" },
        "fields": "namedStyleType"
    } }
  ]
}
```

Atomic = either all operations succeed or none apply. Indices reflect the **starting** state; subsequent operations are applied to the post-prior-operation document state by the API.

### Insert a populated table

`create_table_with_data` is much easier than manually computing per-cell indices:

```json
{
  "document_id": "…",
  "index": 1234,            // from inspect_doc_structure 'total_length' - 1
  "table_data": [
    ["Quarter", "Revenue", "Growth"],
    ["Q1", "$100k", "10%"],
    ["Q2", "$120k", "20%"]
  ],
  "bold_headers": true
}
```

If you must edit an existing table, use `debug_table_structure` to dump cell indices and then `batch_update_doc` with `insertText` / `replaceAllText` per cell.

## Headers, footers, tabs

`update_doc_headers_footers` (`section_type`, `header_footer_type`) writes to the header/footer **segment**, which has its own indices. Don't try to splice the header via main-body indices.

`manage_doc_tab` (README) creates and populates tabs from Markdown — useful for multi-section docs. Not in older versions; confirm with `--cli list`.

## Markdown round-trip

`get_doc_as_markdown` preserves headings, lists, tables, links, and (optionally) comments. Pair with `import_to_google_doc` (Drive tool) to go Markdown → Doc → edited Doc → Markdown.

For comments, set `include_comments=true`. `comment_mode` controls how comments appear in the Markdown (inline anchors vs trailing list — exact options vary by version).

## PDF export

```json
{
  "document_id": "…",
  "pdf_filename": "Q3-OKRs.pdf",
  "folder_id": "<driveFolderId>"
}
```

Without `pdf_filename`, defaults to `<title>_PDF`. Without `folder_id`, saves to My Drive root.

## Comments

`list_document_comments` returns all comments and their replies. `manage_document_comment` creates, replies, or resolves.

Resolving a comment is **destructive** in the sense that it hides the thread from the default view. Confirm before resolving someone else's comment.

## Common pitfalls

- **Off-by-one when appending.** The end-of-body marker lives at `total_length`. Insert at `total_length - 1` to land before the final newline. Inserting *at* `total_length` may fail or produce extra spacing.
- **Forgetting segments.** Editing a header at body index `100` writes to the body, not the header. Use `update_doc_headers_footers` for headers/footers.
- **Index shift in sequential edits.** Each `modify_doc_text` insert shifts every later index. `batch_update_doc` handles this atomically; manual sequences need recomputation between calls (or use `find_and_replace_doc` / anchor text).
- **Tables aren't a single range.** A table at the body's index 200 spans many sub-indices for cells. `create_table_with_data` and `debug_table_structure` are the agent-friendly tools.
- **`find_and_replace_doc` matches globally.** Searching for "v1" replaces it everywhere including inside other words (e.g. "vv1ee"). Use `match_case=true` and pick disambiguating strings.
- **Inserting images by URL** requires the URL be publicly accessible from Google's fetchers. Drive file IDs are safer.

## Useful upstream links

- Structure & indexing: https://developers.google.com/docs/api/concepts/structure
- Best practices: https://developers.google.com/docs/api/how-tos/best-practices
- Format text: https://developers.google.com/docs/api/how-tos/format-text
- Batch update reference: https://developers.google.com/docs/api/reference/rest/v1/documents/batchUpdate
