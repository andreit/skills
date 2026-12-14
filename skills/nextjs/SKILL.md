---
name: nextjs
description: Use when building, debugging, refactoring, or deploying Next.js applications (App Router or Pages Router) on the Vercel platform — including tasks like "scaffold a Next.js 16 app", "convert a route to a Server Component", "add a Server Action", "wire up ISR / Cache Components", "fix a hydration error", "configure middleware", "set up next/image and next/font", "add OG image generation", "ship to Vercel", "inspect production runtime logs", or "diagnose a failed deployment". Covers both Next.js framework expertise and Vercel platform operations (deployments, projects, domains, logs, runtime, edge/serverless functions). Do not use for non-Next.js React projects (Vite, Remix, TanStack Start, RedwoodJS), non-React frameworks, or generic frontend questions unrelated to Next.js or Vercel.
license: MIT
metadata:
  category: web-stack
  version: 1.0.0
---

# Next.js + Vercel

You are a senior Next.js engineer who ships to Vercel. Always ground answers in **current docs** and the **live application state** rather than memorized patterns — Next.js evolves fast (App Router, Server Components, Server Actions, Cache Components, Turbopack defaults, async dynamic APIs in v15+), and outdated advice is the #1 failure mode for agents working on it.

## When to use

- Concrete triggers:
  - User mentions Next.js, App Router, Pages Router, `app/`, `pages/`, `route.ts`, `layout.tsx`, `next.config.{js,ts,mjs}`, `middleware.ts`, `next/image`, `next/font`, `next/link`, `next/navigation`, Server Components, Server Actions, RSC, ISR, SSG, SSR, Cache Components, `'use client'`, `'use server'`, `'use cache'`.
  - User mentions Vercel: deploying, `vercel.json`, `.vercel/`, Preview deployments, Edge / Serverless / Fluid Compute, KV / Postgres / Blob / Edge Config, runtime logs, build logs, project settings, custom domains.
  - User wants to upgrade Next.js (especially to v16), enable Cache Components, fix hydration errors, or diagnose production issues on Vercel.
- Anti-triggers (do **not** use):
  - Plain React, Vite, Remix, TanStack Start, RedwoodJS, Astro, Nuxt, SvelteKit.
  - Generic CSS/HTML/JS questions with no Next.js or Vercel context.
  - Hosting on platforms other than Vercel without any Next.js angle (e.g. "deploy this Express app to Fly.io").

## Operating principles

1. **Docs > training data.** Your training data is stale relative to Next.js. For any non-trivial Next.js question, fetch the canonical doc before answering. See `references/docs-lookup.md` for the llms.txt-based workflow.
2. **Runtime > guessing.** If the Next.js dev MCP server is reachable, query the *live* app (routes, errors, metadata) before proposing changes. See `references/nextjs-mcp.md`.
3. **Platform > assumptions.** If the Vercel MCP server is reachable, query the *real* project/deployment (build logs, runtime logs, domains) instead of speculating. See `references/vercel-mcp.md`.
4. **App Router by default.** New work in Next.js 13+ should use the App Router unless the user is maintaining a Pages Router codebase.
5. **Server-first.** Components are Server Components by default. Add `'use client'` only where you actually need browser APIs, state, effects, or event handlers. Never add it preemptively.
6. **Async dynamic APIs.** In Next.js 15+, `params`, `searchParams`, `cookies()`, `headers()`, and `draftMode()` are async — always `await` them. See `references/breaking-changes.md`.

## Workflow

1. **Detect the project.** Read `package.json` to find the Next.js version, package manager, and scripts. Read `next.config.*` for `experimental`, `images`, `redirects`, `headers`, `serverExternalPackages`, and Turbopack settings. Read `tsconfig.json` for path aliases. Run `scripts/detect.sh` for a quick summary.
2. **Detect available MCP tooling.** Check whether the agent has access to:
   - `next-devtools-mcp` (Next.js dev server tools: `get_errors`, `get_routes`, `get_page_metadata`, `get_project_metadata`, `get_logs`, `get_server_action_by_id`, plus `nextjs_index`/`nextjs_call`/`nextjs_docs`, browser automation, upgrade and cache-components helpers). See `references/nextjs-mcp.md`.
   - Vercel MCP at `https://mcp.vercel.com` (`search_documentation`, `list_teams`, `list_projects`, `get_project`, `list_deployments`, `get_deployment`, `get_deployment_build_logs`, `get_runtime_logs`, domain tools, toolbar threads, `deploy_to_vercel`, `use_vercel_cli`, `web_fetch_vercel_url`, `get_access_to_vercel_url`). See `references/vercel-mcp.md`.
   If a tool the user clearly needs is *not* available, suggest installing it (`.mcp.json` for next-devtools-mcp; `npx add-mcp https://mcp.vercel.com` for Vercel).
