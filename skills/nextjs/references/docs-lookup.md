# Next.js docs lookup

Next.js publishes a machine-readable docs index. Always prefer it over training-data recall.

## Sources

- **Index (paths only):** `https://nextjs.org/docs/llms.txt`
- **Full doc content:** append `.md` to any docs URL, e.g. `https://nextjs.org/docs/app/api-reference/functions/cookies.md`.
- **Semantic sitemap:** `https://nextjs.org/docs/sitemap.md`

## Workflow without MCP

1. Fetch `https://nextjs.org/docs/llms.txt`.
2. Search the index text for the topic (`grep`-style match on keywords like `cookies`, `revalidatePath`, `proxy`, `image`, `cacheLife`).
3. Fetch the exact `.md` URL for that doc and read it before writing code.

## Workflow with `next-devtools-mcp`

When `next-devtools-mcp` is available, prefer:

1. Read the MCP resource `nextjs-docs://llms-index` to get the index.
2. Call `nextjs_docs` with the exact `path` from the index, e.g. `path: "/docs/app/api-reference/functions/cookies"`.
3. Do **not** guess paths — always derive them from the index.

## When to look things up (non-exhaustive)

- Any `next.config` field you have not personally written this session.
- Any function from `next/headers`, `next/navigation`, `next/cache`, `next/server`, `next/image`, `next/font`.
- Async dynamic APIs (`params`, `searchParams`, `cookies`, `headers`, `draftMode`) — semantics change between major versions.
- File conventions: `loading.tsx`, `error.tsx`, `not-found.tsx`, `template.tsx`, `default.tsx`, parallel routes `@slot`, intercepting routes `(.)`, `(..)`, `(...)`.
- Caching: `'use cache'`, `cacheLife`, `cacheTag`, `revalidatePath`, `revalidateTag`, `unstable_cache`, fetch `cache`/`next.revalidate`/`next.tags`.
- Proxy (formerly middleware) matcher syntax and runtime constraints.
- `generateStaticParams`, `generateMetadata`, `generateViewport`, `generateImageMetadata`.

## Anti-patterns

- Quoting API surfaces from memory (especially anything labeled `unstable_*` or `experimental_*` — they churn).
- Assuming Pages Router patterns work in App Router (they often don't).
- Skipping the index and fetching arbitrary `/docs/...` URLs that may not exist.
