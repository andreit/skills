# App Router

Default for any Next.js work on v13+. Lives under `app/`.

## File conventions (per segment)

| File | Role |
|---|---|
| `page.tsx` | Renders the route. Required to make a segment publicly routable. |
| `layout.tsx` | Wraps the segment and all its children. Persists across navigation. Root layout required at `app/layout.tsx` (must render `<html>` and `<body>`). |
| `template.tsx` | Like layout but re-mounts on navigation (rare; use for entry animations). |
| `loading.tsx` | Suspense fallback for the segment subtree. |
| `error.tsx` | Error boundary for the segment subtree. Client component. Wrap with `not-found.tsx` for 404s only. |
| `not-found.tsx` | Rendered when `notFound()` is called. |
| `route.ts` | Route Handler (HTTP method exports: `GET`, `POST`, …). Mutually exclusive with `page.tsx` at the same segment. |
| `default.tsx` | Fallback for parallel route slots that did not match. |
| `proxy.ts` | Runs before a request reaches a route; exports a `proxy` function. Sits next to `app/`, at the project root or in `src/`. Next.js 15 and earlier call it `middleware.ts`. |

## Dynamic segments

- `[slug]` — single dynamic param. Accessed via async `params`.
- `[...slug]` — catch-all.
- `[[...slug]]` — optional catch-all.
- In v15+, `params` and `searchParams` are **Promises** — `await` them or use React's `use()`.

```tsx
// app/blog/[slug]/page.tsx
export default async function Page({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  // ...
}
```

## Route groups & private folders

- `(group)` — segment that does not appear in the URL. Use to share layouts without affecting the path.
- `_private` — folder excluded from routing entirely. Good for colocated components.

## Parallel & intercepting routes

- **Parallel:** `@slot` folders render alongside `children` in the layout. Useful for dashboards with simultaneous panes.
- **Intercepting:** `(.)foo`, `(..)foo`, `(...)foo` — render `foo` in place of the current route (e.g. photo modal on top of feed) while preserving deep-linkability.

## Server vs Client Components

- Default: **Server Component**. Can `async`/`await`, read cookies/headers, talk to databases directly. Cannot use `useState`, `useEffect`, event handlers, browser APIs, or React Context that depends on those.
- Add `'use client'` at the top of a file to mark it (and everything it imports) as client. The directive is contagious downward; do not add it at the page level "just in case".
- Pass server data into client components via props (must be serializable). For non-serializable data, keep work in the server component.

## Metadata

- Static: `export const metadata: Metadata = { ... }` in a layout or page.
- Dynamic: `export async function generateMetadata({ params }) { ... }`.
- Viewport: separate `export const viewport` / `generateViewport`.
- OG images: `opengraph-image.tsx` (or `.jpg`, `.png`, `icon.tsx`, `apple-icon.tsx`, etc.).

## Linking & navigation

- `next/link` for client-side navigation. Prefetches in the viewport by default.
- `next/navigation`: `useRouter`, `usePathname`, `useSearchParams`, `redirect`, `notFound`, `permanentRedirect`.

When in doubt about any of the above, fetch the exact reference page from `https://nextjs.org/docs/llms.txt`.
