# Vercel platform

## Compute surfaces

| Surface | When |
|---|---|
| **Serverless Functions (Node.js)** | Default for Route Handlers and Server Components. Full Node API. Region-pinned. |
| **Edge Functions / Edge Runtime** | `middleware.ts` (its default runtime) and routes that opt in (`export const runtime = 'edge'`). Not `proxy.ts`, which runs on Node.js. Globally distributed, very fast cold start, restricted API. |
| **Fluid Compute** | Newer execution model that reduces cold starts and improves concurrency. Enable per-project in Vercel settings; no code changes for most apps. |
| **Static / ISR** | Pre-rendered routes served from the CDN. Background regeneration via `revalidate` / `revalidateTag`. |

When in doubt, default to Serverless (Node) and only move to Edge for measured latency wins.

## Project anatomy on disk

- `.vercel/project.json` — `projectId` and `orgId`, written by `vercel link`. **Read this before calling Vercel MCP tools that need IDs.**
- `vercel.json` — project-level overrides for build settings, redirects, headers, rewrites, cron, function configs. Most Next.js apps need none of this; only add what you can't express in `next.config`.
- `.vercelignore` — excludes from the deployed bundle.

## Environments

Three environments: **Production**, **Preview** (per-branch / per-PR), **Development** (local).

- Env vars are scoped per environment. Set via Vercel dashboard or `vercel env`.
- `NEXT_PUBLIC_*` is exposed to the client bundle — never put secrets in this prefix.
- For previews, every PR gets a unique URL. Branch URLs (`<branch>-<project>.vercel.app`) are also generated.

## Storage / data (Vercel-native options)

- **Vercel KV** (Redis-compatible) — fast key/value, sessions, rate-limiting.
- **Vercel Postgres** — managed Postgres (via Neon).
- **Vercel Blob** — object storage with HTTP read URLs, ideal for user uploads.
- **Edge Config** — ultra-low-latency read-only config for feature flags and lookup tables.

All are accessible from Server Components, Server Actions, and Route Handlers via their respective SDKs. Confirm current SDK names from the Vercel docs — package names have changed historically.

## Deployment lifecycle

1. Push to a branch → Vercel creates a Preview deployment.
2. Each commit replaces that branch's Preview alias.
3. Merging to the production branch → Vercel creates a Production deployment.
4. Promotions, rollbacks, and aliasing are dashboard/CLI operations.

To trigger a deploy from an agent, use the `deploy_to_vercel` MCP tool (preferred) or `vercel --prod` / `vercel` CLI. Always show the user the deployment URL after.

## Diagnosing on Vercel

1. **Build failed:** `get_deployment_build_logs` (Vercel MCP). Reproduce with `next build` locally.
2. **Runtime errors in prod:** `get_runtime_logs` with `level: ["error","fatal"]`, narrow by `since` and `query`.
3. **Bad response from a specific request:** ask the user for the `x-vercel-id` header, then `get_runtime_logs` with `requestId`.
4. **Preview is auth-protected:** `web_fetch_vercel_url` to inspect content, `get_access_to_vercel_url` to share with a human reviewer.
5. **Comments on a preview from the Vercel Toolbar:** `list_toolbar_threads` → `get_toolbar_thread` → fix → `reply_to_toolbar_thread` → `change_toolbar_thread_resolve_status`.

## Headers, redirects, rewrites

Prefer `next.config` (`async redirects()`, `async rewrites()`, `async headers()`) over `vercel.json` so the rules are version-controlled with the framework and work in `next dev`.

## Cron

Define cron jobs in `vercel.json` (`crons` array) pointing at Route Handlers. Validate that the handler authenticates the request (check `Authorization` header against `CRON_SECRET`).
