# Service selection

When the user describes a task, multiple Google Workspace services could plausibly satisfy it. Pick the right one before reaching for tools.

## Decision matrix

| User wants… | Use | Don't use | Why |
|---|---|---|---|
| Send a message to a person | **Gmail** | Chat (consumer can't, Workspace coworkers may prefer Chat) | Universal reach. |
| Notify a team channel | **Chat** (Workspace only) | Gmail to a mailing list | Threaded, async, ambient. Falls back to Gmail for non-Workspace. |
| Long-form prose / report | **Docs** | Sheets, Slides | Best authoring surface; exports to PDF/Markdown cleanly. |
| Tabular data, formulas, aggregates | **Sheets** | Docs tables | Range ops, formulas, conditional formatting are first-class. |
| Visual deck for a meeting | **Slides** | Docs | Per-slide layouts, transitions, thumbnails. |
| Collect structured input from people | **Forms** | Sheets-shared, Docs comments | Built-in validation, response endpoint, can sink to a Sheet. |
| Scheduled, time-bounded event with attendees | **Calendar** | Tasks | Has timezones, attendees, RRULE, RSVPs. |
| Personal to-do with a due date | **Tasks** | Calendar | Simpler, integrates with Gmail/Calendar sidebar, no attendees. |
| Share a folder with a group | **Drive** (`manage_drive_access`) | Email the link | Persistent ACL, not a one-shot link. |
| Get a one-time download URL | **Drive** (`get_drive_file_download_url`) | Email the file | Expires; doesn't grant ongoing access. |
| Search the web from inside an agent | **Custom Search** (Programmable Search Engine) | "Just Google it" | Needs a configured engine + API key + quota. |
| Run logic that touches Sheets + Drive + Calendar atomically | **Apps Script** | Stitch MCP tools | Atomic, can run on a schedule (triggers). |
| Read a Google Doc as Markdown | **Docs** `get_doc_as_markdown` | Drive `get_drive_file_content` with export | The Docs MCP version preserves comments and structure better. |

## Create-new file: native vs Drive blob

| You want… | Use | Notes |
|---|---|---|
| A new Doc/Sheet/Slide/Form | `create_doc` / `create_spreadsheet` / `create_presentation` / `create_form` | Returns a fully editable Google file with a real ID. |
| A new Doc *from* Markdown/DOCX | `import_to_google_doc` | Handles `md`, `markdown`, `docx`, `txt`, `html`, `rtf`, `odt`. |
| A new Sheet *from* CSV/XLSX | `import_to_google_sheets` (if available — README-only on some versions) | Otherwise fall back to `create_spreadsheet` + `modify_sheet_values`. |
| A new Slides deck *from* PPTX | `import_to_google_slides` (if available — README-only on some versions) | Otherwise create empty + batch update. |
| A plain text/PDF/binary file in Drive | `create_drive_file` | Pass `mime_type` and either `content` or `fileUrl`. |
| A new folder | `create_drive_folder` | `parent_folder_id` defaults to `"root"`. |

## Read-modify-write patterns

| Pattern | Preferred shape |
|---|---|
| Inspect → modify → verify a Doc | `inspect_doc_structure` → `batch_update_doc` → `get_doc_content` or `get_doc_as_markdown` |
| Inspect → modify → verify a Sheet | `get_spreadsheet_info` → `modify_sheet_values` → `read_sheet_values` |
| Inspect → modify → verify Slides | `get_presentation` (+ optional `get_page_thumbnail`) → `batch_update_presentation` → `get_page_thumbnail` |
| Bulk message ops | `search_gmail_messages` → `get_gmail_messages_content_batch` (≤25) → `batch_modify_gmail_message_labels` |
| Bulk contact ops | `list_contacts` / `search_contacts` → `manage_contacts_batch` |

## When two tools overlap

- **`update_drive_file` vs `manage_drive_access`** — `update_drive_file` is for *metadata* (name, description, parents); `manage_drive_access` is for *permissions* (who can read/write). Don't try to share by setting `description = "shared with bob"`.
- **`modify_sheet_values` with `clear_values=True` vs deleting the sheet** — `clear_values` removes cell contents; `create_sheet` adds a sheet but there is no `delete_sheet` MCP tool. To remove a sheet, write an Apps Script function or use `batch_update_doc`-style native API request.
- **`manage_event` "delete" vs `manage_calendar` "delete"** — `manage_event` deletes one event; `create_calendar` (README-only) and the Calendar API as a whole can delete entire calendars. The MCP does not currently expose a `delete_calendar` tool — confirm with `--cli list`.
- **`get_doc_as_markdown` vs `get_doc_content`** — Markdown preserves headings, lists, tables, optional comments. Plain content is, well, plain. Default to Markdown when you'll render or process the text downstream.
- **`draft_gmail_message` vs `send_gmail_message`** — Always prefer drafts when the user hasn't explicitly approved sending. Drafts can be reviewed in Gmail UI and sent later.

## When MCP doesn't expose the operation

Some Workspace operations don't have a dedicated MCP tool yet. Fallbacks:

| Operation | Workaround |
|---|---|
| Move a Drive file between folders | `update_drive_file` with `add_parents` and `remove_parents`. |
| Bulk-share many files | Loop `manage_drive_access` (no batch tool). For >50 files, consider Apps Script. |
| Delete an entire calendar | Not exposed. Use the Calendar API directly via a script. |
| Delete a sheet/tab | Not exposed. Use `batch_update_doc`-style native call in Apps Script. |
| Change a Form question | `batch_update_form` with `updateItem` requests (Forms API). |
| Forward a Gmail message | Not exposed. Use `get_gmail_message_content` to fetch the body, then `send_gmail_message` with the assembled content. |
| Schedule recurring Apps Script | Set up a time-based trigger via `manage_deployment` and Apps Script trigger config; not all of this is MCP-exposed. |
| Cross-app automation | Almost always: write an Apps Script and deploy it. The MCP is a thin REST wrapper, not a workflow engine. |

## What about Gemini / NotebookLM / Keep / Sites / Drawings?

The Workspace MCP server does not expose:

- **Gemini for Workspace** (no public API for agent use).
- **NotebookLM** (no public API).
- **Google Keep** (no public API; deprecated v1 was internal-only).
- **Google Sites** (Sites API exists but is not in the MCP).
- **Google Drawings** (no public API).

If asked, say so plainly and suggest the user export to a covered surface (e.g. Keep → Tasks export, Sites → Drive HTML).
