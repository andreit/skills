# Payments

## Recommended hierarchy (recap)

1. **Payment Links** — share a URL, zero code.
2. **Checkout** — Stripe-hosted or embedded checkout page, backed by Checkout Sessions.
3. **Payment Element** — custom UI, backed by Checkout Sessions with `ui_mode: 'custom'`.
4. **Raw PaymentIntents** — only when the higher tiers can't fit (off-session billing internals, fully bespoke flows).

For details on choosing between them, see `api-selection.md`. This file covers implementation patterns.

## Checkout Sessions — the default

```ts
// node — checkout for a one-time purchase
const session = await stripe.checkout.sessions.create({
  mode: 'payment',
  line_items: [{ price: 'price_…', quantity: 1 }],
  // NEVER include payment_method_types — let dynamic payment methods take effect
  success_url: `${origin}/success?session_id={CHECKOUT_SESSION_ID}`,
  cancel_url: `${origin}/cart`,
  // Optional: collect a customer for future off-session charges
  customer_creation: 'always',
  // Optional: auto-calculate tax
  automatic_tax: { enabled: true },
});
return Response.redirect(session.url!, 303);
```

Subscription:

```ts
const session = await stripe.checkout.sessions.create({
  mode: 'subscription',
  line_items: [{ price: 'price_…', quantity: 1 }],
  success_url: `${origin}/billing?session_id={CHECKOUT_SESSION_ID}`,
  cancel_url: `${origin}/pricing`,
  subscription_data: { trial_period_days: 14 },
  // Don't include payment_method_types here either
});
```

Embedded mode:

```ts
const session = await stripe.checkout.sessions.create({
  ui_mode: 'embedded',
  mode: 'payment',
  line_items: [{ price: 'price_…', quantity: 1 }],
  return_url: `${origin}/return?session_id={CHECKOUT_SESSION_ID}`,
});
// Frontend mounts <EmbeddedCheckoutProvider clientSecret={session.client_secret}>
```

On `checkout.session.completed`, fetch the session with `expand: ['line_items', 'payment_intent']` and fulfill the order. See `webhooks.md`.

## Payment Element with Checkout Sessions (`ui_mode: 'custom'`)

Use this when you need custom UI but want Stripe to handle payment-method selection and conversion optimization:

```ts
// server: create the session
const session = await stripe.checkout.sessions.create({
  ui_mode: 'custom',
  mode: 'payment',
  line_items: [{ price: 'price_…', quantity: 1 }],
  return_url: `${origin}/return`,
});
return Response.json({ clientSecret: session.client_secret });
```

```tsx
// client: mount the Payment Element against the session
import { Elements, PaymentElement, useCheckout } from '@stripe/react-stripe-js';
import { loadStripe } from '@stripe/stripe-js';

const stripePromise = loadStripe(process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY!);

function CheckoutForm({ clientSecret }: { clientSecret: string }) {
  const checkout = useCheckout();
  return (
    <form onSubmit={async e => { e.preventDefault(); await checkout.confirm(); }}>
      <PaymentElement />
      <button>Pay</button>
    </form>
  );
}

export default function Page({ clientSecret }: { clientSecret: string }) {
  return (
    <Elements stripe={stripePromise} options={{ clientSecret }}>
      <CheckoutForm clientSecret={clientSecret} />
    </Elements>
  );
}
```

## Raw PaymentIntents — for advanced cases only

```ts
const intent = await stripe.paymentIntents.create({
  amount: 2000,
  currency: 'usd',
  customer: 'cus_…',           // attach to a customer if you'll charge again
  setup_future_usage: 'off_session',  // save the method for future charges
  // No payment_method_types — automatic_payment_methods is the default on 2023-08-16+
  // On older API versions, pass `automatic_payment_methods: { enabled: true }`
});
```

Pair with the Payment Element on the client, confirming via `stripe.confirmPayment({ elements, clientSecret: intent.client_secret, … })`.

