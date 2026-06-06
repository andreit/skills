# Testing

Stripe's test mode (now branded **sandboxes**) lets you simulate every payment flow without moving real money. Combined with the Stripe CLI's `trigger` and `listen` commands, you can fully exercise webhook handlers and edge cases locally.

## Sandbox setup

- Sandboxes replace the old "test mode" toggle. Access via the Dashboard's account picker → **Sandboxes**.
- Each sandbox has its own test API keys (`sk_test_…`, `rk_test_…`, `pk_test_…`) and webhook secrets.
- Sandboxes don't share data with each other or with live mode. You can create multiple for QA, staging, and feature branches.
- **Never use real card numbers in a sandbox.** Stripe's Services Agreement prohibits it — use the test cards documented below.

Test mode rate limits are tighter than live mode. Don't load-test in a sandbox — use the dedicated load-testing flow (`https://docs.stripe.com/rate-limits.md#load-testing`).

## Test cards — the two flavors

### For interactive testing (paste into a form)

| Brand | Number | CVC | Exp |
|---|---|---|---|
| Visa | `4242 4242 4242 4242` | any 3 digits | any future date |
| Visa (debit) | `4000 0566 5566 5556` | any 3 | any future |
| Mastercard | `5555 5555 5555 4444` | any 3 | any future |
| Mastercard (debit) | `5200 8282 8282 8210` | any 3 | any future |
| Amex | `3782 822463 10005` | any 4 | any future |
| Discover | `6011 1111 1111 1117` | any 3 | any future |

### For code (use `PaymentMethod` IDs, not raw PANs)

| Brand | PaymentMethod |
|---|---|
| Visa | `pm_card_visa` |
| Visa (debit) | `pm_card_visa_debit` |
| Mastercard | `pm_card_mastercard` |
| Mastercard (debit) | `pm_card_mastercard_debit` |
| Amex | `pm_card_amex` |
| Discover | `pm_card_discover` |
| JCB | `pm_card_jcb` |
| UnionPay | `pm_card_unionpay` |

```ts
// In test code, use a PaymentMethod ID, NOT a raw PAN
await stripe.paymentIntents.create({
  amount: 500,
  currency: 'usd',
  payment_method: 'pm_card_visa',
  confirm: true,
  // automatic_payment_methods will not apply when payment_method is supplied
});
```

Raw PANs in code work but **may make your code fail PCI compliance review when you go live**. Use `pm_card_*` IDs in code.

### Country-specific test cards

For testing localization (currency, 3DS requirements):

| Country | PaymentMethod | Card number |
|---|---|---|
| US | `pm_card_us` | `4242 4242 4242 4242` |
| UK | `pm_card_gb` | `4000 0082 6000 0000` |
| France | `pm_card_fr` | `4000 0025 0000 0003` |
| Germany | `pm_card_de` | `4000 0027 6000 0016` |
| Japan | `pm_card_jp` | `4000 0039 2000 0003` |
| India | `pm_card_in` | `4000 0035 6000 0008` |
| Brazil | `pm_card_br` | `4000 0007 6000 0002` |
| Australia | `pm_card_au` | `4000 0003 6000 0006` |

Full list at `https://docs.stripe.com/testing.md`.

## Declines, errors, and edge cases

### Simulate declines

| PaymentMethod | Failure |
|---|---|
| `pm_card_chargeDeclined` | Generic decline |
| `pm_card_chargeDeclinedInsufficientFunds` | Insufficient funds |
| `pm_card_chargeDeclinedLostCard` | Reported lost |
| `pm_card_chargeDeclinedStolenCard` | Reported stolen |
| `pm_card_chargeDeclinedExpiredCard` | Expired |
| `pm_card_chargeDeclinedIncorrectCvc` | Wrong CVC |
| `pm_card_chargeDeclinedProcessingError` | Generic processor error |
| `pm_card_chargeDeclinedFraudulent` | Marked fraudulent |

### 3D Secure (SCA) authentication

| PaymentMethod | Behavior |
|---|---|
| `pm_card_authenticationRequired` | 3DS required, authenticates successfully |
| `pm_card_authenticationRequiredOnSetup` | 3DS required on SetupIntent |
| `pm_card_authenticationRequiredChargeDeclinedInsufficientFunds` | 3DS succeeds, then charge declines |
| `pm_card_visa_chargeDeclinedAuthenticationRequired` | 3DS challenge that always fails |

Test all integrations in the EEA / UK against 3DS — SCA is mandatory there.

### Disputes

```ts
await stripe.paymentIntents.create({
  amount: 1000,
  currency: 'usd',
  payment_method: 'pm_card_createDispute',         // triggers a dispute after payment
  confirm: true,
});
```

