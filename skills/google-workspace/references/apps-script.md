# Apps Script

Source: `gappsscript/apps_script_tools.py`. Per-service page: https://workspacemcp.com/google-apps-script. Reference: https://workspacemcp.com/docs#google-apps-script. Service key: `appscript` (per the per-service page; confirm with `--cli list --json`).

Apps Script is the escape hatch for anything the native MCP tools don't expose — triggers, time-based execution, atomic cross-app operations, custom domain logic.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `list_script_projects` | Core | List projects. |
| `get_script_project` | Core | Project + file list. |
| `get_script_content` | Core | Read a file's source. |
| `create_script_project` | Core | New standalone or bound project. |
| `update_script_content` | Core | Create/update files. |
| `run_script_function` | Core | Execute a function. **Destructive in the general case.** |
| `list_deployments` | Extended | List deployments. |
| `manage_deployment` | Extended | Create / update / delete deployment. |
| `list_script_processes` | Extended | Recent executions. |

## OAuth scopes (MCP-internal)

- `script.projects` — create/edit projects
- `script.deployments` — manage deployments
- `script.processes` — read executions

Apps Script *itself* runs with its own scope set declared in `appsscript.json` (see "Manifest" below). The MCP's scopes above only govern Project/Deployment/Process management.

## Standalone vs bound projects

| Type | When | How to create |
|---|---|---|
| Standalone | General-purpose script, runs on a schedule or via API | `create_script_project` with `title` only. |
| Bound to a Doc/Sheet/Form | Script extends a specific document (custom menu items, sheet-side logic) | `create_script_project` with `parent_id` = container's Drive file ID. |

Bound scripts get implicit access to the container via `SpreadsheetApp.getActive()`, `DocumentApp.getActive()`, `FormApp.getActive()`. They appear under the document's Extensions → Apps Script menu.

## Project lifecycle

1. **Create**: `create_script_project` → returns `script_id`.
2. **Add code**: `update_script_content` with a `files` array:
   ```json
   {
     "script_id": "...",
     "files": [
       {
         "name": "Code",
         "type": "SERVER_JS",
         "source": "function doIt() { return SpreadsheetApp.getActive().getName(); }"
       },
       {
         "name": "appsscript",
         "type": "JSON",
         "source": "{ \"timeZone\": \"America/Los_Angeles\", \"dependencies\": {}, \"exceptionLogging\": \"STACKDRIVER\" }"
       }
     ]
   }
   ```
   - `type`: `SERVER_JS` (.gs files), `HTML` (web app templates), or `JSON` (manifest).
   - You must include the `appsscript` manifest in any update — it's a required file.
3. **Deploy**: `manage_deployment` `action="create"` to create a versioned deployment. Returns a `deployment_id`.
4. **Run**: `run_script_function` with `script_id` + `function_name` + `parameters` + `dev_mode`.

## `dev_mode` vs deployed execution

`run_script_function` accepts `dev_mode` (boolean):

- `dev_mode=true` — runs the **latest saved code** in the project, no deployment needed. Faster iteration.
- `dev_mode=false` (default) — runs the **latest deployed version**. Requires a prior `manage_deployment` `action="create"`.

For agent workflows that build-and-run, `dev_mode=true` is usually right. For production-quality calls, deploy first.

## Manifest (`appsscript.json`)

Declares the script's runtime requirements:

```json
{
  "timeZone": "America/Los_Angeles",
  "dependencies": {
    "enabledAdvancedServices": [
      { "userSymbol": "Drive", "serviceId": "drive", "version": "v3" }
    ]
  },
  "oauthScopes": [
    "https://www.googleapis.com/auth/script.external_request",
    "https://www.googleapis.com/auth/spreadsheets",
    "https://www.googleapis.com/auth/drive"
  ],
  "executionApi": { "access": "ANYONE" },
  "exceptionLogging": "STACKDRIVER"
}
```

The `oauthScopes` array determines what the script can do when run. **You can't run a function that needs scopes the script doesn't declare** — even if the calling agent has them.

`executionApi.access` (only relevant for API-callable functions):
- `MYSELF` — only the script owner.
- `DOMAIN` — anyone in the same Workspace domain.
- `ANYONE` — any authenticated Google user.
- `ANYONE_ANONYMOUS` — anyone, even unauthenticated (rare; for public web apps).

## Common script patterns

### Atomic cross-app operation

```js
// gs
function syncSheetToCalendar() {
  const sheet = SpreadsheetApp.openById('SHEET_ID').getSheetByName('Events');
  const cal = CalendarApp.getCalendarById('cal@example.com');
  const rows = sheet.getRange('A2:C').getValues();
  for (const [title, start, end] of rows) {
    if (!title) continue;
    cal.createEvent(title, new Date(start), new Date(end));
  }
}
```

### Time-based trigger (set up via Apps Script UI or `ScriptApp.newTrigger`)

```js
// gs
function installDailyTrigger() {
  ScriptApp.newTrigger('syncSheetToCalendar')
    .timeBased()
    .atHour(9)
    .everyDays(1)
    .create();
}
```

The MCP doesn't expose trigger creation directly — call this function via `run_script_function` once to install.

## Executions & debugging

`list_script_processes` returns recent runs (status, duration, function name). Useful for diagnosing failed scheduled triggers.

```json
{ "script_id": "...", "page_size": 50 }
```

Statuses: `RUNNING`, `COMPLETED`, `FAILED`, `TIMED_OUT`, `CANCELED`.

For full logs, the user must open the script editor's "Executions" view — the MCP only returns the process summary.

## Common pitfalls

- **Forgetting the manifest.** `update_script_content` without an `appsscript.json` entry will fail or behave unexpectedly.
- **Scope mismatch.** Script function uses `SpreadsheetApp` but manifest only declares `drive`. Returns "Authorization required" error.
- **`dev_mode` confusion.** Calling `run_script_function` without deploying *and* without `dev_mode=true` fails — there's no deployment to run.
- **Running someone else's function.** `run_script_function` requires the API caller to have appropriate access (`executionApi.access`). Locked-down scripts reject calls.
- **Quota: 6 minutes per execution** (Workspace) or 30 minutes (Workspace Plus). Long-running tasks must use triggers + batching.
- **`Code.gs` file naming.** The MCP `files[].name` is the base name without extension. `Code` → `Code.gs`. `appsscript` → `appsscript.json`.
- **No `appscript` in `--tools` list?** The README's enumerated `--tools` list omits Apps Script; the per-service page says `--tools appscript`. If your install doesn't show Apps Script tools, try restarting with `--tools appscript` or `--tool-tier extended`.

## Useful upstream links

- Apps Script API concepts: https://developers.google.com/apps-script/api/concepts
- Manifest reference: https://developers.google.com/apps-script/manifest
- Services index (advanced services etc.): https://developers.google.com/apps-script/guides/services
- Triggers: https://developers.google.com/apps-script/guides/triggers
- Quotas: https://developers.google.com/apps-script/guides/services/quotas
- Scopes: https://developers.google.com/identity/protocols/oauth2/scopes#script
