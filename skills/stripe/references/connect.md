# Connect — platforms and marketplaces

Stripe Connect is for businesses that move money to other parties: SaaS platforms charging on behalf of customers, marketplaces paying sellers, or any multi-party flow. For *new* platforms, **always use Accounts v2** (`POST /v2/core/accounts`). The v1 `type: 'standard' | 'express' | 'custom'` API is legacy.

## Mandatory reading before designing a Connect integration

In order:

1. `https://docs.stripe.com/connect/how-connect-works.md` — onboarding, account management, payments, payouts, platform tools.
2. `https://docs.stripe.com/connect/accounts-v2.md` — the current account model.
3. `https://docs.stripe.com/connect/saas-platforms-and-marketplaces.md` — choosing an integration shape.
4. `https://docs.stripe.com/connect/interactive-platform-guide.md` — guided decision tree.
5. `https://docs.stripe.com/connect/charges.md` — how funds move (destination vs direct charges).

Read these *before* writing code. Connect decisions have long-lasting implications for liability, dashboard access, dispute handling, and migration cost.

## Accounts v2 — create a connected account

```ts
const account = await stripe.v2.core.accounts.create({
  contact_email: 'merchant@example.com',
  display_name: 'Acme Bakery',
  identity: { country: 'US', entity_type: 'individual' },
  defaults: {
    responsibilities: {
      losses_collector: 'stripe',           // who pays for fraud/disputes
      fees_collector: 'application',        // platform collects fees from the account, pays Stripe
    },
  },
  dashboard: 'full',                        // 'full' | 'express' | 'none'
  configuration: {
    merchant: {                             // 'merchant' configuration = take payments
      capabilities: { card_payments: { requested: true } },
    },
  },
});
```

The `defaults`, `dashboard`, and `configuration` fields replace the legacy `type` parameter. See `https://docs.stripe.com/connect/accounts-v2/connected-account-configuration.md`.

## Account properties — describe what the account can do

Instead of "Standard / Express / Custom" labels, configure each dimension explicitly. The `controller.*` names are the Accounts v1 equivalents:

| Accounts v2 property | Values | Accounts v1 property | Controls |
|---|---|---|---|
| `defaults.responsibilities.losses_collector` | `application` (platform liable) / `stripe` | `controller.losses.payments` | Negative-balance liability |
| `defaults.responsibilities.fees_collector` | `application` (platform) / `stripe` (from the connected account) | `controller.fees.payer` (`stripe` is `account` in v1) | Who collects payment fees on direct charges |
| `dashboard` | `full` / `express` / `none` | `controller.stripe_dashboard.type` | Dashboard access |
| `defaults.responsibilities.requirements_collector` (read-only; follows from `losses_collector` and `dashboard`) | `application` (platform) / `stripe` | `controller.requirement_collection` | Who collects onboarding info |

Responsibilities can't be changed after the merchant configuration is added. If `losses_collector` is `application`, `fees_collector` must be too; `dashboard: 'express'` requires `application` for both.

Describe accounts to users by these properties, not by legacy type names. "An account where the platform covers losses and collects fees, with Express Dashboard access" is precise; "an Express account" is ambiguous.

## Onboarding

Strongly prefer **Stripe-hosted onboarding** over building a custom flow — custom onboarding requires your platform to collect KYC PII, which has regulatory implications:

```ts
const link = await stripe.v2.core.accountLinks.create({
  account: 'acct_…',
  type: 'account_onboarding',
  refresh_url: `${origin}/connect/refresh`,
  return_url: `${origin}/connect/return`,
});
return Response.redirect(link.url, 303);
```

For embedded onboarding, use **Embedded Components** (drop-in iframes for onboarding, payouts, payments, disputes — all RLS-enforced by Stripe). See `https://docs.stripe.com/connect/embedded-components.md`.

## Charge types — choose one and stick to it

| Type | Charge created on | Funds flow | Liability for fraud / disputes |
|---|---|---|---|
| **Destination charges** | Platform | Platform → connected account via `transfer_data.destination` | Platform |
| **Direct charges** | Connected account | Connected account directly | Connected account (Stripe risk model applies to them) |
| **Separate charges + transfers** | Platform, transferred later | Platform charges then `transfers.create()` | Platform |

