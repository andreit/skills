# Forms

Source: `gforms/forms_tools.py`. Per-service page: https://workspacemcp.com/google-forms. Reference: https://workspacemcp.com/docs#google-forms. Service key: `forms`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `create_form` | Core | Create form (metadata only — no questions). |
| `get_form` | Core | Metadata + URLs. |
| `list_form_responses` | Extended | Paginated responses. |
| `set_publish_settings` | Complete | Publish state, auth requirement. |
| `get_form_response` | Complete | Single response. |
| `batch_update_form` | Complete | Apply update requests (questions, settings). |

## OAuth scopes

- `forms.body.readonly` — read structure
- `forms.body` — create/edit structure
- `forms.responses.readonly` — read submissions (separate from body)

Requesting `forms.body` does **not** grant response read access. Add `forms.responses.readonly` if you need both.

## Two-step create

The Forms API splits form *creation* from form *structure*. `create_form` only takes `title` (and optional `description`, `document_title`). To add questions, follow up with `batch_update_form`:

```json
{
  "form_id": "…",
  "requests": [
    {
      "createItem": {
        "item": {
          "title": "What's your name?",
          "questionItem": {
            "question": {
              "required": true,
              "textQuestion": { "paragraph": false }
            }
          }
        },
        "location": { "index": 0 }
      }
    },
    {
      "createItem": {
        "item": {
          "title": "Email",
          "questionItem": {
            "question": {
              "required": true,
              "textQuestion": { "paragraph": false }
            }
          }
        },
        "location": { "index": 1 }
      }
    }
  ]
}
```

## Question types

Inside `questionItem.question`:

| Type | Key |
|---|---|
| Short answer / paragraph | `textQuestion: { paragraph: bool }` |
| Multiple choice / checkbox / dropdown | `choiceQuestion: { type, options }` (type: `RADIO`, `CHECKBOX`, `DROP_DOWN`) |
| Scale (1–N) | `scaleQuestion: { low, high, lowLabel, highLabel }` |
| Date | `dateQuestion: { includeTime, includeYear }` |
| Time | `timeQuestion: { duration }` |
| File upload | `fileUploadQuestion` (Workspace only; uploads to Drive) |
| Grid | inside `questionGroupItem` |
| Rating | `ratingQuestion` |

Full schema: https://developers.google.com/forms/api/reference/rest/v1/forms#Item.

## Update / delete questions

| Operation | Request type |
|---|---|
| Edit existing item | `updateItem` with `item` + `updateMask` |
| Remove item | `deleteItem` with `location.index` |
| Add section/page break | `createItem` with `pageBreakItem` |

## Responses (read-only)

`list_form_responses` paginates through submissions. `get_form_response` fetches one by ID. Both are read-only — the API does not allow editing or deleting responses programmatically. To delete a response, the user must do it manually in the Forms UI.

Response shape:

```json
{
  "responseId": "…",
  "createTime": "2026-06-15T14:30:00Z",
  "lastSubmittedTime": "2026-06-15T14:30:42Z",
  "respondentEmail": "alice@example.com",
  "answers": {
    "<itemId>": {
      "questionId": "…",
      "textAnswers": {
        "answers": [{ "value": "Alice" }]
      }
    }
  }
}
```

Item IDs are returned in `get_form`. Match them back to `answers` keys to know which question got which answer.

## Publish settings

`set_publish_settings`:

- `publish_as_template`: makes the form a template (others can copy from it).
- `require_authentication`: when `true`, only signed-in Workspace users in your domain can submit. **Be careful** — flipping to `false` lets the public submit.

Confirm before changing publish state — it affects who can submit going forward.

## Common pitfalls

- **`create_form` doesn't add questions.** You need a second `batch_update_form` call.
- **`forms.body` ≠ `forms.responses.readonly`.** Reading responses requires the separate scope.
- **Item IDs vs index.** `location.index` is positional (0-based); item IDs are returned in `get_form` and used in `updateItem` / `deleteItem` / response matching.
- **No response delete API.** The Forms API has no `deleteResponse` — users must remove responses manually.
- **File upload questions** require a Workspace account and upload to Drive (the form owner's). Personal `@gmail.com` accounts cannot create file-upload questions.
- **Required questions** need `question.required = true` at *question* level, not item level.

## Useful upstream links

- Forms API guide: https://developers.google.com/forms/api/guides
- Forms REST reference: https://developers.google.com/forms/api/reference/rest
- Item / question schema: https://developers.google.com/forms/api/reference/rest/v1/forms#Item
- batchUpdate reference: https://developers.google.com/forms/api/reference/rest/v1/forms/batchUpdate
- Quotas: https://developers.google.com/forms/api/limits
