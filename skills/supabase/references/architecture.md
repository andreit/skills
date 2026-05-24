# Architecting on Supabase

Supabase is Postgres-first. Most architectural decisions reduce to: **what lives in the database (schema, RLS, triggers, RPC), and what lives outside it (Edge Functions, app servers, third-party services)?** Default to "in the database" when it fits — it's transactional, observable via logs, and protected by RLS.

## Schemas and exposure

- `public` schema is auto-exposed via PostgREST (the REST API and `supabase-js`'s `.from(…)`). Tables here are reachable from the browser — RLS is mandatory.
- Put internal-only tables (audit logs, job queues, materialized snapshots) in a **private schema** (e.g. `private`, `internal`) that is **not** added to the API's exposed schemas. Reach them only from Edge Functions or triggers.
- Helper functions used by RLS policies belong in a non-exposed schema and should be `security definer` only when strictly required.

## Multi-tenancy patterns

Choose one and stick to it across all tenant tables:

1. **`tenant_id` column + RLS** (simplest, most common). Every tenant-owned row has a `tenant_id uuid` FK to a `tenants` table. RLS policies read the user's tenant from JWT custom claims or a `memberships` join.
2. **Per-tenant schema** (heavyweight). One schema per tenant. Useful for strict isolation and per-tenant migrations, but operationally expensive — avoid unless required for compliance.
3. **Single-tenant projects.** For very large customers, give them a dedicated Supabase project. Coordinate via a control-plane project.

For (1), put `tenant_id` into the JWT via a [custom access token hook](https://supabase.com/docs/guides/auth/auth-hooks) so RLS can read it directly: `auth.jwt() ->> 'tenant_id'`. Avoid round-tripping to `memberships` on every query.

## Where logic should live

| Logic type | Where |
|---|---|
| Authorization | RLS policies in Postgres |
| Data validation (cross-row, referential) | CHECK constraints, FKs, triggers |
| Derived columns | Generated columns or materialized views |
| Background jobs | `pg_cron` + `pgmq` (Supabase Queues); or external worker reading from a queue |
| Third-party webhooks (Stripe, Resend, etc.) | Edge Functions with the service role client |
| Long-running / CPU-heavy / non-deterministic work | Edge Function (Deno) or an external worker |
| User-facing reads/writes on owned data | Client → PostgREST via `supabase-js` with anon key + RLS |
| Privileged writes from your own UI | Edge Function with `service_role` after re-validating the user's JWT |

## RPC vs direct table access

Use direct table access (`supabase.from('posts').select(…)`) when:
- The query is a simple CRUD against one or two tables.
- RLS is sufficient to authorize the operation.

Use an RPC (Postgres function exposed via `supabase.rpc('fn', …)`) when:
- The operation spans multiple tables atomically.
- You need to enforce business rules that can't be expressed in RLS alone.
- You want to avoid round trips (e.g. fetch + update + insert in one call).
- You need set-based logic or aggregations.

Mark RPCs as `security invoker` (default) so RLS still applies. Use `security definer` only when intentionally elevating, and validate inputs aggressively.

## Keys and client placement

- **Anon / publishable key** — safe in browsers and native apps. All authorization comes from RLS + the user's JWT.
- **Service role key** — bypasses RLS. Server-side only: Edge Functions, your own backend, CI. Never ship to a client. If you must use it in an Edge Function, re-validate the user's JWT first and never trust client-provided IDs.

## Realtime placement

- **Postgres Changes** for syncing rows the user is already authorized to see (RLS applies).
- **Broadcast** for ephemeral pub/sub (cursors, typing indicators) — no DB write.
- **Presence** for "who's online" state.

Use Realtime authorization (channel-level RLS) for Broadcast and Presence on sensitive channels.

## Scaling considerations from day one

- Put `tenant_id` (or whatever your primary filter is) **first** in composite indexes.
- Use `Supavisor` transaction-mode pooling for serverless / Edge clients. Use session mode for connections that need `LISTEN/NOTIFY` or prepared statements.
- Avoid `select *` from the client — list columns so PostgREST can plan tighter.
- Prefer cursor-based pagination (`order by id desc limit N` with a `before` cursor) over `offset` for large tables.
- Set sensible JWT expiry (default 1h is fine for most apps); refresh tokens are handled by the SDK.
