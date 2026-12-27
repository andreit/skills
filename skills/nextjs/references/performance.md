# Performance

## Images (`next/image`)

- Use `<Image>` — never raw `<img>` for above-the-fold or content images.
- Provide `width` + `height` (or `fill` with a sized parent) to prevent CLS.
- Set `priority` on the LCP image (typically the hero). Do not mark every image priority.
- `sizes` prop is mandatory whenever using `fill` or responsive images. Wrong `sizes` = oversized downloads.
- Configure `images.remotePatterns` in `next.config` for any external host; wildcards are explicit and intentional.

## Fonts (`next/font`)

- `next/font/google` and `next/font/local` — automatically self-hosted, preloaded, and CLS-free.
- Subset to the scripts you actually use to shrink payload.
- Apply at the root layout level to share across the app.

## Links & prefetching

- `<Link>` prefetches the visible-in-viewport routes by default.
- Disable with `prefetch={false}` for routes that are expensive to prerender and rarely clicked.
- For server actions invoked from client buttons, consider `useTransition` so the navigation indicator stays responsive.

## Streaming

- Push slow data behind `<Suspense>`. The route shell streams immediately; data-bound parts stream as they resolve.
- `loading.tsx` at the segment level is shorthand for wrapping the page in `<Suspense>` with that fallback.

## Bundle hygiene

- Run `ANALYZE=true next build` with `@next/bundle-analyzer` to find oversized client bundles.
- Keep `'use client'` boundaries as deep in the tree as possible. Pushing a single heavy library into a leaf component avoids pulling it into the parent's bundle.
- Watch for accidentally importing server-only modules (e.g. `fs`, `node:crypto`) into client components — the build will error, but the symptom (cryptic stack trace) is sometimes blamed on Next.js when it's an import boundary issue.
- Use `serverExternalPackages` in `next.config` for native-binary or large packages that should not be bundled.

## Runtime selection

- **Node.js runtime (default):** full Node API, slower cold starts, all `node_modules` available.
- **Edge runtime:** subset of APIs, very fast cold starts, runs on Vercel Edge. Best for lightweight, latency-sensitive Route Handlers.
- Choose per-route via `export const runtime = 'edge' | 'nodejs'`. `proxy.ts` (Next.js 16) always runs on Node.js. `middleware.ts` defaults to Edge, and can use Node.js from 15.5.

## Diagnostics

- Vercel Speed Insights + Web Analytics packages drop in for real-user monitoring.
- For local profiling, use the React DevTools Profiler and Chrome's Performance tab on `next build && next start` (not `next dev`, which has overhead).
