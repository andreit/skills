# Webhooks

Webhooks are how Stripe tells you that something asynchronous happened: a payment succeeded, a subscription renewed, a dispute opened, an account's KYC status changed. They're the heartbeat of any non-trivial Stripe integration.

## The five rules

1. **Always verify the `Stripe-Signature` header** using the endpoint's signing secret. Without verification, anyone with your endpoint URL can forge events.
2. **Use the raw request body** (a Buffer / bytes / string, not a parsed JSON object). Any middleware that mutates the body (a JSON parser, a charset normalizer, a Lambda wrapper) breaks signature verification.
3. **Return `2xx` fast** (under a few seconds). Do real work after acknowledging, ideally on a queue.
4. **Be idempotent.** Stripe retries on failure for up to 3 days. Identify duplicates by `event.id`.
5. **Don't depend on event order.** A `customer.subscription.created` may arrive before, after, or alongside `invoice.created` and `invoice.paid`. Re-fetch related objects when you need authoritative state.

## Endpoint setup

### Node.js (Express) — snapshot events

```ts
import express from 'express';
import Stripe from 'stripe';

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!);
const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET!;

const app = express();

// CRUCIAL: use express.raw — NOT express.json — on this route
app.post(
  '/webhook',
  express.raw({ type: 'application/json' }),
  async (req, res) => {
    const sig = req.headers['stripe-signature']!;
    let event: Stripe.Event;
    try {
      event = stripe.webhooks.constructEvent(req.body, sig, webhookSecret);
    } catch (err: any) {
      return res.status(400).send(`Webhook signature failed: ${err.message}`);
    }

    // Acknowledge first; defer work
    res.status(200).send();

    // Then process (ideally enqueue)
    await handleEvent(event);
  },
);
```

### Next.js App Router

```ts
// app/api/stripe-webhook/route.ts
import { headers } from 'next/headers';
import Stripe from 'stripe';

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!);
const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET!;

export async function POST(req: Request) {
  const body = await req.text();                          // raw text — NOT req.json()
  const sig = (await headers()).get('stripe-signature')!;

  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(body, sig, webhookSecret);
  } catch (err: any) {
    return new Response(`Webhook Error: ${err.message}`, { status: 400 });
  }

  // Enqueue heavy work; respond fast
  await enqueueProcessing(event);

  return new Response(null, { status: 200 });
}

// Mark the route as runtime: 'nodejs' if you need Node-only APIs
export const runtime = 'nodejs';
```

### Supabase Edge Function (Deno) — public webhook

```ts
import Stripe from 'npm:stripe@17';

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY')!);
const webhookSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET')!;

Deno.serve(async (req) => {
  const sig = req.headers.get('stripe-signature');
  if (!sig) return new Response('missing signature', { status: 400 });
  const body = await req.text();
  let event;
  try {
    event = await stripe.webhooks.constructEventAsync(body, sig, webhookSecret);
  } catch (e) {
    return new Response(`invalid signature: ${e.message}`, { status: 400 });
  }

  switch (event.type) {
    case 'checkout.session.completed': /* … */ break;
    case 'customer.subscription.updated': /* … */ break;
  }
  return new Response('ok');
});
```

Deploy with `supabase functions deploy stripe-webhook --no-verify-jwt` (Stripe authenticates via signature, not JWT).

### Python (Flask)

```py
from flask import Flask, request
import stripe, os

stripe.api_key = os.environ['STRIPE_SECRET_KEY']
secret = os.environ['STRIPE_WEBHOOK_SECRET']
app = Flask(__name__)

@app.post('/webhook')
def webhook():
    payload = request.data                                   # raw bytes
    sig = request.headers.get('Stripe-Signature')
    try:
        event = stripe.Webhook.construct_event(payload, sig, secret)
    except (ValueError, stripe.SignatureVerificationError):
        return '', 400

    # ack first
    enqueue(event)
    return '', 200
```

### Go

```go
payload, _ := io.ReadAll(r.Body)
event, err := webhook.ConstructEvent(payload, r.Header.Get("Stripe-Signature"), webhookSecret)
if err != nil {
    http.Error(w, err.Error(), http.StatusBadRequest)
    return
}
go process(event)
w.WriteHeader(http.StatusOK)
```

## Idempotency

```ts
async function handleEvent(event: Stripe.Event) {
  // Check whether we've already processed this event.id
  if (await alreadyProcessed(event.id)) return;
  await processOnce(event);
  await markProcessed(event.id);
}
```

`alreadyProcessed` / `markProcessed` is a simple `events_processed(event_id PRIMARY KEY, processed_at TIMESTAMPTZ)` table. Wrap in a transaction or use `INSERT … ON CONFLICT DO NOTHING` to avoid races.

