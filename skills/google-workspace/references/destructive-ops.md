# Destructive operations — ask the user first

Workspace MCP can send mail, delete events, transfer ownership, wipe ranges, and execute arbitrary code. Before invoking any of the following, **state the planned action, surface the affected resource, and wait for explicit user confirmation.** "Yes please" or "go ahead" or "confirmed" — anything that makes the user's intent unambiguous.

## High-blast-radius operations

These cannot be undone (or can only be partially undone) and affect data the user cares about:

### Gmail

| Tool | Action | Why dangerous |
|---|---|---|
| `send_gmail_message` | sends real email | Sends are not retractable (no Undo Send via API). |
| `manage_gmail_label` `action="delete"` | deletes a label | Removes label from every message that had it. |
| `manage_gmail_filter` `action="delete"` | deletes a filter | Stops future auto-processing; silent. |
| `batch_modify_gmail_message_labels` | mass label changes | Affects N messages with one call. |
| `modify_gmail_message_labels` removing `INBOX` / `IMPORTANT` | archive/clear | User may not notice mail disappeared. |

### Drive

| Tool | Action | Why dangerous |
|---|---|---|
| `manage_drive_access` `action="revoke"` | removes permission | Locks people out, including possibly the user themselves. |
| `manage_drive_access` `action="transfer_ownership"` | hands off ownership | Original owner becomes editor. Only within the same Workspace org. Irreversible without recipient's cooperation. |
| `set_drive_file_permissions` `link_sharing="anyone"` | enables anyone-with-the-link | Broadens access to the entire internet. Verify the file isn't sensitive. |
| `update_drive_file` with `remove_parents` only | orphans a file from its only parent | If it was in only one folder, it lands in "Shared with me" / orphan. |
| `update_drive_file` replacing content | overwrites | The previous version may be in revision history, but assume the user wants to keep it. |

### Calendar

| Tool | Action | Why dangerous |
|---|---|---|
| `manage_event` `action="delete"` | deletes event | Notifies attendees with a cancellation. |
| `manage_event` `action="update"` changing time/attendees | reschedules / re-invites | Sends email to attendees. |
| `manage_focus_time` / `manage_out_of_office` `action="delete"` | removes OOO/focus | Removes calendar blocks others rely on. |

### Docs / Sheets / Slides / Forms

| Tool | Action | Why dangerous |
|---|---|---|
| `batch_update_doc` containing `replaceAllText` | global replace | One typo in `find_text` can replace far more than intended. |
| `find_and_replace_doc` | global replace | Same. |
| `modify_sheet_values` `clear_values=True` | wipes range | No undo. Surface the exact range first. |
| `manage_conditional_formatting` `action="remove"` | drops a rule | Affects visual semantics across the workbook. |
| `manage_document_comment` / `manage_spreadsheet_comment` / `manage_presentation_comment` `action="resolve"` | closes discussion | Hides the thread; reviewers may miss it. |
| `set_publish_settings` (Forms) | publish / un-publish | Changes who can see / submit responses. |
| `manage_doc_tab` `action="delete"` | deletes a doc tab | Loses all tab content. |

### Tasks

| Tool | Action | Why dangerous |
|---|---|---|
| `manage_task` `action="delete"` | deletes task | Bypasses normal "completed" workflow. |
| `manage_task_list` `action="delete"` | deletes task list | Removes all tasks within. |
| `manage_task_list` `action="clear_completed"` | sweeps completed tasks | Permanent — no recovery. |

### Chat

| Tool | Action | Why dangerous |
|---|---|---|
| `send_message` | posts in a space | Cannot edit via API after send. Wrong space = broadcast to wrong people. |
| `create_reaction` | adds emoji reaction | Low risk but still visible to all members. |

### Contacts

| Tool | Action | Why dangerous |
|---|---|---|
| `manage_contact` `action="delete"` | removes contact | Removes from People + autocomplete. |
| `manage_contacts_batch` `action="delete"` | bulk delete | Affects N contacts. |
| `manage_contact_group` `action="delete"` with `delete_contacts=true` | deletes group **and** all member contacts | Catastrophic. **Always confirm.** |

### Apps Script

| Tool | Action | Why dangerous |
|---|---|---|
| `run_script_function` | executes arbitrary code | Can do anything the script's scopes allow. |
| `update_script_content` | overwrites script files | Loses prior code (version history exists but isn't automatic). |
| `manage_deployment` `action="delete"` | removes deployment | Breaks anything that called the deployment URL. |

## Confirmation pattern

```
Plan: send a Gmail message
- to: alice@example.com
- subject: "Q3 OKR review"
- body: 87 words, plain text
- attachments: none
- thread_id: (new thread)

This will send a real email. OK to proceed?
```

For batch operations, surface the count and a sample:

```
Plan: archive 142 messages matching "from:notifications@github.com older_than:90d"
- Sample (3 of 142):
  - "[user/repo] PR #42 merged" (2026-02-15)
  - "[user/repo] Issue #18 closed" (2026-01-20)
  - "[user/repo] Build failed for main" (2025-12-30)
- Action: remove `INBOX` label (the messages stay in All Mail)
- Irreversible: no, you can manually move them back

OK to proceed?
```

## What's safe without confirmation

These read or create-with-no-broadcast operations are generally fine to call without explicit per-call confirmation, as long as the user has authorized the agent to use Workspace tools:

- Any `list_*`, `get_*`, `search_*`, `read_*`, `inspect_*` tool.
- `create_doc`, `create_spreadsheet`, `create_presentation`, `create_form`, `create_drive_folder` — these make new objects with no destination beyond the user's own Drive root.
- `draft_gmail_message` — drafts are not sent.
- `manage_event` `action="create"` — but **without** an attendees array. Adding attendees crosses into "send invitations" territory; confirm in that case.
- `manage_task` `action="create"` — personal to-do, no broadcast.
- `manage_contact` `action="create"` — adds to personal address book.
- `format_sheet_range`, `update_paragraph_style`, styling changes that don't modify content semantics.

## When in doubt

If you're not sure whether an operation is destructive, **ask**. The conversational cost of one extra confirmation is far smaller than the cost of sending mail to the wrong person or wiping the wrong range.
