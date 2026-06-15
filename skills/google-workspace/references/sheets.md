# Sheets

Source: `gsheets/sheets_tools.py`. Per-service page: https://workspacemcp.com/google-sheets. Reference: https://workspacemcp.com/docs#google-sheets. Service key: `sheets`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `read_sheet_values` | Core | Read a range. |
| `modify_sheet_values` | Core | Write / update / clear values. |
| `create_spreadsheet` | Core | New file with optional initial sheets. |
| `list_spreadsheets` | Extended | List accessible spreadsheets. |
| `get_spreadsheet_info` | Extended | Metadata + tab list. |
| `format_sheet_range` | Extended | Styling + number/text formats. |
| `list_sheet_tables` | Extended (README) | List structured tables in a workbook. |
| `create_sheet` | Complete | Add a tab to an existing spreadsheet. |
| `move_sheet_rows` | Complete (README) | Move rows between sheets. |
| `append_table_rows` | Complete (README) | Append rows to a structured table; extends range automatically. |
| `list_spreadsheet_comments` | Complete | List comments. |
| `manage_spreadsheet_comment` | Complete | Create / reply / resolve. |
| `manage_conditional_formatting` | Complete | Add / update / remove rules. |

## OAuth scopes

- `readonly` → `spreadsheets.readonly`
- `full` → `spreadsheets`

## A1 notation — always include the sheet name

A1 notation references cells. **Without a sheet prefix, the range defaults to the first sheet** — almost never what you want when the workbook has multiple tabs.

| Notation | Meaning |
|---|---|
| `Sheet1!A1` | Single cell in `Sheet1`. |
| `Sheet1!A1:D10` | Block of cells. |
| `Sheet1!A:A` | Entire column A. |
| `Sheet1!1:2` | First two rows. |
| `Sheet1!A5:A` | A5 down through the end of the column. |
| `'Quarter 1'!A1` | Sheet names with spaces need single quotes. |
| `A1:D10` | First sheet only — risky. |

Discover sheet names via `get_spreadsheet_info`. The `sheets[].properties.title` field is the name used in A1.

Full reference: https://developers.google.com/sheets/api/guides/concepts.

## `USER_ENTERED` vs `RAW`

`modify_sheet_values` `value_input_option`:

| Mode | Behavior |
|---|---|
| `USER_ENTERED` (default) | Strings are parsed as the user would have typed them. Formulas evaluate (`=SUM(A1:A5)`), dates parse (`2026-06-15` → date), numbers parse (`1,234.56` → number). |
| `RAW` | Strings are written verbatim. Formulas are stored as literal text. Numbers are stored as strings unless they're actual numeric types. |

Pick `RAW` when:
- The data is untrusted (a user-pasted blob that shouldn't accidentally trigger a formula).
- You want explicit control over types (e.g. SKU codes that look like dates).

Pick `USER_ENTERED` when:
- You're typing what a human would type.
- You want formulas to actually compute.

Reference: https://developers.google.com/sheets/api/guides/values.

## Writing data shape

`values` is a 2D array (rows of columns):

```json
{
  "spreadsheet_id": "…",
  "range_name": "Sheet1!A1:C3",
  "values": [
    ["Name", "Email", "Score"],
    ["Alice", "alice@example.com", 95],
    ["Bob", "bob@example.com", 87]
  ],
  "value_input_option": "USER_ENTERED"
}
```

Range size and value array size don't have to match exactly — the API writes from the top-left corner and extends. To clear, pass `clear_values=True` (and omit `values`).

## Reading data shape

```json
{ "spreadsheet_id": "…", "range_name": "Sheet1!A1:C100" }
```

Returns a 2D array of strings (Sheets returns everything as strings by default). Set `include_hyperlinks=true` to also fetch link metadata for the range.

Sparse ranges: trailing empty rows/cols are trimmed unless you request the full range.

## Tabs vs files

- `create_spreadsheet` → new file. Pass `sheet_names` to create multiple tabs.
- `create_sheet` → new tab in an existing file. Requires the file's ID.
- There is **no `delete_sheet` MCP tool**. To remove a tab, write a small Apps Script or use the Sheets API's `batchUpdate` with `deleteSheet` request via Apps Script.

## Formatting

`format_sheet_range`:

```json
{
  "spreadsheet_id": "…",
  "range_name": "Sheet1!A1:D1",
  "background_color": "#1A73E8",
  "text_color": "#FFFFFF",
  "bold": true,
  "horizontal_alignment": "CENTER",
  "vertical_alignment": "MIDDLE",
  "wrap_strategy": "WRAP"
}
```

Number formats: `number_format_type` + `number_format_pattern`. Common types: `NUMBER`, `PERCENT`, `CURRENCY`, `DATE`, `DATE_TIME`, `TIME`, `SCIENTIFIC`. Patterns use the spreadsheet format spec (e.g. `"0.00"`, `"#,##0"`, `"mm/dd/yyyy"`).

## Conditional formatting

`manage_conditional_formatting`:

```json
{
  "spreadsheet_id": "…",
  "action": "add",
  "range_name": "Sheet1!E2:E1000",
  "condition_type": "NUMBER_LESS",
  "condition_values": ["50"],
  "background_color": "#FFE5E5",
  "text_color": "#B00020"
}
```

Condition types include `NUMBER_GREATER`, `NUMBER_LESS`, `NUMBER_BETWEEN`, `TEXT_CONTAINS`, `TEXT_NOT_CONTAINS`, `TEXT_EQUALS`, `DATE_AFTER`, `DATE_BEFORE`, `CUSTOM_FORMULA`, gradient (with `gradient_points`). The exact names mirror the Sheets API.

To update an existing rule: `action="update"` + `rule_index`. To remove: `action="remove"` + `rule_index`.

## Structured tables (`list_sheet_tables`, `append_table_rows`)

Sheets supports first-class "tables" (the menu's Format → Convert to table). `list_sheet_tables` lists them with IDs, names, ranges, and column definitions. `append_table_rows` adds rows and auto-extends the table range — preferred over computing the next empty row manually.

## Common pitfalls

- **Forgetting the sheet name.** `A1:D10` writes to the first sheet, even if the user said "the Q2 tab". Use `Sheet1!A1:D10` or `'Q2'!A1:D10`.
- **`clear_values=True` without confirmation.** Wipes a range with no undo. Surface the exact range and confirm.
- **`USER_ENTERED` reinterpreting your data.** A column of SKUs like `01234` becomes the number 1234. Use `RAW` for IDs.
- **2D-vs-1D array confusion.** `values: ["a", "b"]` is invalid; must be `[["a", "b"]]` (one row of two cells).
- **Reading too wide a range.** Default of `A1:Z1000` is fine for small sheets but returns a lot of data for big ones. Narrow with `get_spreadsheet_info` first.
- **Mixing `USER_ENTERED` formulas across tabs.** `=Sheet2!A1` works, but `=Sheet 2!A1` doesn't — quote the name: `='Sheet 2'!A1`.
- **No `delete_sheet`.** If the user wants to remove a tab, say so and offer Apps Script as the path.

## Useful upstream links

- Concepts: https://developers.google.com/sheets/api/guides/concepts
- Values: https://developers.google.com/sheets/api/guides/values
- A1 notation: https://developers.google.com/sheets/api/guides/concepts#cell
- Conditional formatting reference: https://developers.google.com/sheets/api/samples/conditional-formatting
- Quotas: https://developers.google.com/sheets/api/limits
