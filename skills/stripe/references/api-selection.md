# API selection — picking the right Stripe surface

The most common architectural mistake is reaching for the wrong API. Stripe has multiple integration surfaces and APIs, layered from "no-code" to "fully custom". **Default to the highest-level surface that fits the requirement.** Each level you skip means more code to maintain and more compliance surface area.

## Integration-surface decision tree

```
                              ┌── No-code / share a link ──→ Payment Links
                              │
   "I need to take payments"  ├── Web app, want hosted UI ─→ Checkout (hosted or embedded)
                              │
                              ├── Custom UI but server-driven flow ─→ Payment Element + Checkout Sessions
                              │     (use `ui_mode: 'custom'` for embedded Elements)
                              │
                              └── Fully bespoke / off-session / SaaS billing internals ─→ PaymentIntents
                                    (advise this only when the higher tiers can't fit)
```

| Need | Surface | API |
|---|---|---|
| One-off invoice, share a URL | Payment Links | Payment Links API |
| Online checkout, no Connect | Checkout (hosted) | Checkout Sessions |
| Checkout embedded in your site | Checkout (embedded) | Checkout Sessions |
| Custom checkout UI, Stripe-managed payment methods | Payment Element backed by Checkout Sessions | Checkout Sessions (`ui_mode: 'custom'`) |
| Custom UI, off-session charging, advanced flows | Payment Element backed by PaymentIntent | PaymentIntents |
| Save a card without taking payment | Payment Element | Setup Intents |
| Subscriptions / recurring | Checkout (subscription mode) or Customer Portal | Billing API + Checkout Sessions |
| Multi-party marketplace | Any of the above | + Connect Accounts v2 |
| In-person card present | Stripe Terminal | PaymentIntents with `payment_method_types: ['card_present']` |
| Mobile native | Mobile Payment Sheet / Payment Element | PaymentIntents or SetupIntents |

## API selection rules

### Always
- **Checkout Sessions** for any web checkout, including when using Payment Element. The Checkout Sessions API now supports Elements via `ui_mode: 'custom'`, removing the historical reason to drop down to raw PaymentIntents.
- **Setup Intents** to save a payment method for later. Never use Sources or Tokens for this.
- **Confirmation Tokens** if rendering the Payment Element before creating an Intent (e.g. for surcharging). Don't call `createPaymentMethod` / `createToken` from Stripe.js.
- **Billing APIs (Subscriptions + Prices + Invoices)** for any recurring revenue model. Don't roll your own renewal loop on PaymentIntents.
- **Accounts v2** (`POST /v2/core/accounts`) for any new Connect platform.

### Never
- **Charges API** for new code. Migrate to Checkout Sessions or PaymentIntents.
- **Sources API** for saving cards. Use Setup Intents.
- **Tokens API** for new card capture. Use Payment Element + Intents.
- **Card Element** for new integrations. Migrate to Payment Element.
- **Payment Element in card-only mode**. The whole point is dynamic methods — use it as designed.
- **`type: 'standard' | 'express' | 'custom'`** when creating Connect accounts. Use Accounts v2 with `defaults.responsibilities` and `dashboard`.
- **`payment_method_types`** in any create call. The only exception is Terminal (in-person), which requires `['card_present']` (and `['card_present', 'interac_present']` in Canada).
- **`plan` object** in the Billing API. Use `Price` instead.

### "It depends"
- **Payment Element vs Checkout** — Payment Element when you need custom UI inline; Checkout for everything else. Always back the Payment Element with a Checkout Session (`ui_mode: 'custom'`) unless you genuinely need a raw PaymentIntent.
- **Direct vs destination charges (Connect)** — destination charges when the platform absorbs negative-balance risk; direct charges when Stripe absorbs it. Don't mix the two within an integration.
- **Customer Portal vs your own subscription UI** — start with the Portal. Build custom only when the Portal can't express your pricing model.

## Adjacent products

Bring these in only when they map to a real requirement, not as a default:

- **Stripe Tax** — automated sales tax / VAT / GST calculation on PaymentIntents, Invoices, Subscriptions, and Checkout Sessions. Add `automatic_tax[enabled]=true` and a customer address.
- **Stripe Radar** — fraud rules and risk scoring. Default-on for all Stripe accounts; surfaces in Workbench. Configure custom rules in the Dashboard.
- **Stripe Identity** — KYC / document verification. Separate API; integrates with Connect onboarding.
- **Stripe Issuing** — issue physical or virtual cards. Pairs with Treasury for embedded banking.
- **Stripe Treasury** — embedded financial accounts (banking-as-a-service). US-only; requires a Connect platform.
- **Stripe Climate** — direct a percentage of revenue to carbon removal. One toggle on Checkout / Payment Links.
- **Stripe Atlas** — incorporate a US company. Out-of-band of payment flows.

## Migration paths

| From | To | Guide |
|---|---|---|
| Charges API | Checkout Sessions / PaymentIntents | `https://docs.stripe.com/payments/payment-intents/migration/charges.md` |
| Sources API | Setup Intents | `https://docs.stripe.com/api/setup_intents.md` |
| Card Element | Payment Element | `https://docs.stripe.com/payments/payment-element/migration.md` |
| `createPaymentMethod` / `createToken` | Confirmation Tokens | `https://docs.stripe.com/payments/finalize-payments-on-the-server.md` |
| Payment Intent + Elements | Checkout Sessions + Payment Element (`ui_mode: 'custom'`) | `https://docs.stripe.com/payments/payment-element/migration-ewcs.md` |
| Connect v1 `type` accounts | Accounts v2 (`defaults.responsibilities`, `dashboard`) | `https://docs.stripe.com/connect/accounts-v2.md` |
| `plan` object | `Price` object | `https://docs.stripe.com/billing/migration/migrating-prices.md` |

## Authoritative references

When the question doesn't fit cleanly:

- `https://docs.stripe.com/payments/payment-methods/integration-options.md` — start here for any new integration.
- `https://docs.stripe.com/payments-api/tour.md` — overview of the API surface and how objects relate.
- `https://docs.stripe.com/get-started/checklist/go-live.md` — pre-launch checklist.
- `https://docs.stripe.com/.well-known/skills/stripe-best-practices/SKILL.md` — Stripe's own best-practices skill, updated frequently.
