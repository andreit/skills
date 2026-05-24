# Supabase docs lookup

Supabase publishes an LLM-friendly index at `https://supabase.com/llms.txt` with sub-indexes for guides and per-language references. Always prefer this over training data.

## Top-level index

`https://supabase.com/llms.txt` — entry point with links to:

- `https://supabase.com/llms-full.txt` — the entire docs corpus in one file (large; use sparingly).
- `https://supabase.com/llms/guides.txt` — guides index (Auth, Database, Storage, Realtime, Edge Functions, Vector, Cron, Queues, Deployment, Local Dev, etc.).
- `https://supabase.com/llms/js.txt` — `supabase-js` reference (also `dart.txt`, `swift.txt`, `kotlin.txt`, `python.txt`, `csharp.txt`).
- `https://supabase.com/llms/cli.txt` — CLI reference.

Plus product overview Markdown:

- `https://supabase.com/database.md`, `auth.md`, `storage.md`, `edge-functions.md`, `realtime.md`, `vector.md`, `modules/cron.md`, `modules/queues.md`, `pricing.md`.

## Workflow

1. **Prefer the MCP `search_docs` tool** when the Supabase MCP server is available — it returns ranked, scoped results.
2. Otherwise fetch `https://supabase.com/llms/guides.txt` first, scan for the topic, then fetch the specific guide URL it lists. Do **not** fetch `llms-full.txt` unless you've already tried the targeted route.
3. For SDK questions (`supabase.from(...).select(...)`, auth methods, storage methods), fetch the language-specific reference (e.g. `https://supabase.com/llms/js.txt`).
4. For CLI questions (`supabase db push`, `supabase functions deploy`, branching commands), fetch `https://supabase.com/llms/cli.txt`.

## When NOT to refetch

If you've already loaded a doc in this session and the user's follow-up is a clarification, reuse the loaded content. Do not refetch unless the topic shifts or the user explicitly asks for the latest.

## Version notes

Docs are versionless on supabase.com — they reflect current platform behavior. Self-hosted Supabase users on older releases may hit divergences; if the user mentions self-hosting, ask which version they're on.
