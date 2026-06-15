# Slides

Source: `gslides/slides_tools.py`. Per-service page: https://workspacemcp.com/google-slides. Reference: https://workspacemcp.com/docs#google-slides. Service key: `slides`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `create_presentation` | Core | New deck. Optional `title`. |
| `get_presentation` | Core | Full presentation details. |
| `batch_update_presentation` | Extended | Apply multiple update requests atomically. |
| `get_page` | Extended | Single slide details. |
| `get_page_thumbnail` | Extended | Rendered image of a slide. |
| `list_presentation_comments` | Complete | List comments. |
| `manage_presentation_comment` | Complete | Create / reply / resolve. |

## OAuth scopes

- `readonly` → `presentations.readonly`
- `full` → `presentations`

## How Slides API works

The Slides API is request-array based: you build a list of typed update requests and submit them via `batch_update_presentation`. The MCP wraps this directly.

Common request types (passed as elements of the `requests` array):

| Request type | Purpose |
|---|---|
| `createSlide` | Add a new slide. Optional `insertionIndex`, `slideLayoutReference`. |
| `createShape` | Add a text box or shape to a slide. Returns the shape's object ID. |
| `createImage` | Add an image (from URL or Drive file). |
| `createLine` | Add a line / connector. |
| `createTable` | Add a table grid. |
| `insertText` | Insert text into a shape or table cell. |
| `deleteText` | Remove text from a shape/cell. |
| `replaceAllText` | Global find & replace across the deck. |
| `updateTextStyle` | Bold, italic, font family, size, color. |
| `updateParagraphStyle` | Alignment, line spacing, lists. |
| `updateShapeProperties` | Fill, outline. |
| `updatePageElementTransform` | Move/scale/rotate. |
| `deleteObject` | Delete a slide or page element. |
| `duplicateObject` | Clone a slide or element. |
| `updateSlidesPosition` | Reorder slides. |
| `createParagraphBullets` | Convert text to bulleted list. |
| `refreshSheetsChart` | Refresh an embedded Sheets chart. |

Full request schema: https://developers.google.com/slides/api/reference/rest/v1/presentations/batchUpdate.

### Pre-assign object IDs

When creating an element you'll need to reference later in the same batch, supply your own `objectId` (1–50 chars, `[A-Za-z0-9_-]`). Otherwise the API auto-generates and you have to use the response to look it up.

```json
{
  "requests": [
    {
      "createShape": {
        "objectId": "title_q3",
        "elementProperties": {
          "pageObjectId": "slide_intro",
          "size": { "width": { "magnitude": 350, "unit": "PT" }, "height": { "magnitude": 50, "unit": "PT" } },
          "transform": { "scaleX": 1, "scaleY": 1, "translateX": 50, "translateY": 50, "unit": "PT" }
        },
        "shapeType": "TEXT_BOX"
      }
    },
    {
      "insertText": {
        "objectId": "title_q3",
        "text": "Q3 OKRs"
      }
    }
  ]
}
```

## Page object IDs

`get_presentation` returns each slide with a `pageObjectId`. Use that, not the slide's index, to address slides.

To get a single slide: `get_page` with `presentation_id` + `page_object_id`.

## Thumbnails for verification

After any non-trivial batch update, call `get_page_thumbnail` to render the slide as an image. Multimodal models can use this to verify layout — invaluable when the agent can't "see" the deck directly.

```json
{
  "presentation_id": "…",
  "page_object_id": "slide_intro",
  "thumbnail_size": "LARGE"
}
```

Sizes: `LARGE`, `MEDIUM` (default), `SMALL`.

## Templating workflow

1. `create_presentation` with a `title`.
2. `get_presentation` to learn the default slide's `pageObjectId`.
3. `batch_update_presentation` with `createSlide` + `createShape` + `insertText` + `updateTextStyle` requests.
4. `get_page_thumbnail` per slide to verify.

For repeatable templates, store the master template's presentation ID and use `copy_drive_file` (Drive tool) to make per-instance copies, then `replaceAllText` to fill placeholders.

## Embedded Sheets charts

If the deck has charts from a Sheets file, `refreshSheetsChart` (inside `batch_update_presentation`) re-pulls the latest data without needing to recreate the chart.

## Common pitfalls

- **Confusing page index with `pageObjectId`.** Slide 1 might have `objectId = "p"`, slide 2 `"g123abc"`, etc. They aren't ordinal.
- **Forgetting `elementProperties.pageObjectId`** on `createShape` — without it, the API doesn't know which slide to put the shape on.
- **`replaceAllText` is global**, like in Docs. Use unique placeholders like `{{Q3_REVENUE}}` to avoid collisions.
- **Auto-generated `objectId`s** force a second round trip to find them. Pre-assign IDs you'll need.
- **Transform units.** All sizes/positions use `magnitude` + `unit` (`PT`, `EMU`, `IN`). Mixing units works but is confusing.
- **`createImage` from URL** requires the URL be publicly fetchable. Use Drive file IDs for images you own.
- **Speaker notes** live on a `notesPage` per slide — different `pageObjectId`. Inserting "notes" text into the main slide goes on the slide, not the notes section.

## Useful upstream links

- Overview: https://developers.google.com/slides/api/guides/overview
- Concepts (pages, elements): https://developers.google.com/slides/api/concepts/page-elements
- batchUpdate reference: https://developers.google.com/slides/api/reference/rest/v1/presentations/batchUpdate
- Object IDs: https://developers.google.com/slides/api/guides/transform#object-ids
- Quotas: https://developers.google.com/slides/api/limits
