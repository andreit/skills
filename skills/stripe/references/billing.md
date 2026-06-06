# Billing — subscriptions, invoicing, usage-based

Stripe Billing automates recurring revenue: subscriptions, prorations, dunning, invoicing, tax, and a self-service portal. **Don't roll your own renewal loop on raw PaymentIntents** — Billing handles all the edge cases (dunning, SCA reauthentication, proration math, trial conversions, retries).

## Data model

- **Product** — a thing you sell (e.g. "Pro plan").
- **Price** — a pricing point for a product (e.g. $20/mo, $200/yr, $0.01/api-call). **Use `Price`, not the deprecated `plan` object.**
- **Customer** — the entity being billed.
- **Subscription** — the link between a Customer and one or more Prices.
- **Invoice** — generated each billing cycle, paid (or attempted) automatically.

```ts
// create products + prices once (or via Dashboard, or via Stripe Terraform)
const product = await stripe.products.create({ name: 'Pro plan' });
const monthly = await stripe.prices.create({
  product: product.id,
  unit_amount: 2000,
  currency: 'usd',
  recurring: { interval: 'month' },
});
const yearly  = await stripe.prices.create({
  product: product.id,
  unit_amount: 20000,
  currency: 'usd',
  recurring: { interval: 'year' },
});
```

## Subscription checkout

Pair Billing with Checkout Sessions for the frontend — never build a custom subscription form unless you have a strong reason:

```ts
const session = await stripe.checkout.sessions.create({
  mode: 'subscription',
  line_items: [{ price: 'price_…', quantity: 1 }],
  // NO payment_method_types
  subscription_data: {
    trial_period_days: 14,
    metadata: { plan: 'pro' },
  },
  success_url: `${origin}/billing?session_id={CHECKOUT_SESSION_ID}`,
  cancel_url: `${origin}/pricing`,
  automatic_tax: { enabled: true },                // enable Stripe Tax
  customer_update: { address: 'auto', name: 'auto' },
});
```

On `checkout.session.completed`, the session's `subscription` field has the new Subscription ID. Persist it against the user / org.

## Customer Portal — let users self-serve

```ts
// server route the user clicks to manage billing
const portal = await stripe.billingPortal.sessions.create({
  customer: 'cus_…',
  return_url: `${origin}/account`,
});
return Response.redirect(portal.url, 303);
```

Configure the Portal (Dashboard → Settings → Billing → Customer Portal): which plans are switchable, whether cancellation requires confirmation, whether refunds are issued on cancel, which invoices are visible. Re-use this instead of building upgrade / downgrade / cancel UI yourself.

## Usage-based / metered billing

For per-event billing (API calls, tokens, GB-hours):

1. Create a Price with `recurring.usage_type: 'metered'` and a `billing_meter`.
2. Send usage events as they happen:

   ```ts
   await stripe.billing.meterEvents.create({
     event_name: 'api_calls',
     payload: {
       value: '1',
       stripe_customer_id: 'cus_…',
     },
   });
   ```

3. Stripe aggregates and invoices on the cycle. See `https://docs.stripe.com/billing/subscriptions/usage-based.md`.

For **graduated** or **tiered** pricing (price changes with volume), set `tiers_mode` on the Price.

## Entitlements

Stripe Entitlements API surfaces "what features can this customer access?" derived from their active subscriptions:

```ts
const features = await stripe.entitlements.activeEntitlements.list({
  customer: 'cus_…',
});
// → list of feature lookup keys: ['priority_support', 'sso', …]
```

Map Stripe entitlements to in-app feature flags rather than checking Subscription state directly. See `https://docs.stripe.com/billing/entitlements.md`.

## Subscription lifecycle

Key events to subscribe to via webhooks:

| Event | When | What to do |
|---|---|---|
| `customer.subscription.created` | New subscription | Provision access |
| `customer.subscription.updated` | Plan change, status change | Sync entitlements |
| `customer.subscription.deleted` | Cancellation took effect | Revoke access |
| `invoice.paid` | Cycle paid successfully | Grant access for the period |
| `invoice.payment_failed` | Charge failed | Trigger your dunning email *in addition to* Stripe's retries |
| `invoice.payment_action_required` | SCA reauthentication needed | Surface a "fix payment" CTA |
| `customer.subscription.trial_will_end` | Trial ends in 3 days | Optional reminder email |

**Treat `customer.subscription.deleted` as authoritative**, not as a signal to re-charge. Stripe's retry logic + dunning settings already handle failed payments.

## Tax

For any new integration with international or US sales-tax exposure, enable **Stripe Tax**:

- Dashboard → Tax → Registrations: register in jurisdictions where you have nexus.
- Pass `automatic_tax: { enabled: true }` on Checkout Sessions, Invoices, Subscriptions, and PaymentIntents.
- Always collect a customer address (`customer_update: { address: 'auto' }` on Checkout) — tax calc requires it.

Stripe Tax handles VAT validation (`tax_id_collection: { enabled: true }`), reverse-charge logic, and filing prep. Don't build tax tables yourself.

## Coupons + Promotion Codes

- **Coupons** — the underlying discount object (`percent_off`, `amount_off`, optional `duration`).
- **Promotion Codes** — customer-facing redeemable codes tied to a Coupon.

Enable on Checkout with `allow_promotion_codes: true`:

```ts
await stripe.checkout.sessions.create({
  mode: 'subscription',
  line_items: [{ price: 'price_…', quantity: 1 }],
  allow_promotion_codes: true,
  // …
});
```

For application-controlled discounts, pass `discounts: [{ coupon: 'COUPON_ID' }]`.

## Migration: from `plan` to `Price`

If you see legacy code using `subscription.create({ items: [{ plan: '…' }] })`, that's the deprecated `Plan` object. Migrate to `Price`:

- Plans created in the Dashboard already have a corresponding Price with the same ID.
- Replace `plan` in API calls with `price`.
- See `https://docs.stripe.com/billing/migration/migrating-prices.md`.

## Anti-patterns

- **Custom renewal loops on PaymentIntents.** Stripe handles dunning, SCA, retries, partial refunds, and proration. You will get them wrong.
- **Hardcoding `payment_method_types`** on subscription Checkout Sessions or invoices. Same rule as one-time payments — let dynamic methods take effect.
- **Building UI for cancellations / upgrades** when the Customer Portal can express your model.
- **Treating `subscription.status === 'active'` as the entitlement check.** Use the Entitlements API or join via Prices.
- **Computing tax in application code.** Use Stripe Tax — VAT rules change quarterly and reverse-charge logic is genuinely complex.
- **Ignoring `invoice.payment_action_required`.** SCA-region customers will silently stop being billed without a "fix payment" CTA.

## Authoritative references

- `https://docs.stripe.com/billing/subscriptions/design-an-integration.md` — configuration options.
- `https://docs.stripe.com/billing/subscriptions/use-cases.md` — pricing model patterns (per-seat, tiered, usage, hybrid).
- `https://docs.stripe.com/saas.md` — full SaaS integration guide.
- `https://docs.stripe.com/billing/revenue-recovery.md` — dunning and retry tuning.
- `https://docs.stripe.com/billing/entitlements.md` — entitlements API.
- `https://docs.stripe.com/billing/migration/migrating-prices.md` — Plan → Price migration.
