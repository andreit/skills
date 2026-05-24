# Supabase Realtime

Three primitives, distinct use cases:

| Primitive | Source of truth | Use for |
|---|---|---|
| **Postgres Changes** | Row INSERT/UPDATE/DELETE on a replicated table | Syncing UI to data the user already has access to |
| **Broadcast** | Ephemeral pub/sub messages | Cursors, typing indicators, multiplayer state |
| **Presence** | Membership of a channel | "Who's online", live participant lists |

## Postgres Changes

Enable a publication for the table (the dashboard does this when you toggle "Replication"):

```sql
-- Once per project (Supabase creates 'supabase_realtime' by default)
alter publication supabase_realtime add table public.messages;
```

Subscribe from the client:

```ts
const channel = supabase
  .channel('messages-room-42')
  .on('postgres_changes',
      { event: '*', schema: 'public', table: 'messages', filter: 'room_id=eq.42' },
      payload => console.log(payload))
  .subscribe()
```

**Authorization**: Postgres Changes respect RLS — the user only receives changes for rows they could `SELECT`. Pair the filter (`room_id=eq.42`) with an RLS policy that scopes by membership.

Keep filters narrow. A single client subscribing to "every change on `messages`" without a filter is a load anti-pattern; use a room-scoped filter and a small fan-out.

## Broadcast

```ts
const channel = supabase.channel('room-42', { config: { broadcast: { self: true } } })
channel.on('broadcast', { event: 'cursor' }, ({ payload }) => render(payload))
await channel.subscribe()
channel.send({ type: 'broadcast', event: 'cursor', payload: { x, y } })
```

For sensitive channels, enable [Realtime Authorization](https://supabase.com/docs/guides/realtime/authorization) so RLS policies on `realtime.messages` gate who can join and send.

## Presence

```ts
const channel = supabase.channel('room-42')
channel.on('presence', { event: 'sync' }, () => render(channel.presenceState()))
await channel.subscribe(async (status) => {
  if (status === 'SUBSCRIBED') await channel.track({ user_id, name })
})
```

Presence state syncs to every member of the channel; keep payloads small.

## Pitfalls

- Subscribing to Postgres Changes on a table without enabling it on the publication — you'll get nothing and no error.
- Forgetting to `unsubscribe()` / `removeChannel()` on unmount; leaks burn connection quota.
- Putting business logic in the client based on Realtime events without re-validating server-side. Realtime is a *signal*, not the source of authorization.
