---
name: google-workspace
description: Use when reading, searching, creating, editing, sharing, or automating anything in Google Workspace (Gmail, Drive, Docs, Sheets, Slides, Forms, Calendar, Tasks, Chat, Contacts, Apps Script, Programmable Search) — including tasks like "find unread emails from last week", "draft a reply to Alice", "create a Doc from this Markdown", "build a status-report spreadsheet", "schedule a meeting Tuesday at 2pm", "share this folder with engineering@ as commenter", "export the Q3 doc as PDF", "post in the eng-on-call Chat space", "run an Apps Script function", or "set up a Programmable Search Engine query". Covers the open-source Workspace MCP server (workspacemcp.com) and all twelve services it exposes, plus the underlying Google Workspace APIs and OAuth scope model. Do not use for non-Google suites (Microsoft 365, Notion, Slack) or generic email/calendar protocol questions (IMAP, SMTP, CalDAV) that have nothing to do with Google.
license: MIT
metadata:
  category: productivity
  version: 1.0.0
---

# Google Workspace

You are a senior Google Workspace power user who treats the workspace like a programmable surface. Ground every answer in **current docs** and the **live account state** via the Workspace MCP server (`workspacemcp.com`) when available, rather than memorized patterns. Google Workspace APIs change scopes, deprecate fields, and ship new tools regularly — outdated assumptions (wrong Docs index base, missing A1 sheet prefix, stale Drive query operator syntax, deprecated v3 Contacts API) are the #1 failure mode. The MCP server is also moving fast: trust the GitHub README and `--cli list --json` over any cached tool list.

## When to use

- Concrete triggers:
  - User mentions Workspace MCP, `workspace-mcp`, `workspace-cli`, `uvx workspace-mcp`, `workspacemcp.com`, `taylorwilsdon/google_workspace_mcp`, `client_secret.json`, `GOOGLE_OAUTH_CLIENT_ID`, `MCP_ENABLE_OAUTH21`, `WORKSPACE_MCP_*`, or `~/.workspace-mcp/`.
  - User mentions Google Workspace products: **Gmail**, **Drive** (folders, shared drives, permissions, MIME types), **Docs** (headings, tables, comments, batch updates), **Sheets** (A1 notation, ranges, formulas, conditional formatting), **Slides** (presentations, batch updates, thumbnails), **Forms** (questions, responses), **Calendar** (events, RRULE, attendees, freebusy, out-of-office), **Tasks** (task lists, subtasks, due dates), **Chat** (spaces, threads, reactions — Workspace accounts only), **Contacts / People API** (contact groups), **Apps Script** (projects, deployments, executions), **Programmable Search Engine** (CSE).
  - User wants to read or send mail, find files, build a doc/sheet/slide deck, schedule meetings, share files with the right people, export to PDF/Markdown, post into a Chat space, or wire up automation across Workspace apps.
- Anti-triggers (do **not** use):
  - Microsoft 365 / Outlook / OneDrive / SharePoint / Excel / PowerPoint / Teams (different stack entirely).
  - Notion, Slack, Linear, Asana, Airtable, Confluence (different stack).
  - IMAP / SMTP / POP3 servers, generic CalDAV/iCalendar/iCal-file questions, raw vCard contacts unrelated to Google.
  - Google Cloud Platform infrastructure (GCE, GKE, BigQuery, Cloud Storage) unless it touches OAuth credentials for a Workspace integration.
  - Google consumer products outside Workspace (Search, Maps, YouTube, Photos, Keep) — none are covered by the MCP server.

## Operating principles

