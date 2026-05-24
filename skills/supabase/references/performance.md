# Performance on Supabase Postgres

The vast majority of Supabase performance problems are: **missing indexes**, **N+1 from the client**, **RLS policies that don't use indexes**, and **wrong connection pooling mode**. Address those four first.

## Indexes

- Every FK column should have an index.
- Every column used in an RLS policy's `using`/`with check` should be indexed (e.g. `user_id`, `org_id`, `tenant_id`).
- Hot filter columns should be in composite indexes ordered to match query predicates (most-selective filter first, then range/order).
- Use partial indexes for soft-delete patterns: `create index … on posts (author_id) where deleted_at is null`.

Find missing indexes:

```sql
-- Tables doing big seq scans
select relname, seq_scan, seq_tup_read, idx_scan
from pg_stat_user_tables
order by seq_tup_read desc
limit 20;

-- Unused indexes (after running prod traffic for a while)
select schemaname, relname, indexrelname, idx_scan
from pg_stat_user_indexes
where idx_scan = 0
order by relname;
```

Or run the MCP `get_advisors` tool with `type: "performance"` — it surfaces missing indexes and unused indexes automatically.

## `EXPLAIN (ANALYZE, BUFFERS)`

```sql
explain (analyze, buffers, format text)
select * from posts where author_id = '…' and created_at > now() - interval '7 days'
order by created_at desc limit 20;
```

Look for:
- `Seq Scan` on a large table → missing index.
- High `Rows Removed by Filter` → predicate not pushed into the index.
- `Buffers: shared read=…` very high → cold cache or oversized scan.

## RLS performance

- Wrap `auth.uid()` and `auth.jwt()` in `(select …)` so Postgres caches the result for the statement.
- Avoid `EXISTS (… memberships …)` in policies on hot tables — push the relevant ID into the JWT via a custom claims hook and compare against the JWT instead.
- Don't `JOIN` against the same table inside its own policy without a `security definer` helper.

## Connection pooling — Supavisor

Supabase provides two pooler endpoints:

- **Transaction mode** (port `6543`) — pools connections per transaction. Required for serverless / Edge / short-lived clients. Does **not** support `LISTEN/NOTIFY`, prepared statements, or session-level features.
- **Session mode** (port `5432` via pooler) — pools per session. Use for long-lived workers, `LISTEN/NOTIFY`, `pg_cron`, prepared statements, or `SET LOCAL` patterns.

Match the mode to your workload. A serverless function on session mode will eventually exhaust connections; a worker that uses prepared statements on transaction mode will silently break.

## N+1 from the client

`supabase-js` joins via PostgREST resource embedding:

```ts
// One round trip, joined in Postgres:
supabase.from('posts').select('id, title, author:authors(id, name)')
```

Not:

```ts
const { data: posts } = await supabase.from('posts').select('*')
for (const p of posts) {
  await supabase.from('authors').select('*').eq('id', p.author_id) // N+1
}
```

For complex aggregations or multi-table writes, prefer a single RPC.

## Caching

- **PostgREST response cache** isn't built-in. Cache at the edge (Vercel / CloudFront) for anonymous GETs, or in your app layer.
- For per-request memoization in Next.js, leverage React `cache()` / Server Components data caching.

## Vacuum & bloat

For high-churn tables (queue tables, soft-delete tables with frequent updates), tune `autovacuum_vacuum_scale_factor` lower on the specific table. Monitor bloat via `pg_stat_user_tables.n_dead_tup`.

## Postgres extensions worth knowing

- `pg_stat_statements` — top queries by total time (enable in dashboard).
- `pg_cron` — scheduled jobs.
- `pgmq` — Supabase Queues (durable in-DB queues).
- `pg_net` — HTTP from Postgres (used by Cron → Edge Functions).
- `pgvector` — vector search.
- `pgaudit` — audit logging.
