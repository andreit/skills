# Drive

Source: `gdrive/drive_tools.py`. Per-service page: https://workspacemcp.com/google-drive. Reference: https://workspacemcp.com/docs#google-drive. Service key: `drive`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `search_drive_files` | Core | Drive query search. |
| `get_drive_file_content` | Core | Read content (auto-exports Google native files). |
| `get_drive_file_download_url` | Core | Local path or `/attachments/{id}` URL for download. |
| `create_drive_file` | Core | Create from inline content or `fileUrl`. |
| `create_drive_folder` | Core | New folder. |
| `import_to_google_doc` | Core | MD/DOCX/HTML/etc. → Google Doc. |
| `import_to_google_slides` | Core (README) | PPTX/ODP → Google Slides. May not be in older versions. |
| `import_to_google_sheets` | Core (README) | XLSX/CSV → Google Sheets. May not be in older versions. |
| `get_drive_shareable_link` | Core | Get the public-shareable URL. |
| `list_drive_items` | Extended | List folder contents. |
| `copy_drive_file` | Extended | Copy with optional rename and parent. |
| `update_drive_file` | Extended | Metadata + move (parents). |
| `manage_drive_access` | Extended | grant / revoke / update / transfer_ownership. |
| `set_drive_file_permissions` | Extended | Link sharing + writers-can-share toggle. |
| `get_drive_file_permissions` | Complete | Detailed permission entries. |
| `check_drive_file_public_access` | Complete | Is this file anyone-with-link or public? |

## OAuth scopes

- `readonly` → `drive.readonly`
- `full` → `drive` (entire Drive incl. permissions). `drive.file` (only files this app created/opened) is also a valid Google scope but not the MCP's default mapping.

## Drive query syntax — the essentials

Different from Gmail. Reference: https://developers.google.com/drive/api/guides/ref-search-terms.

| Field | Operator(s) | Example |
|---|---|---|
| `name` | `=`, `!=`, `contains` | `name contains 'budget'` |
| `mimeType` | `=`, `!=`, `contains` | `mimeType = 'application/pdf'` |
| `parents` | `in` | `'1AaBb…' in parents` |
| `trashed` | `=` | `trashed = false` |
| `starred` | `=` | `starred = true` |
| `sharedWithMe` | (no operator) | `sharedWithMe` |
| `modifiedTime` | `>`, `<`, `>=`, `<=` | `modifiedTime > '2026-01-01T00:00:00'` |
| `createdTime` | same | `createdTime >= '2025-01-01'` |
| `fullText` | `contains` | `fullText contains 'invoice'` |
| `owners` | `in` | `owners in 'alice@example.com'` |
| `writers` / `readers` | `in` | `writers in 'bob@example.com'` |
| `properties has { key='k' and value='v' }` | nested | Custom properties. |
| `appProperties` | same | App-specific properties. |

Combine with `AND`, `OR`, `NOT` (uppercase). String literals use **single quotes**.

Examples:

- All PDFs in a folder, not trashed: `'<folderId>' in parents and mimeType = 'application/pdf' and trashed = false`
- Shared docs modified this year: `sharedWithMe and mimeType = 'application/vnd.google-apps.document' and modifiedTime >= '2026-01-01'`
- My folders: `mimeType = 'application/vnd.google-apps.folder' and 'me' in owners and trashed = false`

## Google-native MIME types

| Type | MIME |
|---|---|
| Folder | `application/vnd.google-apps.folder` |
| Doc | `application/vnd.google-apps.document` |
| Sheet | `application/vnd.google-apps.spreadsheet` |
| Slide deck | `application/vnd.google-apps.presentation` |
| Form | `application/vnd.google-apps.form` |
| Drawing | `application/vnd.google-apps.drawing` |
| Map | `application/vnd.google-apps.map` |
| Shortcut | `application/vnd.google-apps.shortcut` |
| Site | `application/vnd.google-apps.site` |
| Script | `application/vnd.google-apps.script` |

Native files have **no raw bytes** — `get_drive_file_content` auto-exports them (default: Docs → text, Sheets → CSV, Slides → text, depending on tier). For PDFs, use `export_doc_to_pdf` (Docs) or `get_drive_file_download_url` with `export_format="application/pdf"`.

Full conversion table: https://developers.google.com/drive/api/guides/mime-types.

