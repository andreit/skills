# Supabase Storage

Storage sits on top of S3-compatible object storage with metadata in Postgres (`storage.objects`, `storage.buckets`). RLS on `storage.objects` is how you authorize uploads, downloads, and deletions.

## Buckets

- **Public bucket**: objects are readable by anyone with the URL. Still subject to RLS on writes.
- **Private bucket**: every read goes through a signed URL (`createSignedUrl`) or an authenticated download (`download()` which respects RLS).

Create via the dashboard or SQL:

```sql
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true);
```

## RLS on `storage.objects`

The first path segment is conventionally a user or tenant ID. Policies can pattern-match on `name`:

```sql
-- Users can upload to their own folder: avatars/<uid>/...
create policy "users upload own avatars"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "users read own avatars"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "users update own avatars"
  on storage.objects for update
  to authenticated
  using ( bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text );

create policy "users delete own avatars"
  on storage.objects for delete
  to authenticated
  using ( bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text );
```

For tenant-scoped buckets, use `tenant_id` from the JWT instead of `auth.uid()`.

## Signed URLs

```ts
const { data, error } = await supabase
  .storage
  .from('reports')
  .createSignedUrl(`${userId}/q3.pdf`, 60 * 5) // 5 minutes
```

Keep expiries short — minutes, not hours — unless the URL is for offline consumption.

## Image transformations

Supabase Storage supports on-the-fly image transformations (resize, format, quality) on Pro plan+:

```ts
supabase.storage.from('avatars').getPublicUrl('user/me.png', {
  transform: { width: 200, height: 200, resize: 'cover', quality: 80, format: 'webp' },
})
```

## Resumable uploads (TUS)

For large files use `uploadToSignedUrl` or the TUS-based resumable client (`@supabase/storage-js` exposes it; or call the TUS endpoint directly). Set `upsert: false` unless you genuinely want to overwrite.

## Pitfalls

- Forgetting bucket-level visibility vs RLS — a "public" bucket still needs RLS for writes.
- Granting `for all` policies without `with check` on insert/update. Be explicit per command.
- Storing original-resolution media without lifecycle rules. Use the dashboard's lifecycle / object expiry features (when available) or a `pg_cron` job to GC stale objects.
