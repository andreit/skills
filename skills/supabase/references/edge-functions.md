# Edge Functions

Supabase Edge Functions run on Deno (globally distributed). Use them for: third-party webhooks, work needing the service role, CPU/IO bound tasks you don't want in Postgres, scheduled jobs (via Cron), and anything that must not run in the browser.

## Project layout

```
supabase/functions/
  _shared/cors.ts
  stripe-webhook/index.ts
  send-email/index.ts
```

`_shared/` is for code reused across functions (CORS headers, Supabase client factory). Each function is its own folder with an `index.ts` exporting a fetch handler.

## Minimal function

```ts
// supabase/functions/hello/index.ts
import { createClient } from 'jsr:@supabase/supabase-js@2'

Deno.serve(async (req) => {
  // Forward the caller's JWT so RLS runs as the user
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } } }
  )
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) return new Response('Unauthorized', { status: 401 })

  return Response.json({ hello: user.email })
})
```

For privileged operations, use the service role client — but only **after** validating the user:

```ts
const admin = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  { auth: { persistSession: false } }
)
```

## Secrets

```sh
supabase secrets set STRIPE_SECRET_KEY=sk_live_… STRIPE_WEBHOOK_SECRET=whsec_…
supabase secrets list
```

`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL` are auto-injected.

## CORS

For functions called from a browser:

```ts
// _shared/cors.ts
export const cors = {
  'Access-Control-Allow-Origin': '*',            // tighten to your domain in prod
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
}

// inside the handler
if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
```

Return `cors` on every response. Browser functions without proper preflight handling will fail silently.

## JWT verification toggle

`supabase functions deploy <name>` enforces JWT verification by default. For public webhooks (Stripe, Resend, GitHub) that authenticate via signature instead, disable it:

```sh
supabase functions deploy stripe-webhook --no-verify-jwt
```

Then verify the webhook signature **first** in the handler before doing anything else.

## Stripe webhook pattern

```ts
import Stripe from 'npm:stripe@17'
import { createClient } from 'jsr:@supabase/supabase-js@2'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY')!)
const admin = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  { auth: { persistSession: false } }
)

Deno.serve(async (req) => {
  const sig = req.headers.get('stripe-signature')
  if (!sig) return new Response('missing signature', { status: 400 })
  const body = await req.text()
  let event
  try {
    event = await stripe.webhooks.constructEventAsync(
      body, sig, Deno.env.get('STRIPE_WEBHOOK_SECRET')!
    )
  } catch (e) {
    return new Response(`invalid signature: ${e.message}`, { status: 400 })
  }

  switch (event.type) {
    case 'checkout.session.completed': /* upsert subscription */ break
    case 'customer.subscription.updated': /* … */ break
  }
  return new Response('ok')
})
```

## Scheduled functions

Schedule via `pg_cron` calling the function over HTTPS:

```sql
select cron.schedule(
  'nightly-report', '0 2 * * *',
  $$ select net.http_post(
       url := 'https://<ref>.functions.supabase.co/nightly-report',
       headers := jsonb_build_object('Authorization', 'Bearer ' || current_setting('app.cron_secret'))
     ) $$
);
```

Set `app.cron_secret` via `alter database … set app.cron_secret = '…';` and verify it in the function.

## Local dev

```sh
supabase functions serve hello --env-file ./supabase/.env.local
curl -i http://localhost:54321/functions/v1/hello \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY"
```

## Deploy

```sh
supabase functions deploy hello                 # JWT verified
supabase functions deploy stripe-webhook --no-verify-jwt
```

Or via the MCP `deploy_edge_function` tool when iterating with an agent.

## Pitfalls

- Mixing `SUPABASE_ANON_KEY` (forwards JWT, RLS applies) with `SUPABASE_SERVICE_ROLE_KEY` (bypasses RLS) — pick the right one per request path.
- Treating `OPTIONS` as a normal request — preflights have no body and must return 2xx with CORS headers.
- Forgetting `await` on Deno I/O — Edge Functions terminate after the response is sent; un-awaited work is dropped.
- Cold-start sensitive dependencies — keep imports lean; prefer `jsr:` and standard library over heavy npm.