Stripe also occasionally generates two separate `Event` objects for the same underlying state change. Disambiguate with `(event.type, event.data.object.id)`.

## Event ordering — don't depend on it

Stripe may deliver `invoice.paid` before `customer.subscription.created`. Either:

- **Re-fetch the related object** with the latest state when handling each event (`stripe.subscriptions.retrieve(invoice.subscription)`).
- **Make handlers idempotent over arrival order** (process the event whenever it arrives; rely on the API for ground truth).

## Retries

Stripe retries failed deliveries exponentially for up to 3 days in live mode (3 hours in test mode). View pending retries in Workbench → the endpoint → **Event deliveries**.

To stop further retries on an event you've decided to skip, [use the API to mark events as processed](https://docs.stripe.com/webhooks/process-undelivered-events.md) — or simply return `2xx` from the handler.

Manually resend an event:

```sh
stripe events resend evt_… --webhook-endpoint=we_…
```

## Local testing

Use the Stripe CLI to forward webhooks to your local handler — see `cli.md`:

```sh
stripe listen --forward-to localhost:4242/webhook
# prints whsec_… — use it as STRIPE_WEBHOOK_SECRET for local runs

stripe trigger checkout.session.completed
stripe trigger invoice.payment_failed
```

## Choosing events

Only subscribe to the events you handle. Listening to "all events" creates noise and load. Pick from this baseline depending on your integration:

| Integration | Subscribe to |
|---|---|
| One-time Checkout | `checkout.session.completed`, `checkout.session.async_payment_succeeded`, `checkout.session.async_payment_failed` |
| Subscriptions | `customer.subscription.{created,updated,deleted}`, `invoice.{paid,payment_failed,payment_action_required}` |
| Customer Portal in use | + `customer.subscription.trial_will_end` |
| Saving payment methods | `setup_intent.{succeeded,setup_failed}`, `payment_method.attached` |
| Disputes | `charge.dispute.{created,updated,closed,funds_withdrawn,funds_reinstated}` |
| Connect platform | + `account.updated`, `account.application.deauthorized`, `capability.updated`, `payout.{paid,failed}` |

## Snapshot vs thin events

Two event payload styles:

- **Snapshot events** — the legacy default. `event.data.object` is a full snapshot of the resource at event-creation time.
- **Thin events** (`v1.*` and `v2.*`) — lighter payloads. Use `event.fetchRelatedObject()` / `client.v2.core.events.retrieve(thinEvent.id)` to get the full resource.

Configure per event-destination. For new endpoints listening to v2 resources (Billing meter events, etc.), use thin. For traditional v1 endpoints, snapshot is fine. See `https://docs.stripe.com/event-destinations.md`.

## Security checklist

- **Verify signature** with the official SDK.
- **Raw body** — never `req.json()` before verifying.
- **HTTPS** in production (Stripe rejects HTTP webhook URLs in live mode).
- **IP allowlist** Stripe's IPs (`https://docs.stripe.com/ips.md`) on your firewall for defense in depth.
- **Rotate signing secrets periodically.** Workbench → endpoint → ⋯ → Roll secret. You can stage two active secrets during rotation.
- **Exempt webhook routes from CSRF** middleware (Rails `protect_from_forgery except: :webhook`, Django `@csrf_exempt`).
- **Don't trust event.data values uncritically** if they came from user input — re-fetch the resource with `stripe.<resource>.retrieve(id)` for authoritative state when it matters.

## Common pitfalls

- **`SignatureVerificationError`** — almost always the framework parsed the body before your handler ran. Audit middleware order; use the raw-body path documented above.
- **Webhook works locally, fails in production** — usually the live-mode endpoint has a different signing secret. Verify `STRIPE_WEBHOOK_SECRET` is the *live* `whsec_…` value.
- **Duplicate processing** — you forgot idempotency. Add the `events_processed` table.
- **Race between webhook and redirect** — on Checkout success, the user may land on `/success` before the `checkout.session.completed` webhook fires. **Don't** rely on the redirect to provision access; provision in the webhook handler.
- **"Webhook returned 200 but nothing happened"** — you returned 200 before awaiting the work, the request was killed, and a synchronous handler dropped on the floor. Use a real queue (Redis, SQS, pgmq).

## Authoritative references

- `https://docs.stripe.com/webhooks.md`
- `https://docs.stripe.com/webhooks/signature.md`
- `https://docs.stripe.com/webhooks/quickstart.md`
- `https://docs.stripe.com/api/events/types.md`
- `https://docs.stripe.com/event-destinations.md`
- `https://docs.stripe.com/ips.md`