## File IDs

Extract from URLs:

| URL pattern | ID location |
|---|---|
| `https://docs.google.com/document/d/<ID>/edit` | Docs file. |
| `https://docs.google.com/spreadsheets/d/<ID>/edit` | Sheets file. `#gid=<n>` is the tab ID. |
| `https://docs.google.com/presentation/d/<ID>/edit` | Slides file. |
| `https://docs.google.com/forms/d/<ID>/edit` | Forms file. |
| `https://drive.google.com/file/d/<ID>/view` | Any Drive file. |
| `https://drive.google.com/drive/folders/<ID>` | Folder. |
| `https://drive.google.com/drive/u/0/folders/<ID>` | Same, account-scoped. |

## Sharing & permissions

`manage_drive_access` actions:

| Action | Required args | Effect |
|---|---|---|
| `grant` | `share_with`, `role` | Add a user/group/domain permission. |
| `revoke` | `permission_id` | Remove a specific permission. **Destructive.** |
| `update` | `permission_id`, `role` | Change role. |
| `transfer_ownership` | `share_with` | Hand off ownership (same Workspace org only). **Destructive.** |

Roles (Google's vocabulary): `reader`, `commenter`, `writer`, `owner`. `fileOrganizer` and `organizer` exist for shared drives but check tool support.

`set_drive_file_permissions`:

- `link_sharing`: `"restricted"` (only explicitly shared people), `"anyone"` (anyone with the link). Setting `"anyone"` is destructive — confirm.
- `writers_can_share`: whether editors can re-share.

`get_drive_file_permissions` returns the full ACL — use it to audit before granting.

`check_drive_file_public_access` is a quick "is this file world-readable?" check.

## Shared drives

When a file lives in a shared drive (a.k.a. Team Drive), pass `drive_id` to `search_drive_files`. The MCP handles `supportsAllDrives=true` internally. Shared drives have their own ACLs (managers, content managers, contributors, commenters, viewers) — `manage_drive_access` still works but the role names differ.

## Move vs copy vs share

| You want… | Use |
|---|---|
| Same file in another folder | `update_drive_file` with `add_parents=<newFolderId>`. |
| File in two folders | `update_drive_file` with only `add_parents` (don't remove existing). |
| Duplicate of the file | `copy_drive_file`. |
| Move into another folder | `update_drive_file` with `add_parents` AND `remove_parents`. |
| Let someone else see it | `manage_drive_access` `grant` — not "move into their folder". |

## Import helpers

`import_to_google_doc` (always available), `import_to_google_slides` and `import_to_google_sheets` (README-listed; may not be on older versions). Three input modes:

- `content` — inline text (works for `md`, `markdown`, `txt`, `html`, `rtf`).
- `file_path` — local file (works for binary like `docx`, `odt`).
- `file_url` — fetch from http/https.

Pass `source_format` to disambiguate. Returns the new Google file's ID.

## Common pitfalls

- **Drive query syntax ≠ Gmail.** Drive uses field-operator-value with single-quoted strings. Gmail uses `from:`-style operators. Mixing them returns zero hits.
- **Folder IDs in `parents` queries need single quotes.** `'1AaBb…' in parents` works; `1AaBb… in parents` does not.
- **`trashed = false` filter** — without it, your query may include trashed files.
- **Native Google files have no `size` or raw download.** `get_drive_file_content` auto-exports; for explicit format control use `get_drive_file_download_url` with `export_format`.
- **`transfer_ownership` is org-scoped.** Only works between accounts in the same Workspace org.
- **`fileUrl` in `create_drive_file` supports `file://`.** This crosses the local file boundary — restricted to `WORKSPACE_ATTACHMENT_DIR` + `ALLOWED_FILE_DIRS`.
- **`remove_parents` on the only parent orphans the file** — it lands in "Shared with me" or becomes orphaned. Always add new parents in the same call when moving.

## Useful upstream links

- API guide: https://developers.google.com/drive/api/guides
- Search syntax: https://developers.google.com/drive/api/guides/search-files
- Operator reference: https://developers.google.com/drive/api/guides/ref-search-terms
- MIME types: https://developers.google.com/drive/api/guides/mime-types
- Permissions: https://developers.google.com/drive/api/guides/manage-sharing
- Quotas: https://developers.google.com/drive/api/guides/limits
