# Data fetching

## Default semantics (App Router)

- `fetch()` in a Server Component is the canonical data-fetching primitive.
- Default cache behavior changed across versions — **look it up in the docs** before relying on defaults. In Cache Components mode, use `'use cache'` instead.

## Per-request options

```ts
// Force fresh data on every request:
await fetch(url, { cache: 'no-store' })

// Cache, revalidate every 60s:
await fetch(url, { next: { revalidate: 60 } })

// Cache, invalidate by tag:
await fetch(url, { next: { tags: ['products'] } })
```

## Parallel vs sequential

Parallel — initiate together, await together:

```ts
const [user, posts] = await Promise.all([getUser(id), getPosts(id)])
```

Sequential — only when a later fetch depends on an earlier one's result.

## Streaming with Suspense

Wrap slow data dependents in `<Suspense fallback={...}>` so the rest of the page paints immediately. Pair with `loading.tsx` at the segment level for full-route fallbacks.

```tsx
<Suspense fallback={<Skeleton />}>
  <SlowPanel />
</Suspense>
```

## Server-only utilities

- `next/headers`: `cookies()`, `headers()`, `draftMode()` — all async in v15+.
- `server-only` package: throws at build time if a module is accidentally imported into a client component.
- Direct DB / ORM access (Prisma, Drizzle, Postgres clients) belongs in Server Components and Server Actions, never client components.

## Route Handlers (`app/.../route.ts`)

```ts
export async function GET(request: Request) {
  return Response.json({ ok: true })
}
```

- `runtime`: `'nodejs'` (default) or `'edge'`.
- `dynamic`: `'force-static'`, `'force-dynamic'`, `'error'`, `'auto'`.
- Use Route Handlers for: webhooks, third-party callbacks, public JSON APIs, OG image endpoints, cron targets. **Do not** call your own Route Handlers from your own Server Components — call the underlying function directly.

## Pages Router (`getServerSideProps`, `getStaticProps`)

Only relevant when maintaining legacy code. Do not introduce Pages-Router patterns into a new App Router project.
