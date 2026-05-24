# Row Level Security (RLS)

RLS is **the** authorization mechanism on Supabase. Every table in `public` (or any API-exposed schema) must have RLS enabled and explicit policies. The dashboard warns loudly when a public table has RLS off — never silence the warning.

## Mental model

When a client calls `supabase.from('posts').select(…)` with the anon key:
1. PostgREST authenticates as the `authenticated` role (if a JWT is present) or `anon` (if not).
2. Postgres evaluates the SELECT against any policy with `for select` on `posts`.
3. Only rows where the policy's `USING` expression returns `true` are returned.

The `service_role` bypasses RLS entirely. Keep it server-side.

## Enabling RLS

```sql
alter table public.posts enable row level security;
-- After enabling, NO policies exist, so NO rows are visible. Add policies next.
```

For tables that should be readable by everyone (anon + authenticated):

```sql
create policy "posts are public"
  on public.posts for select
  to anon, authenticated
  using (true);
```

## Per-operation policies

Postgres evaluates policies per command: `SELECT`, `INSERT`, `UPDATE`, `DELETE`. `USING` is checked for reads and the "before" of updates/deletes; `WITH CHECK` is checked on inserts and the "after" of updates.

```sql
-- Owner can read their own posts
create policy "owners read own posts"
  on public.posts for select
  to authenticated
  using (author_id = (select auth.uid()));

-- Owner can insert posts where they are the author
create policy "owners insert own posts"
  on public.posts for insert
  to authenticated
  with check (author_id = (select auth.uid()));

-- Owner can update only their posts, and cannot reassign author
create policy "owners update own posts"
  on public.posts for update
  to authenticated
  using (author_id = (select auth.uid()))
  with check (author_id = (select auth.uid()));

create policy "owners delete own posts"
  on public.posts for delete
  to authenticated
  using (author_id = (select auth.uid()));
```

The `(select auth.uid())` pattern (wrapped in `select`) lets Postgres cache the function result for the whole statement — it's noticeably faster than calling `auth.uid()` raw on large scans.

## Common templates

### Owner-only (single user)

```sql
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()))
```

### Team / organization membership

Assumes a `memberships(user_id, org_id, role)` table.

```sql
create policy "members read org rows"
  on public.documents for select
  to authenticated
  using (
    exists (
      select 1 from public.memberships m
      where m.user_id = (select auth.uid())
        and m.org_id  = documents.org_id
    )
  );
```

Better: put `org_id` (or array of org_ids) into the JWT via a custom access token hook, then policies become a JWT comparison with no join.

```sql
using (org_id = ((select auth.jwt()) ->> 'org_id')::uuid)
```

### Soft-delete

```sql
using (deleted_at is null and author_id = (select auth.uid()))
```

### Public read, owner write

```sql
create policy "public read" on public.posts
  for select to anon, authenticated using (true);

create policy "owner write" on public.posts
  for insert to authenticated with check (author_id = (select auth.uid()));

create policy "owner update" on public.posts
  for update to authenticated
  using (author_id = (select auth.uid()))
  with check (author_id = (select auth.uid()));
```

### Role-based (admins bypass)

```sql
using (
  (select auth.jwt()) ->> 'role' = 'admin'
  or author_id = (select auth.uid())
)
```

## Pitfalls

- **Forgetting `with check`.** A policy with only `using` on UPDATE allows users to update rows they can see *into* states they shouldn't be allowed to write. Always pair `using` + `with check` on UPDATE.
- **`anon` vs `authenticated`.** Be explicit about `to anon, authenticated`. Omitting it makes the policy apply to all roles, which is rarely what you want.
- **Recursive policies.** A policy that queries the same table can cause infinite recursion. Use `security definer` helper functions in a non-exposed schema when you need to query the same table from a policy.
- **`auth.uid()` on JOINed tables.** The function reads from the current JWT — it works the same inside any policy. But check what role the query runs as if you're nesting `security definer` functions.
- **Service role in Edge Functions.** If you use the service role client, you bypass RLS. Re-validate the user's JWT and authorize manually before touching data.

## Verifying policies

- List policies on a table: `select * from pg_policies where schemaname = 'public' and tablename = 'posts';`
- Simulate a user: in `execute_sql`, run `set local role authenticated; set local request.jwt.claims = '{"sub":"<uuid>","role":"authenticated"}'; select … ;`
- After any change, run the MCP `get_advisors` tool with `type: "security"`. Resolve **every** error.
