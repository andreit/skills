# Production readiness checklist

Run through this before flipping a Supabase project to production. Pair every section with the relevant MCP tool when available.

## Security

- [ ] **RLS enabled on every table** in `public` (and every other exposed schema). Verify: `select relname from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;` — should return zero rows.
- [ ] **Policies cover all operations** (`select`, `insert`, `update`, `delete`) for every role that should reach the table. Tables with RLS on but no policy return *nothing* — sometimes intentional, often a bug.
- [ ] **`UPDATE` policies have both `using` and `with check`.** Otherwise users can update rows into states they can't write directly.
- [ ] **No `security definer` functions exposed via PostgREST** unless intentional and input-validated.
- [ ] **MCP `get_advisors` security run is clean** — zero errors, warnings triaged.
- [ ] **Service role key** is in server-only env vars (Edge Function secrets, your backend env). Never in `NEXT_PUBLIC_*` or any client bundle.
- [ ] **Auth providers configured** for production: correct redirect URLs, email sender domain (SPF/DKIM/DMARC), OAuth credentials separate from dev.
- [ ] **Auth rate limits** tuned: signups, OTP, magic links, token refresh.
- [ ] **Captcha** enabled on signup if your product is abuse-prone.
- [ ] **JWT expiry** set deliberately (default 3600s is fine for most apps; lower for high-sensitivity).
- [ ] **MFA enforced** on admin / billing flows via AAL2 policies.
- [ ] **Database password rotated** away from any dev-shared value, stored in a secret manager.

## Performance

- [ ] **MCP `get_advisors` performance run is clean** — no missing indexes on FK or RLS columns.
- [ ] **Composite indexes** ordered for hot query patterns (tenant first, then filter/range columns).
- [ ] **Slow query log reviewed** via `get_logs` service `postgres`, top offenders fixed.
- [ ] **Connection pooling mode** matches the workload (Supavisor transaction mode for serverless; session mode for workers/cron).
- [ ] **Client queries select explicit columns**, not `*`.
- [ ] **Realtime publications** include only the tables you actually subscribe to.

## Reliability

- [ ] **PITR (Point-in-Time Recovery)** enabled (Pro plan+) — daily backups are not sufficient for any real product.
- [ ] **Region** matches your users (or close to them); for global apps consider read replicas (Pro+) or edge caching.
- [ ] **Branching** used for migrations: create a branch, apply migration, run advisors, merge.
- [ ] **Edge Function timeouts/retries** sane; webhooks idempotent (dedupe on event id).
- [ ] **Cron jobs** have alerting on failure (log into a table; alert if no row in expected window).
- [ ] **Storage lifecycle** policies for ephemeral uploads (avoid unbounded growth).

## Observability

- [ ] **Logs available** for API, Postgres, Auth, Storage, Realtime, Edge Functions. Plan a retention strategy (export to a log warehouse if you need >7 days).
- [ ] **Metrics**: enable the Reports tab; set up external uptime checks against `GET /rest/v1/` and a key Edge Function.
- [ ] **`pg_stat_statements`** enabled and reviewed periodically.

## Environment hygiene

- [ ] **Separate Supabase projects** for `dev`, `staging`, `production` — *not* just separate schemas.
- [ ] **Migrations are the only path** for schema changes in `production`. Dashboard SQL editor is for read-only debugging.
- [ ] **TypeScript types regenerated** on every schema change (`supabase gen types typescript --linked` or MCP `generate_typescript_types`).
- [ ] **Secrets** rotated on personnel changes.
- [ ] **No Supabase MCP server configured against production**. Branches or dev projects only.

## Cost & quotas

- [ ] Estimate egress (Storage public buckets, Realtime broadcast volume) — both can surprise you.
- [ ] Configure usage alerts in the dashboard.
- [ ] Review Edge Function invocation count and duration — long cold imports cost real time.