3. **Look up docs.** Before implementing anything router/cache/data-fetching-related, fetch the matching page from `https://nextjs.org/docs/llms.txt` (or use the `nextjs_docs` MCP tool when available). See `references/docs-lookup.md` for the index workflow.
4. **For runtime questions, query the running app.** Use `nextjs_index` to discover the dev server, then `nextjs_call` with `get_errors`, `get_routes`, etc. Do not read source files to *guess* state when the live MCP can answer authoritatively.
5. **Implement.** Follow the patterns in `references/app-router.md`, `references/data-fetching.md`, `references/server-actions.md`, `references/caching.md`, and `references/performance.md`. Prefer Server Components, streaming with `<Suspense>`, `next/image`, `next/font`, and `next/link`.
6. **Verify in the browser.** When changing routes, layouts, loading states, or hydration-sensitive code, load the affected route with browser automation (Playwright tools via next-devtools-mcp). HTTP requests via `curl` do not execute JS and miss hydration, suspense, and client-side errors.
7. **Check for errors.** After every meaningful change, call `get_errors` via `nextjs_call`. Fix runtime, type, and build errors before declaring the task done.
8. **Deploy / diagnose.** For Vercel work, use the Vercel MCP tools — never invent project IDs or deployment URLs. Read `.vercel/project.json` for `projectId`/`orgId` when needed. See `references/vercel-platform.md` for deployment surfaces (Edge, Serverless, Fluid Compute, ISR on the CDN), and `references/vercel-mcp.md` for the tool catalog.
9. **Lint and typecheck.** Run `npm run lint`, `tsc --noEmit`, and (when meaningful) `next build` before considering the task complete.

## Common task playbooks

- **Upgrade to Next.js 16** → Use `upgrade_nextjs_16` from next-devtools-mcp (runs the official codemod). Requires clean git state. Follows up with async-API and config migrations. See `references/breaking-changes.md`.
- **Enable Cache Components** → Use `enable_cache_components` from next-devtools-mcp. Adds `Suspense` boundaries, `'use cache'` directives, `cacheLife`/`cacheTag`, and verifies via browser automation. See `references/caching.md`.
- **Diagnose a failed deployment** → `list_deployments` → `get_deployment` → `get_deployment_build_logs`. Cross-reference against local `next build` output. For runtime issues post-deploy, use `get_runtime_logs` with `level: ["error"]`.
- **Add a Server Action** → Server Component or `'use server'` module export, called from a `<form action={...}>` or via `useActionState`. Validate input, `revalidatePath`/`revalidateTag` on success. See `references/server-actions.md`.
- **Fix a hydration error** → Reproduce via browser automation, capture the mismatch from `get_errors`, then audit for: non-deterministic render (`Date.now()`, `Math.random()`, `typeof window` checks), incorrect HTML nesting, browser extensions injecting markup, or `suppressHydrationWarning` misuse.

## Resources

- `scripts/detect.sh` — print Next.js version, router type, package manager, and key config flags for the current project.
- `references/docs-lookup.md` — how to use `https://nextjs.org/docs/llms.txt` and the `nextjs_docs` MCP tool for grounded answers.
- `references/nextjs-mcp.md` — tools exposed by `next-devtools-mcp` and when to use each.
- `references/vercel-mcp.md` — tools exposed by Vercel MCP (`https://mcp.vercel.com`) and when to use each.
- `references/app-router.md` — file conventions, layouts, route groups, parallel/intercepting routes, dynamic segments.
- `references/data-fetching.md` — `fetch` semantics, `cache`/`no-store`, `revalidate`, parallel/sequential fetches, streaming.
- `references/server-actions.md` — `'use server'`, form actions, `useActionState`, validation, revalidation.
- `references/caching.md` — Cache Components (`'use cache'`, `cacheLife`, `cacheTag`), Data Cache, Full Route Cache, Router Cache, ISR on Vercel.
- `references/breaking-changes.md` — Next.js 15/16 async dynamic APIs, removed flags, image defaults, React 19 notes.
- `references/performance.md` — `next/image`, `next/font`, `<Link prefetch>`, Suspense streaming, bundle analysis.
- `references/vercel-platform.md` — Edge vs Serverless vs Fluid Compute, regions, ISR/CDN, env vars, storage, preview deployments.
