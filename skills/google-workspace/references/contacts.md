# Contacts (People API)

Source: `gcontacts/contacts_tools.py`. Per-service page: https://workspacemcp.com/google-contacts. Reference: https://workspacemcp.com/docs#google-contacts. Service key: `contacts`.

This is the **People API**, not the deprecated v3 Contacts API.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `search_contacts` | Core | Search by name/email/phone. |
| `get_contact` | Core | Detailed contact. |
| `list_contacts` | Core | Paginated list. |
| `manage_contact` | Core | `create` / `update` / `delete`. |
| `list_contact_groups` | Extended | List groups. |
| `get_contact_group` | Extended | Group + members. |
| `manage_contacts_batch` | Complete | Batch create/update/delete. |
| `manage_contact_group` | Complete | Group lifecycle + membership. |

## OAuth scopes

- `readonly` → `contacts.readonly`
- `full` → `contacts`

## Resource names

Contacts use People API resource names: `people/c<digits>`. Many MCP tool calls accept just the `c<digits>` portion as `contact_id`.

| Resource | Shape |
|---|---|
| Contact | `people/c1234567890` or `c1234567890` |
| Contact group | `contactGroups/abcdef1234567890` or `abcdef1234567890` |
| System group (Family, Friends, etc.) | `contactGroups/myContacts`, `contactGroups/starred`, etc. |

## Creating a contact

```json
{
  "action": "create",
  "given_name": "Alice",
  "family_name": "Johnson",
  "email": "alice@example.com",
  "phone": "+14155551234",
  "organization": "Example Corp",
  "job_title": "Staff Engineer",
  "notes": "Met at conf 2026"
}
```

Returns the new contact's resource name.

For multi-valued fields (multiple emails, phones, addresses), use the underlying People API via `manage_contacts_batch` — see https://developers.google.com/people/api/rest/v1/people#Person.

## Listing & sorting

`list_contacts` `sort_order`:

- `LAST_MODIFIED_ASCENDING`
- `LAST_MODIFIED_DESCENDING` (most-recently-changed first — useful for incremental sync)
- `FIRST_NAME_ASCENDING`
- `LAST_NAME_ASCENDING`

Page size default 100, max 1000. Use `page_token` to paginate.

## Searching

`search_contacts` does a fuzzy match across name, email, phone. Default page size 30, max 30 (People API limitation).

```json
{ "query": "alice", "page_size": 30 }
```

For exhaustive search, page through `list_contacts` and filter client-side.

## Batch operations

`manage_contacts_batch` is the right primitive for spreadsheet imports — one round trip vs N:

```json
{
  "action": "create",
  "contacts": [
    { "given_name": "Alice", "family_name": "J.", "email": "alice@..." },
    { "given_name": "Bob",   "family_name": "K.", "email": "bob@..." }
  ]
}
```

For updates: `action="update"` with `updates` (list of `{contact_id, fields...}`).
For deletes: `action="delete"` with `contact_ids` (list).

People API caps batch sizes around 200 per call — verify in your version. Above that, chunk and loop.

## Contact groups (labels)

`list_contact_groups` returns user-created + system groups. System group resource names include:

- `contactGroups/myContacts` — "My Contacts" (default group for new contacts).
- `contactGroups/starred` — starred.
- `contactGroups/family`, `friends`, `coworkers` — built-in groups.

`get_contact_group` returns the group plus its members. Pass `max_members` (default 100, max 1000).

## Group lifecycle

`manage_contact_group`:

```json
{ "action": "create", "name": "Engineering" }
{ "action": "update", "group_id": "...", "name": "Eng Team" }
{ "action": "delete", "group_id": "...", "delete_contacts": false }
{ "action": "modify_members", "group_id": "...", "add_contact_ids": ["c1..."], "remove_contact_ids": ["c2..."] }
```

`delete_contacts=true` on a group delete **also deletes every contact in the group**. Catastrophic — always default to `false` and confirm explicitly if the user truly wants both.

## Common pitfalls

- **Resource name prefix.** Tools accept both `c1234...` and `people/c1234...`. Be consistent in your code.
- **`search_contacts` max page size is 30.** Not configurable beyond that.
- **`manage_contact_group` `delete_contacts=true`** wipes the contacts themselves. Always confirm.
- **System groups can't be deleted.** `myContacts`, `starred`, etc. are immutable.
- **People API also surfaces "Other contacts"** — auto-collected addresses from email. Those are a separate API (`otherContacts.list`), not exposed by the MCP.
- **Multi-valued fields** (multiple emails / phones / addresses) need the underlying People schema, which the simple `manage_contact` parameters don't fully cover. Use `manage_contacts_batch` with raw Person bodies for that.
- **No "merge contacts" tool.** Duplicates must be resolved manually in the Contacts UI.

## Useful upstream links

- People API reference: https://developers.google.com/people/api/rest
- Person schema: https://developers.google.com/people/api/rest/v1/people#Person
- Contact groups: https://developers.google.com/people/api/rest/v1/contactGroups
- Batch update: https://developers.google.com/people/api/rest/v1/people/batchUpdateContacts
- Scopes: https://developers.google.com/identity/protocols/oauth2/scopes#peopleapi
