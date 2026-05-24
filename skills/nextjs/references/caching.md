# Caching

Caching in Next.js has two regimes:

1. **Legacy (default through 15.x without opt-in):** Data Cache + Full Route Cache + Router Cache + Request Memoization, controlled per-`fetch` and per-segment.
2. **Cache Components (stable in canary post-16, opt-in via `experimental.cacheComponents` in 16.0.0):** explicit `'use cache'` directives with `cacheLife` and `cacheTag`.

Always confirm which regime the project uses (`next.config.*` → `experimental.cacheComponents`).

## Cache Components (`'use cache'`)

```tsx
// Cache the entire async component
async function ProductList() {
  'use cache'
  cacheLife('hours')
  cacheTag('products')
  const products = await db.product.findMany()
  return <ul>...</ul>
}

// Cache a specific function
async function getUser(id: string) {
  'use cache'
  cacheLife('minutes')
  return db.user.findUnique({ where: { id } })
}
```

Variants:
- `'use cache'` — public cache.
- `'use cache: private'` — per-user cache (still server-side, scoped to the request's identity).

`cacheLife` profiles (`seconds`, `minutes`, `hours`, `days`, `weeks`, `max`) and custom profiles control stale/revalidate windows. `cacheTag` lets `revalidateTag` invalidate it.

Migration is automatable via the next-devtools-mcp `enable_cache_components` tool — it inserts Suspense boundaries, `'use cache'` directives, `generateStaticParams`, and verifies in the browser.

## Legacy caching primitives

- **fetch options:**
  - `{ cache: 'force-cache' }` — opt into the Data Cache.
  - `{ cache: 'no-store' }` — never cache.
  - `{ next: { revalidate: N } }` — time-based.
  - `{ next: { tags: ['...'] } }` — tag-based.
- **Segment config:**
  - `export const dynamic = 'force-static' | 'force-dynamic' | 'error' | 'auto'`
  - `export const revalidate = 60`
  - `export const fetchCache = 'default-cache' | 'force-no-store' | ...`
- **`unstable_cache(fn, keys, options)`** — wraps an arbitrary async function with the Data Cache (use sparingly; prefer Cache Components going forward).
- **Invalidation:** `revalidatePath('/path')`, `revalidateTag('tag')` — call from a Server Action or Route Handler.

## ISR on Vercel

Vercel's CDN honors Next.js's segment-level `revalidate` and tag-based invalidation. Stale-while-revalidate is the default behavior: the CDN serves the cached version and triggers a background regeneration. No Vercel-specific config needed beyond the standard Next.js APIs.

## Anti-patterns

- Mixing `'use cache'` and legacy `fetch({ cache })` semantics in the same component without understanding precedence — re-read the docs.
- Caching authenticated, per-user data with public `'use cache'`. Use `'use cache: private'` or skip caching entirely.
- Forgetting to `revalidatePath`/`revalidateTag` after mutations — leads to "the data didn't update" bug reports.
- Setting `dynamic = 'force-dynamic'` everywhere "to be safe" — defeats Vercel's CDN and ISR.