## Saving a payment method — Setup Intents

For collecting a card now and charging later (off-session):

```ts
// server
const setupIntent = await stripe.setupIntents.create({
  customer: 'cus_…',
  usage: 'off_session',
  // No payment_method_types
});
return Response.json({ clientSecret: setupIntent.client_secret });
```

```tsx
// client — Payment Element + confirmSetup
await stripe.confirmSetup({
  elements,
  clientSecret: setupIntent.client_secret,
  confirmParams: { return_url: `${origin}/saved` },
});
```

Later, charge off-session:

```ts
await stripe.paymentIntents.create({
  amount: 2000,
  currency: 'usd',
  customer: 'cus_…',
  payment_method: 'pm_…',     // the saved method
  off_session: true,
  confirm: true,
});
```

## Dynamic payment methods — the non-negotiable

**Never pass `payment_method_types` in any create call.** Omitting it lets Stripe evaluate 100+ signals (currency, locale, amount, device) and surface the optimal mix of methods (cards, wallets, BNPL, bank debits, vouchers).

To customize *which* methods are available:

- **Dashboard:** Settings → Payment methods. Toggle on/off per method.
- **API (`payment_method_configurations`):** create named configurations for different storefronts:

  ```ts
  const config = await stripe.paymentMethodConfigurations.create({
    name: 'EU storefront',
    card: { display_preference: { preference: 'on' } },
    klarna: { display_preference: { preference: 'on' } },
    ideal: { display_preference: { preference: 'on' } },
  });
  // attach to the session
  await stripe.checkout.sessions.create({
    payment_method_configuration: config.id,
    /* … */
  });
  ```

- **Exclude specific methods:** `excluded_payment_method_types: ['paypal']` on the session/intent.

The only valid use of `payment_method_types` is **Terminal** (in-person):

```ts
const intent = await stripe.paymentIntents.create({
  amount: 5000,
  currency: 'usd',
  payment_method_types: ['card_present'],          // required
  // In Canada also add interac:
  // payment_method_types: ['card_present', 'interac_present'],
  capture_method: 'automatic',
});
```

## Confirmation Tokens — rendering Element before creating an Intent

For flows that need to inspect card details *before* creating the Intent (e.g. surcharging), use Confirmation Tokens. Don't call `stripe.createPaymentMethod` or `stripe.createToken`:

```tsx
// client
const { error, confirmationToken } = await stripe.createConfirmationToken({ elements });
// send confirmationToken.id to your server
```

```ts
// server: inspect, then create the Intent
const ct = await stripe.confirmationTokens.retrieve(confirmationTokenId);
const surcharge = computeSurcharge(ct.payment_method_preview);
const intent = await stripe.paymentIntents.create({
  amount: baseAmount + surcharge,
  currency: 'usd',
  confirmation_token: ct.id,
  confirm: true,
});
```

## Deprecated APIs at a glance

| API | Status | Use instead |
|---|---|---|
| Charges API | Never use | Checkout Sessions or PaymentIntents |
| Sources API | Deprecated | Setup Intents |
| Tokens API | Outdated | Setup Intents / Checkout Sessions |
| Card Element | Legacy | Payment Element |
| Payment Element in `card`-only mode | Anti-pattern | Payment Element with dynamic methods |
| `createPaymentMethod` / `createToken` (Stripe.js) | Avoid | Confirmation Tokens |
| `payment_method_types: ['card']` | Avoid | Omit; configure via Dashboard or `payment_method_configurations` |

## PCI considerations

For PCI-compliant merchants that need to send server-side raw PAN data (rare), they must prove PCI compliance to Stripe before getting access to `payment_method_data.card.number`. See `https://docs.stripe.com/payments/payment-methods/types-of-payment-methods.md`.

For migrating an existing card vault from another processor, use Stripe's PAN import process — never write a one-off script: `https://docs.stripe.com/get-started/data-migrations/pan-import.md`.
