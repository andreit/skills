# Chat

Source: `gchat/chat_tools.py`. Per-service page: https://workspacemcp.com/google-chat. Reference: https://workspacemcp.com/docs#google-chat. Service key: `chat`.

> **Workspace-only.** Google Chat API requires a Workspace account. Personal `@gmail.com` accounts cannot use Chat tools. Surface this immediately if the user is on a consumer account.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `get_messages` | Core | Retrieve messages in a space. |
| `send_message` | Core | Send to a space (threaded optional). |
| `search_messages` | Core | Search chat history. |
| `create_reaction` | Core | Add emoji reaction. |
| `list_spaces` | Extended | List spaces / DMs. |
| `download_chat_attachment` | Extended | Download attachment to storage. |

## OAuth scopes

- `readonly` → `chat.messages.readonly` + `chat.spaces.readonly`
- `full` → adds `chat.messages` (send + reactions)

## Resource names

Chat uses long-form resource names everywhere — **don't strip the prefix**.

| Resource | Shape |
|---|---|
| Space | `spaces/AAAAA` |
| Message | `spaces/AAAAA/messages/BBBBB` |
| Thread | `spaces/AAAAA/threads/CCCCC` |
| Member | `spaces/AAAAA/members/DDDDD` |
| Attachment | `spaces/AAAAA/messages/BBBBB/attachments/EEEEE` |

Discover space IDs via `list_spaces`. Discover message/thread IDs via `get_messages` or `search_messages`.

## Sending messages

### Simple message

```json
{
  "space_id": "spaces/AAAAA",
  "message_text": "Deploy starting in 5 minutes."
}
```

### Reply to an existing thread

```json
{
  "space_id": "spaces/AAAAA",
  "message_text": "Reply text",
  "thread_name": "spaces/AAAAA/threads/CCCCC"
}
```

Use `thread_name` when you already have the thread's resource name.

### Idempotent / app-defined thread

```json
{
  "space_id": "spaces/AAAAA",
  "message_text": "Status update",
  "thread_key": "deploy-2026-06-15"
}
```

`thread_key` is an arbitrary string you define. Chat looks up the thread by key within the space; if no thread with that key exists, a new one is created. Idempotent across retries.

## Message formatting

Chat supports a subset of Markdown:

- `*bold*` → **bold**
- `_italic_` → *italic*
- `~strikethrough~` → ~~strikethrough~~
- `` `inline code` ``
- ``` ```block code``` ```
- `<https://example.com|Custom text>` → linked text
- `<users/123456>` → user mention (Workspace user ID)

For rich cards (buttons, images, structured layouts), the underlying Chat API supports `cardsV2`. The MCP's `send_message` accepts plain text — check whether your version's tool supports cards (`message` object) via `--cli list --json` and the tool's parameter schema.

Reference: https://developers.google.com/chat/api/guides/message-formats.

## Searching

```json
{
  "query": "deploy",
  "space_id": "spaces/AAAAA",
  "page_size": 25
}
```

Without `space_id`, searches across all spaces the user is in. The query is a simple substring match; advanced operators are limited compared to Gmail.

## Reactions

```json
{
  "message_id": "spaces/AAAAA/messages/BBBBB",
  "emoji_unicode": "👍"
}
```

Pass the actual Unicode emoji character. To remove a reaction, use the underlying API — the MCP exposes `create_reaction` only (no `delete_reaction` in the current tier set).

## Attachments

`download_chat_attachment` saves to attachment storage (`WORKSPACE_ATTACHMENT_DIR`). Returns a URL or absolute path depending on transport.

```json
{
  "message_id": "spaces/AAAAA/messages/BBBBB",
  "attachment_index": 0
}
```

`attachment_index` is 0-based (the first attachment on the message).

## Common pitfalls

- **Consumer account 403.** Personal `@gmail.com` accounts cannot use Chat tools. The API will return 403 / 400. Surface this clearly.
- **Stripping resource name prefixes.** `BBBBB` alone isn't a valid message ID — needs `spaces/AAAAA/messages/BBBBB`.
- **Sending to the wrong space.** Spaces with similar names are common. `list_spaces` first, verify the resource name, then send.
- **No edit-after-send.** Chat messages can't be edited via API after creation. If you sent the wrong thing, post a correction.
- **Direct messages are spaces too.** DMs show up in `list_spaces` with `spaceType: "DIRECT_MESSAGE"`. Don't filter them out unless that's what you want.
- **Thread_key collisions.** Two different agents using the same `thread_key` in the same space append to the same thread. Namespace your keys (`deploy-2026-06-15-attempt-2`).
- **App vs user messages.** When the MCP authenticates as a user, messages appear as that user. When authenticated as a Workspace app (Chat app), messages appear as the app. The MCP supports user auth; app auth is a different setup.

## Spaces metadata

```json
{
  "name": "spaces/AAAAA",
  "displayName": "eng-on-call",
  "spaceType": "SPACE",     // or "DIRECT_MESSAGE" or "GROUP_CHAT"
  "spaceHistoryState": "HISTORY_ON",
  "membershipCount": { "joinedDirectHumanUserCount": 23 }
}
```

Useful when picking the right space programmatically.

## Useful upstream links

- Chat API overview: https://developers.google.com/chat/api/guides/v1/spaces
- Sending messages: https://developers.google.com/chat/api/guides/v1/messages/create
- Message formats: https://developers.google.com/chat/api/guides/message-formats
- Cards v2: https://developers.google.com/chat/api/guides/v1/messages/create#create-card
- Quotas: https://developers.google.com/chat/api/quota
- Scopes: https://developers.google.com/identity/protocols/oauth2/scopes#chat
