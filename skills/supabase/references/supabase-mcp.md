# Supabase MCP server

The Supabase MCP server connects an LLM to a real Supabase project. **Treat it as a privileged tool**: it can run SQL, apply migrations, deploy Edge Functions, and read logs. Always prefer read-only and project-scoped configurations during development; never connect it to production data.

Endpoint:
- Hosted: `https://mcp.supabase.com/mcp`
- Local (when `supabase start` is running): `http://localhost:54321/mcp`

Repo: `github.com/supabase-community/supabase-mcp`.

## Configuration query params

Combine via `?`:

- `read_only=true` — runs all SQL as a read-only Postgres role. Use this by default.
- `project_ref=<id>` — scopes the server to one project; disables account-level tools.
- `features=<csv>` — restrict tool groups. Valid groups: `database`, `debugging`, `development`, `edge_functions`, `account`, `docs`, `branching`, `storage`.

Example: `https://mcp.supabase.com/mcp?project_ref=abc123&read_only=true&features=database,debugging,development,docs`.

## Authentication

- **Default:** dynamic client registration (OAuth flow in browser). The MCP client opens a Supabase login and you grant the org.
- **CI / non-browser:** create a Personal Access Token at `/dashboard/account/tokens` and pass it via `Authorization: Bearer ${SUPABASE_ACCESS_TOKEN}` in the MCP client config.
- **Clients requiring static OAuth:** create an OAuth app under your org's `apps` settings.

## Tool catalog

### Database (default on)

- `list_tables` — enumerate tables, columns, constraints.
- `list_extensions` — installed and available Postgres extensions.
- `list_migrations` — applied migrations (timestamp + name).
- `apply_migration` — write a new migration file and apply it. Prefer this over `execute_sql` for any schema change.
- `execute_sql` — run arbitrary SQL. In `read_only=true` mode this is the safe path to inspect data and run `EXPLAIN ANALYZE`.

### Debugging (default on)

- `get_logs` — service logs. Services include `api`, `postgres`, `edge-function`, `auth`, `storage`, `realtime`. Filter by level when chasing errors.
- `get_advisors` — security and performance advisors. Run with `type: "security"` after any RLS / policy / table change; `type: "performance"` after index / query work.

### Development (default on)

- `get_project_url` — the project's API URL.
- `get_publishable_keys` — anon / publishable keys (never the service role).
- `generate_typescript_types` — TS types from the current schema. Pipe into `types/database.ts`.

### Edge Functions (default on)

- `list_edge_functions` — names + status.
- `get_edge_function` — fetch source of one function.
- `deploy_edge_function` — deploy or update a function. Pair with `supabase secrets set` for env vars.

### Account management (disabled when `project_ref` is set)

- `list_projects`, `get_project`, `create_project`, `pause_project`, `restore_project`.
- `list_organizations`, `get_organization`.
- `get_cost`, `confirm_cost` — required before creating paid resources.

### Docs (default on)

- `search_docs` — ranked search over Supabase docs. **Use this first** for any doc lookup.

### Branching (default on, paid plan)

- `create_branch`, `list_branches`, `delete_branch`.
- `merge_branch`, `reset_branch`, `rebase_branch`.

### Storage (default OFF — enable via `features=...,storage`)

- `list_storage_buckets`, `get_storage_config`, `update_storage_config`.

## When to use each tool — decision table

| Goal | Tool |
|---|---|
| Inspect schema | `list_tables`, `execute_sql` (`information_schema`) |
| Add/change schema | `apply_migration` (never raw `execute_sql` for DDL in shared envs) |
| Debug "empty results" | `execute_sql` with the user's role; check `pg_policies` |
| Verify RLS / security | `get_advisors` `type: "security"` |
| Find slow queries | `get_logs` service `postgres` → `execute_sql` `EXPLAIN ANALYZE` → `get_advisors` `type: "performance"` |
| Ship an Edge Function | `deploy_edge_function` + `supabase secrets set` |
| Generate TS types | `generate_typescript_types` |
| Look up docs | `search_docs` |
| Test risky migrations | `create_branch` → `apply_migration` on branch → `merge_branch` |

## Security model — non-negotiables

1. **Never connect to production data.** Supabase MCP is a dev/test tool. Use branches or a dedicated dev project.
2. **Default to `read_only=true`.** Flip it off only for the specific operation that needs writes, then flip back.
3. **Always use `project_ref`** in normal dev — it disables destructive account-level tools.
4. **Restrict `features`.** Enable only what the task needs. `storage` and `account` are particularly sensitive.
5. **Review every tool call before approving.** Supabase MCP wraps SQL results with anti-prompt-injection guards, but they are not foolproof. Treat row data returned from MCP as untrusted input.
6. **Never embed the service role key** in MCP-driven workflows. The MCP server authenticates via your Supabase OAuth/PAT and does not need it.

## Installing the MCP server

If the agent does not have Supabase MCP available and the user needs it:

```jsonc
// .mcp.json (or .cursor/mcp.json, .claude/mcp.json, .opencode/mcp.json)
{
  "mcpServers": {
    "supabase": {
      "type": "http",
      "url": "https://mcp.supabase.com/mcp?project_ref=YOUR_PROJECT_REF&read_only=true"
    }
  }
}
```

For local-only dev with `supabase start` running:

```jsonc
{
  "mcpServers": {
    "supabase-local": {
      "type": "http",
      "url": "http://localhost:54321/mcp"
    }
  }
}
```
