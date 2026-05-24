# Vercel MCP

Vercel MCP is a remote, OAuth-authenticated MCP server at `https://mcp.vercel.com`. It exposes Vercel platform operations (projects, deployments, logs, domains, toolbar comments) plus doc search.

## Install (if missing)

Auto-detect and configure for all installed agents:

```sh
npx add-mcp https://mcp.vercel.com
```

Per-client examples (Cursor, Claude Code, Codex CLI, VS Code with Copilot, Windsurf, Gemini) live in the Vercel docs at `https://vercel.com/docs/agent-resources/vercel-mcp`. Authentication is OAuth; users must approve each client.

## Locating IDs

Most tools need `teamId` (`team_...`) and/or `projectId` (`prj_...`).

1. **First, read `.vercel/project.json` in the project root** — it contains `orgId` (= teamId) and `projectId`. This is the cheapest source.
2. If absent, call `list_teams` then `list_projects` to discover. Team and project *slugs* also work where IDs are accepted.

## Tool catalog

### Documentation

- `search_documentation({ topic, tokens? })` — search official Vercel docs by topic.

### Projects & teams

- `list_teams()`
- `list_projects({ teamId })`
- `get_project({ projectId, teamId })` — framework, domains, latest deployment, env summary.

### Deployments

- `list_deployments({ projectId, teamId, since?, until? })`
- `get_deployment({ idOrUrl, teamId })` — build status, regions, metadata.
- `get_deployment_build_logs({ idOrUrl, teamId, limit? })` — primary tool for diagnosing failed builds.
- `deploy_to_vercel()` — deploy the current project.

### Runtime logs

- `get_runtime_logs({ projectId, teamId, deploymentId?, environment?, level?, statusCode?, source?, since?, until?, limit?, query?, requestId? })`
  - `level`: `["error","warning","info","fatal"]`
  - `source`: `["serverless","edge-function","edge-middleware","static"]`
  - `since`/`until`: ISO or relative (`"1h"`, `"30m"`, `"7d"`)
  - `query`: full-text search across log lines.
  - Use this to investigate production errors, 5xx spikes, or to confirm a Server Action ran.

### Domains

- `check_domain_availability_and_price({ names: [...] })`
- `buy_domain({ name, country, firstName, lastName, address1, city, state, postalCode, phone, email, expectedPrice?, renew?, orgName? })`

### Protected deployments

- `get_access_to_vercel_url({ url })` — temporary shareable link for password/auth-protected deployments.
- `web_fetch_vercel_url({ url })` — fetch content from a protected deployment URL with auth.

### Toolbar (deployment comments)

- `list_toolbar_threads({ teamId, projectId?, branch?, status?, page?, search?, limit?, offset? })`
- `get_toolbar_thread({ threadId, teamId })`
- `reply_to_toolbar_thread({ threadId, teamId, markdown })`
- `edit_toolbar_message({ threadId, messageId, teamId, markdown })`
- `add_toolbar_reaction({ threadId, messageId, teamId, emoji })`
- `change_toolbar_thread_resolve_status({ threadId, teamId, resolved })`

### CLI bridge

- `use_vercel_cli({ action, command? })` — instructs the agent to invoke `vercel` CLI with `--help` to discover the right command, then run it.

## Decision rules

- **Build failed?** `get_deployment_build_logs` first, *then* try to reproduce locally with `next build`.
- **Production 500 / unexpected behavior?** `get_runtime_logs` with `level: ["error","fatal"]` and `environment: "production"`. Narrow by `since`, `statusCode`, or `query`.
- **Preview deployment is password-protected and you need to inspect it?** `web_fetch_vercel_url` (auth-aware) or `get_access_to_vercel_url` (shareable link for human review).
- **Resolving a toolbar comment after shipping a fix?** Reply with what changed, then `change_toolbar_thread_resolve_status` with `resolved: true`.

## Anti-patterns

- Hardcoding `teamId` / `projectId` instead of reading `.vercel/project.json`.
- Using `curl` against a protected preview URL instead of `web_fetch_vercel_url`.
- Buying domains without confirming pricing via `check_domain_availability_and_price` first, or without explicit user consent.
- Running destructive Vercel CLI commands without human confirmation enabled.
