# Breaking changes & version notes

Always confirm the project's Next.js version (`package.json` → `next`) before applying any of this. When uncertain, fetch the relevant page from `https://nextjs.org/docs/llms.txt`.

## Next.js 15

- **Async dynamic APIs.** `params`, `searchParams`, `cookies()`, `headers()`, `draftMode()` now return Promises. Always `await`. A codemod is shipped — run it during upgrade.
- **`fetch` cache default flipped.** No longer cached by default; opt in with `cache: 'force-cache'` or `next.revalidate`.
- **Route Handler default behavior changes** — re-read `route.ts` semantics.
- **React 19** is the supported React version.

## Next.js 16

- **Cache Components flag.** Top-level `cacheComponents: true` in `next.config`, stable since 16.0.0 and off by default. Migration path: use `enable_cache_components` MCP tool.
- **Turbopack stable** for production builds in addition to dev.
- **Built-in MCP endpoint** at `/_next/mcp` — no extra config beyond installing `next-devtools-mcp` in `.mcp.json`.
- **Image defaults updated** (formats, sizes, optimization). Check `next.config.images` after upgrading.
- **`middleware.ts` is deprecated; use `proxy.ts`.** Rename the file and its `middleware` export to `proxy`. Proxy runs on the Node.js runtime only, and setting `runtime` in it throws an error. Keep `middleware.ts` if the code needs the Edge runtime; the upgrade codemod renames it, so check its result.
- **Deprecated/removed APIs** cleared out by the codemod.

Always run the **official codemod first** before manual fixes:

```sh
npx @next/codemod@latest upgrade latest
```

Or invoke `upgrade_nextjs_16` from `next-devtools-mcp` — it runs the codemod (requiring a clean git working tree), then walks remaining manual issues.

## Pages Router → App Router

This is a migration, not an upgrade. The codemod does not do it for you. Plan it as a multi-step refactor:

1. Stand up `app/layout.tsx` and `app/page.tsx` alongside existing `pages/`. Both routers coexist.
2. Move routes one at a time. Convert `getServerSideProps`/`getStaticProps` into Server Component async functions.
3. Replace `next/router` imports with `next/navigation`. The hook names and shapes differ.
4. Replace `_app.tsx` and `_document.tsx` with the root layout.
5. Delete `pages/` once parity is verified.