**Don't mix types in one integration.** Pick destination charges for most platforms (cleaner accounting and platform-side liability is the common ask). Use direct charges when you want Stripe to model the connected account as the merchant of record and absorb risk on its behalf.

### Destination charge

```ts
const session = await stripe.checkout.sessions.create({
  mode: 'payment',
  line_items: [{ price: 'price_…', quantity: 1 }],
  payment_intent_data: {
    application_fee_amount: 200,            // 2% of $100
    transfer_data: { destination: 'acct_…' },
  },
  success_url: `${origin}/success`,
  cancel_url: `${origin}/cart`,
});
```

### Direct charge

```ts
const session = await stripe.checkout.sessions.create(
  {
    mode: 'payment',
    line_items: [{ price: 'price_…', quantity: 1 }],
    payment_intent_data: {
      application_fee_amount: 200,
    },
    success_url: `${origin}/success`,
    cancel_url: `${origin}/cart`,
  },
  { stripeAccount: 'acct_…' },                // call on behalf of the account
);
```

### `on_behalf_of`

`on_behalf_of: 'acct_…'` controls the **merchant of record** for tax / regulatory purposes without changing who receives the funds. Use only after reading `https://docs.stripe.com/connect/charges.md`.

## Payouts

Stripe automatically pays out the connected account's available balance per their schedule (configurable: daily, weekly, monthly, manual). Inspect via:

```ts
await stripe.payouts.list({}, { stripeAccount: 'acct_…' });
await stripe.balance.retrieve({}, { stripeAccount: 'acct_…' });
```

For platforms managing payouts manually, set the account's `payouts.schedule.interval` to `'manual'` and call `stripe.payouts.create(…)` on demand. See `https://docs.stripe.com/connect/manual-payouts.md`.

## Connect webhooks

Two scopes:

- **Account events** — events on your platform account (e.g. a Checkout Session you created completes).
- **Connected account events** — events on accounts you've created (e.g. an `account.updated` for KYC status changes).

Register a separate endpoint for each, or one endpoint with both scopes. In Workbench → Webhooks: select **Connected accounts** to listen for events from accounts in your platform.

For Accounts v2: use `events_from: '@accounts'` in the event-destination create call, or the Dashboard equivalent.

Common Connect-specific events:

| Event | Meaning |
|---|---|
| `account.updated` | KYC status changed — re-check `requirements.currently_due` |
| `account.application.deauthorized` | OAuth account disconnected |
| `payout.created`, `payout.paid`, `payout.failed` | Payout lifecycle on connected account |
| `transfer.created`, `transfer.reversed` | Money movement between balances |
| `application_fee.created`, `application_fee.refunded` | Your platform fees |
| `capability.updated` | A capability (e.g. `transfers`, `card_payments`) was enabled / disabled |
| `account.external_account.updated` | Bank account / debit card changes |

## Anti-patterns

- **Using `type: 'standard' | 'express' | 'custom'`** for new platforms. Migrate to Accounts v2.
- **Calling accounts by their legacy "type" name** in user-facing descriptions. Describe responsibilities, dashboard access, and capabilities explicitly.
- **Mixing destination and direct charges** in the same product. Pick one.
- **Building custom onboarding** when Stripe-hosted or Embedded Components onboarding would work. Custom onboarding shifts PII-handling burden to you.
- **Using the Charges API** for Connect fund flows. Use PaymentIntents / Checkout Sessions with `transfer_data` or `on_behalf_of`.
- **Recommending Custom or Express by default for liability reasons.** Pre-Accounts-v2, the conventional wisdom was "Standard for safety, Custom for control." With Accounts v2, configure responsibilities explicitly — there's no need to bundle decisions under a legacy label.

## Authoritative references

- `https://docs.stripe.com/connect/how-connect-works.md`
- `https://docs.stripe.com/connect/accounts-v2.md`
- `https://docs.stripe.com/connect/account-capabilities.md`
- `https://docs.stripe.com/connect/charges.md`
- `https://docs.stripe.com/connect/onboarding.md`
- `https://docs.stripe.com/connect/embedded-components.md`
- `https://docs.stripe.com/connect/webhooks.md`
- `https://docs.stripe.com/connect/payouts-connected-accounts.md`
