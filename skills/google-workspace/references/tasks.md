# Tasks

Source: `gtasks/tasks_tools.py`. Per-service page: https://workspacemcp.com/google-tasks. Reference: https://workspacemcp.com/docs#google-tasks. Service key: `tasks`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `list_tasks` | Core | List tasks with filters. |
| `get_task` | Core | Single task. |
| `manage_task` | Core | `create` / `update` / `delete` / `move`. |
| `list_task_lists` | Complete | List task lists. |
| `get_task_list` | Complete | Task list details. |
| `manage_task_list` | Complete | `create` / `update` / `delete` / `clear_completed`. |

## OAuth scopes

- `readonly` → `tasks.readonly`
- `manage` (MCP-specific level) → `tasks` minus delete-capable surfaces
- `full` → `tasks`

The `manage` level allows create/update/move but blocks `manage_task` `action="delete"`, `manage_task_list` `action="delete"`, and `clear_completed`.

## Concepts

- **Task list**: a named container. The user has at least one (`"@default"` or `"My Tasks"`).
- **Task**: an item with title, optional notes, due date, status, and optionally a parent (subtask).
- **Subtask**: a task whose `parent` is another task in the same list.
- **Position**: tasks within a list are ordered. `previous` controls insertion position when creating/moving.

## Task IDs and list IDs

Both are opaque strings (e.g. `MTUxNDg…`). Discover via `list_task_lists` → `list_tasks`. The default list ID is often `"@default"`.

## Creating tasks

```json
{
  "action": "create",
  "task_list_id": "@default",
  "title": "Review Q3 OKRs",
  "notes": "Walk through with Alice on Friday.",
  "due": "2026-06-20T00:00:00.000Z"
}
```

`due` is RFC 3339 but Tasks API ignores the time component (it's a date-only field, presented as midnight UTC).

## Subtasks

Pass `parent` (the parent task's ID) when creating:

```json
{
  "action": "create",
  "task_list_id": "@default",
  "title": "Read draft",
  "parent": "MTUxNDg…"
}
```

To re-parent: `action="update"` with new `parent`.

## Positioning

`previous` is the ID of the sibling that should come before this task. To put a task at the top, omit `previous`. To put it after task X: `previous=X`.

## Moving tasks across lists

```json
{
  "action": "move",
  "task_list_id": "<sourceListId>",
  "task_id": "…",
  "destination_task_list": "<destListId>"
}
```

The task keeps its ID but lives in the new list. Subtasks come along.

## Completing vs deleting

- **Complete**: `action="update"`, `status="completed"`. Reversible.
- **Clear completed**: `manage_task_list` `action="clear_completed"`. Sweeps all completed tasks in a list — permanent. Confirm.
- **Delete**: `action="delete"`. Permanent.

## Filters on `list_tasks`

| Param | Purpose |
|---|---|
| `show_completed` (default true) | Include completed tasks. |
| `show_deleted` (default false) | Include trashed tasks. |
| `show_hidden` (default false) | Include hidden (older completed) tasks. |
| `show_assigned` (default false) | Include tasks assigned to the user. |
| `completed_min` / `completed_max` | RFC 3339 bounds on `completed` timestamp. |
| `due_min` / `due_max` | RFC 3339 bounds on `due`. |
| `updated_min` | RFC 3339 lower bound on `updated`. |
| `max_results` | Default 20, max 10000. |
| `page_token` | Pagination. |

## Common pitfalls

- **`due` is a date, not a datetime.** The time portion is silently dropped. The user-visible due date is the date in the request, interpreted in the user's calendar TZ.
- **No assignment to other users via Tasks API.** Tasks API is single-user (the authenticated user's tasks). For team assignment, use Chat, Docs comments with `@mentions`, or a different system.
- **`clear_completed` is permanent.** Always confirm.
- **`@default` is a convenience alias.** If the user has renamed their default list, the underlying ID still works.
- **Subtask depth is limited.** Google Tasks supports a single level of subtasks — you can't nest deeper.
- **Tasks API doesn't expose recurring tasks** in the same way Calendar does. Recurrence is a Gmail/Tasks UI feature backed by snoozing, not a first-class field.

## Useful upstream links

- Tasks REST reference: https://developers.google.com/tasks/reference/rest
- Tasks scopes: https://developers.google.com/tasks/reference/rest#authorization-scopes
- Quotas: https://developers.google.com/tasks/limits