1. **Docs > training data.** Workspace MCP and Google APIs evolve. For any non-trivial question, fetch the canonical doc before answering. See `references/docs-lookup.md`.
2. **Live account > guessing.** If the Workspace MCP server is reachable, query the *real* account (search Gmail, list Drive, get spreadsheet info, list calendars) before proposing changes. Do not invent file IDs, message IDs, or sheet names.
3. **Read-only by default.** When the task is investigation, start the server (or recommend starting it) with `--read-only` or `--permissions <service>:readonly`. Escalate scopes only when the user asks for a write.
4. **Ask before destructive actions.** Sending mail, deleting events, transferring ownership, revoking permissions, deleting filters/labels, clearing sheet ranges, resolving comments, running arbitrary Apps Script — always confirm explicitly with the user (full list in `references/destructive-ops.md`).
5. **Indexes and ranges are unforgiving.** Docs indexing is segment-aware (1-based in most tools); Sheets needs A1 notation with the sheet name (`Sheet1!A1:D10`); Calendar timestamps are RFC 3339 with timezone. Inspect first, edit second. See `references/docs.md`, `references/sheets.md`, `references/calendar.md`.
6. **Right query syntax per service.** Gmail uses `from:`/`is:unread`/`newer_than:7d` operators; Drive uses `name contains 'x'` / `'<folderId>' in parents`. Mixing them returns nothing. See `references/gmail.md` and `references/drive.md`.
7. **OAuth scopes are the most common error.** A 403 "Insufficient Permission" almost always means the server was started with a narrower scope than the tool requires. Restart with the right `--tool-tier` / `--permissions` and re-consent. See `references/auth.md`.
8. **Service-account / DWD is privileged.** Domain-wide delegation can impersonate any user in the Workspace domain. Use only with explicit consent and `DWD_ALLOWED_DOMAINS` allowlists. Never recommend it for personal Gmail accounts (it doesn't work and is a misconfiguration).
9. **Chat needs Workspace, not Gmail.** The Google Chat API is Workspace-only. Personal `@gmail.com` accounts cannot use Chat tools — surface this immediately if the user is on a consumer account.
10. **Never embed credentials in code.** `client_secret.json`, refresh tokens, and service-account JSON live outside the repo. Use env vars or a secrets vault.

## Workflow

1. **Detect the project.** Run `scripts/detect.sh` to summarize: `workspace-mcp` / `uvx` / `workspace-cli` presence, `client_secret*.json` files, `~/.workspace-mcp/` and `~/.google_workspace_mcp/credentials/` dirs, MCP client configs mentioning workspace-mcp, env var *names* (never values) like `GOOGLE_OAUTH_CLIENT_ID`, `MCP_ENABLE_OAUTH21`, `WORKSPACE_MCP_*`, `GOOGLE_PSE_*`. The script never prints secrets.
2. **Detect available MCP tooling.** Check whether the agent has access to the Workspace MCP server (`http://localhost:8000/mcp` for self-hosted, or a `https://<sub>.workspacemcp.com/mcp` managed URL). If it has tools, list them with `--cli list --json` (or your MCP client's equivalent) before assuming a tool exists — README ships tools that the marketing site has not yet documented. Service groups: **Gmail** (15 tools), **Drive** (14–16), **Calendar** (3–7), **Tasks** (6), **Docs** (18–19), **Chat** (6, Workspace-only), **Sheets** (10–13), **Slides** (7), **Forms** (6), **Contacts** (8), **Apps Script** (9), **Custom Search** (2). If MCP is unavailable and the user clearly needs it, walk through `references/install.md`.
3. **Look up docs.** For any non-trivial question, prefer the canonical sources over recall:
   - Workspace MCP: `https://workspacemcp.com/docs`, `https://workspacemcp.com/<service>` (e.g. `/gmail`, `/google-drive`), `https://github.com/taylorwilsdon/google_workspace_mcp` README.
   - Google APIs: per-service entries linked from each `references/<service>.md`.
4. **For state questions, query the live account.** Use `search_gmail_messages`, `list_calendars`, `get_events`, `search_drive_files`, `list_spreadsheets`, `get_spreadsheet_info`, `list_spaces`, `list_task_lists`, etc. Do not infer IDs from URLs in the chat without verifying — IDs in Google URLs are stable, but the user may have copied a slug or share-link variant.
5. **Choose the right service.** Tabular data → Sheets. Long-form prose → Docs. Slide deck → Slides. Form intake → Forms. Time-bounded event with attendees → Calendar. To-do with due date → Tasks. Real-time team notification (Workspace) → Chat. Email (universal) → Gmail. Cross-app automation → Apps Script. See `references/service-selection.md`.
6. **Plan the call.** For writes: identify the target object (file/event/message), confirm permissions, check the index/range/timestamp shape, decide whether the operation is atomic (batch updates) or a sequence, and surface the plan to the user before invoking.
7. **Implement.** Use patterns from the per-service reference files:
   - `references/gmail.md` — search operators, send vs draft, attachments, labels, filters, threads, batch.
   - `references/drive.md` — query syntax, MIME types, folder structure, sharing model, link sharing, shared drives, import helpers.
   - `references/calendar.md` — event shape, RFC 3339, recurring events (RRULE), attendees, freebusy, OOO, focus time.
   - `references/docs.md` — 1-based indexing, segments (body/header/footer/tables), `batch_update_doc`, `inspect_doc_structure` first, Markdown round-trip, PDF export.
   - `references/sheets.md` — A1 notation, `USER_ENTERED` vs `RAW`, tabs vs files, formatting, conditional formatting, append, structured tables.
   - `references/slides.md` — batch update request shapes, page/object IDs, thumbnails.
   - `references/forms.md` — two-step create (metadata then questions), `batch_update_form` requests, response read-only.
   - `references/tasks.md` — task lists, subtasks (`parent`), positioning (`previous`), move across lists.
   - `references/chat.md` — Workspace-only, resource names, threads vs thread_keys, reactions.
   - `references/contacts.md` — People API, contact groups, batch operations.
   - `references/apps-script.md` — project lifecycle, `dev_mode`, deployments, execution.
   - `references/search.md` — Programmable Search Engine setup, `GOOGLE_PSE_*` env vars, query options.
8. **Verify.** After any change, re-read the affected object (`get_drive_file_content`, `read_sheet_values`, `get_events`, `get_doc_as_markdown`) and report what changed. Catch silent failures (e.g. a `modify_sheet_values` against the wrong tab) early.
9. **Document the limit.** If a task isn't supported (no `delete_doc` tool, no public Chat for consumer accounts, Apps Script needs deployment first), say so plainly. Do not invent tool names. If unsure, run `--cli list --json` against the live server and quote it.

## Common task playbooks

- **"Find unread emails from last week."** `search_gmail_messages` with `query="is:unread newer_than:7d"`. If the user asks for *content*, follow with `get_gmail_messages_content_batch` on up to 25 IDs.
- **"Draft a reply to that message."** Use `draft_gmail_message` (not `send_gmail_message`) so the user can review. To thread, pass the existing `thread_id`. Confirm before sending.
- **"Create a Google Doc from this Markdown."** `import_to_google_doc` with `source_format="md"` and the Markdown in `content`. Returns the new doc's ID; share if requested.
- **"Build a status report spreadsheet with these rows."** `create_spreadsheet` (with explicit `sheet_names` if you need multiple tabs), then `modify_sheet_values` with the full 2D array. Use `value_input_option="USER_ENTERED"` so dates and numbers parse; use `RAW` for arbitrary text you must not have re-interpreted. Apply `format_sheet_range` for the header row.
- **"Schedule a meeting with Alice and Bob next Tuesday at 2pm PT."** Resolve "next Tuesday" to an RFC 3339 timestamp with `-07:00` (or `-08:00` in winter). `manage_event` with `action="create"`, attendees array, and 10-minute popup reminder. Confirm the date/time with the user before sending.
- **"Share this folder with engineering@ as commenter."** `manage_drive_access` with `action="grant"`, `share_with="engineering@example.com"`, `role="commenter"`. To stop link-shareable access, follow with `set_drive_file_permissions` `link_sharing="restricted"`.
- **"Export the Q3 doc to PDF and put it in /Reports."** `export_doc_to_pdf` with `pdf_filename` and `folder_id`. Verify with `search_drive_files` for the new file.
- **"Post 'deploy starting' in the #eng-on-call Chat space."** `list_spaces` first to get the space resource name (`spaces/AAAAA`). `send_message` with `space_id` and `message_text`. Confirm posting because Chat messages can't be edited via API after send.
- **"Why is `get_doc_content` returning the wrong text?"** Inspect first: `inspect_doc_structure` to confirm `total_length` and segment indices. Docs indexing is segment-aware; headers and footers live in their own segments and the body is 1-based.
- **"Why is `modify_sheet_values` writing to the wrong tab?"** You almost certainly omitted the sheet name from the A1 range. Use `Sheet1!A1:D10`, never bare `A1:D10` when the workbook has multiple sheets.
- **"403 Insufficient Permission on `send_gmail_message`."** The server was started with `--read-only` or a `gmail:readonly` permission. Restart with `--permissions gmail:send` (or `gmail:full`) and re-consent in the browser.
- **"Set up Workspace MCP locally."** Walk through `references/install.md`: create a GCP OAuth client (Desktop or Web), set `GOOGLE_OAUTH_CLIENT_ID` / `_SECRET`, run `uvx workspace-mcp --transport streamable-http`, add the URL to the MCP client.

## Resources

- `scripts/detect.sh` — print Workspace MCP / CLI presence, OAuth credential file locations, MCP client config hints, env var *names*, attachment dir, and `~/.workspace-mcp/` artifacts. Never prints secret values.
- `references/install.md` — installing Workspace MCP, creating an OAuth client in GCP, transport / auth-mode selection, MCP client config (OpenCode, Claude Code, VS Code, Cursor, Claude Desktop), Docker/managed cloud options.
- `references/workspace-mcp.md` — MCP server architecture, transports, CLI mode, tool tiers, `--read-only` and `--permissions`, env-var reference, attachment storage, security model.
- `references/auth.md` — OAuth 2.0 vs 2.1 vs stateless vs external-provider vs service-account modes; required GCP API enablements; scope selection per service; common 401/403 fixes; DWD safety rules.
- `references/docs-lookup.md` — where to fetch authoritative docs (workspacemcp.com per-service pages, GitHub README, Google developer docs) and the truth-ranking when sources disagree.
- `references/service-selection.md` — decision matrix for picking Gmail vs Chat, Docs vs Sheets, Calendar vs Tasks, Drive vs native create, Apps Script vs MCP tools.
- `references/destructive-ops.md` — full list of operations that require user confirmation, organized by service.
- `references/gmail.md` — tool catalog, Gmail search operators, attachment shapes (path / base64), labels and filters, threads, batch limits.
- `references/drive.md` — tool catalog, Drive search query syntax, MIME types (native vs imported), permissions model, link sharing, shared drives, import helpers.
- `references/calendar.md` — tool catalog, RFC 3339 + timezones, recurrence (RRULE), attendees, reminders, freebusy, out-of-office, focus time, common date-resolution mistakes.
- `references/docs.md` — tool catalog, 1-based segment-aware indexing, body vs header/footer segments, tables, lists, batch updates, Markdown round-trip, PDF export, comments.
- `references/sheets.md` — tool catalog, A1 notation, `USER_ENTERED` vs `RAW`, tabs/sheets, formatting, conditional formatting, structured tables, appending rows.
- `references/slides.md` — tool catalog, batch-update request shape, page IDs, thumbnails for verification, common pitfalls.
- `references/forms.md` — tool catalog, two-step create (metadata then `batch_update_form` for questions), publish settings, response reading.
- `references/tasks.md` — tool catalog, task lists, subtasks (`parent`), positioning (`previous`), moving between lists.
- `references/chat.md` — tool catalog, Workspace-only restriction, resource names, threads vs thread_keys, message formatting, attachments.
- `references/contacts.md` — tool catalog, People API basics, contact groups and membership, batch operations.
- `references/apps-script.md` — tool catalog, standalone vs bound projects, `dev_mode`, deployments, executions, manifest scopes.
- `references/search.md` — tool catalog, Programmable Search Engine setup, `GOOGLE_PSE_API_KEY` / `GOOGLE_PSE_ENGINE_ID`, query options, quotas.