Other `pm_card_createDispute_*` variants simulate specific dispute reasons (`_fraudulent`, `_productNotReceived`, etc.).

### Refunds

Refunds in test mode are instant. Create with `stripe.refunds.create({ payment_intent: 'pi_…' })` and trigger the matching `charge.refunded` webhook.

## Non-card payment methods

Each method has its own test values. Examples:

- **iDEAL** (Netherlands): `pm_card_ideal` — choose any bank in the redirect.
- **Klarna** (BNPL): `pm_card_klarna`.
- **Afterpay/Clearpay**: `pm_card_afterpay_clearpay`.
- **ACH Direct Debit**: `pm_card_us_bank_account` with a test routing number.
- **SEPA Direct Debit**: IBAN `DE89370400440532013000`.

Full reference: `https://docs.stripe.com/testing.md`.

## The CLI `trigger` system

Generate any event for which Stripe has a fixture:

```sh
stripe trigger checkout.session.completed
stripe trigger customer.subscription.created
stripe trigger invoice.payment_failed
stripe trigger charge.dispute.created
stripe trigger payment_intent.payment_failed
stripe trigger payment_intent.requires_action     # SCA flow
stripe trigger account.updated                    # Connect
```

This creates real test-mode objects (customers, products, prices, etc.) as side effects. Modify the fixture inline:

```sh
stripe trigger checkout.session.completed \
  --override checkout_session:metadata.order_id=ord_42 \
  --add checkout_session:line_items[0].quantity=3 \
  --skip cus_jenny_rosen                         # reuse an existing customer fixture
```

For events `trigger` doesn't cover, build a custom fixture JSON file. See `https://docs.stripe.com/cli/fixtures.md`.

## End-to-end loop

```sh
# Terminal 1: forward events to your local handler
stripe listen --forward-to localhost:4242/webhook
# → prints whsec_… (use as STRIPE_WEBHOOK_SECRET for your local server)

# Terminal 2: run your app
STRIPE_SECRET_KEY=sk_test_… STRIPE_WEBHOOK_SECRET=whsec_… npm run dev

# Terminal 3: fire test events
stripe trigger checkout.session.completed
stripe trigger invoice.payment_failed
```

You should see the events arrive in Terminal 1 and your handler logs in Terminal 2.

## Workbench for inspection

In the Dashboard's Workbench (replaces the old Developers Dashboard):

- **Logs** — every API request your account made, filterable by status / path / method / key.
- **Webhooks** → endpoint → **Event deliveries** — recent attempts, status codes, retry timing.
- **Events** — view a specific event's payload and delivery history.

Use these instead of relying on local logs for live-mode debugging.

## Idempotency keys

Every mutation that can be retried should pass an idempotency key:

```ts
await stripe.paymentIntents.create(
  { amount: 1000, currency: 'usd' },
  { idempotencyKey: `pi-${orderId}` },
);
```

Stripe stores the response for 24 hours; retries with the same key return the cached response instead of double-charging. Use a deterministic key tied to your business operation (order ID, request ID).

## Pre-launch checklist

Before flipping to live keys:

- [ ] All test cards behave as expected (success, declines, 3DS, disputes).
- [ ] Webhook handler verifies signatures and is idempotent (`event.id` table).
- [ ] No raw PANs in code — only `pm_card_*` IDs in tests, only Payment Element in production.
- [ ] No `payment_method_types: ['card']` anywhere outside Terminal.
- [ ] Restricted API keys with minimum permissions; secret keys removed.
- [ ] Live `whsec_*` configured (regenerated separately from test).
- [ ] CSRF carve-out for webhook routes.
- [ ] HTTPS on webhook URL.
- [ ] Stripe Tax enabled if collecting in taxable jurisdictions.
- [ ] Customer Portal configured for subscription self-service.
- [ ] At least one alert configured (Workbench / Health Alerts) for failed webhook deliveries.
- [ ] Reviewed the [Go-Live Checklist](https://docs.stripe.com/get-started/checklist/go-live.md).

## Authoritative references

- `https://docs.stripe.com/testing.md` — full test cards and PaymentMethods reference.
- `https://docs.stripe.com/cli/trigger.md` — every supported trigger event.
- `https://docs.stripe.com/cli/fixtures.md` — custom fixture format.
- `https://docs.stripe.com/sandboxes.md` — sandbox model.
- `https://docs.stripe.com/get-started/checklist/go-live.md` — go-live checklist.
- `https://docs.stripe.com/api/idempotent_requests.md` — idempotency keys.
