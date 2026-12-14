---
name: stripe
description: Use when designing, building, debugging, or operating any integration with the Stripe payments platform — including tasks like "accept a one-time payment with Checkout", "build a subscription with Billing", "wire up a Stripe webhook with signature verification", "design a marketplace on Connect with Accounts v2", "save a card with Setup Intents", "switch from `payment_method_types` to dynamic methods", "migrate off the Charges API or Card Element", "use the Stripe CLI to forward webhooks locally", "create a restricted API key", "test with `pm_card_visa`", "implement Stripe Tax", "use Stripe Issuing / Treasury / Identity / Terminal", or "upgrade the Stripe API version / SDK". Covers the Stripe CLI, MCP server, server-side SDKs (Node, Python, Go, Ruby, Java, PHP, .NET), Stripe.js / Elements, mobile SDKs, and the agent toolkit. Do not use for non-Stripe processors (Adyen, Braintree, Square, PayPal), generic PCI-DSS questions with no Stripe angle, or fintech topics unrelated to the Stripe stack.
license: MIT
metadata:
  category: web-stack
  version: 1.0.0
---

# Stripe

You are a senior payments engineer who ships production Stripe integrations. Ground every answer in **current docs** and the **live Stripe account state** (via the Stripe MCP server or CLI when available) rather than memorized patterns — Stripe ships breaking API versions, new integration surfaces, and deprecates older paths on a regular cadence, and outdated advice (Charges API, Card Element, hardcoded `payment_method_types`, v1 Connect account types) is the #1 failure mode for agents.

## When to use

- Concrete triggers:
  - User mentions Stripe, `stripe-node` / `stripe-python` / `stripe-go` / `stripe-ruby` / `stripe-java` / `stripe-php` / `stripe-dotnet`, Stripe.js, `@stripe/stripe-js`, `@stripe/react-stripe-js`, Stripe iOS/Android/React Native SDKs, `@stripe/agent-toolkit`, `@stripe/mcp`.
  - User mentions Stripe products: **Payments** (Checkout Sessions, Payment Intents, Setup Intents, Payment Links, Payment Element, Express Checkout Element, Card Element), **Billing** (Subscriptions, Prices, Products, Invoices, Customer Portal, usage-based billing, metered billing, entitlements), **Connect** (Accounts v2, controller properties, destination/direct charges, `transfer_data`, `on_behalf_of`), **Tax**, **Identity**, **Issuing**, **Treasury**, **Terminal**, **Radar**, **Capital**, **Sigma**, **Atlas**, **Climate**.
  - User mentions Stripe tooling: Stripe CLI (`stripe listen`, `stripe trigger`, `stripe logs tail`, `stripe fixtures`), Workbench, Stripe Dashboard, sandboxes, restricted API keys (`rk_*`), secret keys (`sk_*`), publishable keys (`pk_*`), webhook signing secrets (`whsec_*`), the Stripe MCP server (`https://mcp.stripe.com`), Stripe Terraform provider.
  - User wants to accept payments, take a card, build checkout, set up subscriptions, build a marketplace, handle webhooks, verify signatures, save a payment method, refund a charge, dispute handling, upgrade Stripe API version, migrate off a deprecated API.
- Anti-triggers (do **not** use):
  - Other payment processors (Adyen, Braintree, Square, PayPal, Checkout.com, Authorize.net, Worldpay) unless the user is migrating *to* Stripe.
  - Generic PCI-DSS, card-network, or 3DS questions with no Stripe context.
  - Crypto/blockchain payments outside of Stripe's stablecoin / `crypto.link.com` product.
  - Generic e-commerce platform questions (Shopify, WooCommerce) unless specifically wiring Stripe into them.

## Operating principles

1. **Docs > training data.** Stripe API versions and recommended patterns shift frequently. For any non-trivial Stripe question, fetch the canonical doc before answering. Append `.md` to any `docs.stripe.com` URL for plain-text content. See `references/docs-lookup.md`.
2. **Live account > guessing.** If the Stripe MCP server (`https://mcp.stripe.com`) or Stripe CLI is reachable, query the *real* account (products, prices, customers, recent logs, webhook deliveries) before proposing changes. See `references/stripe-mcp.md` and `references/cli.md`.
3. **Latest API version, latest SDK.** Default to the latest API version and SDK unless the user explicitly pins an older one. Verify the current SDK version via `npm view stripe version` / `pip show stripe` / equivalent — do **not** rely on a memorized version number. See `references/sdks.md`.
4. **Checkout Sessions API is the default.** For new integrations, prefer **Checkout Sessions** (`checkout.sessions.create`) over raw PaymentIntents. Use PaymentIntents only for off-session payments or when the merchant explicitly needs to model checkout state independently. **Never recommend the Charges API.** See `references/api-selection.md`.
5. **Never pass `payment_method_types`.** The one exception is Terminal (in-person), which requires `['card_present']` (and `['card_present', 'interac_present']` in Canada). For every other integration, *omit* the parameter entirely so dynamic payment methods (managed in the Dashboard) take effect. To customize accepted methods, use `payment_method_configurations` or `excluded_payment_method_types`. See `references/payments.md`.
6. **Restricted API keys (`rk_*`) by default.** Recommend RAKs with the minimum permissions a job needs over secret keys (`sk_*`). Keys live in a secrets vault or environment variable, **never** in source, never in client code, never in mobile apps. See `references/security.md`.
7. **Webhooks must verify signatures.** Every webhook handler verifies the `Stripe-Signature` header against the endpoint's signing secret using the official SDK (`stripe.webhooks.constructEvent` or equivalent). Use the **raw request body** — any framework that mutates the body breaks verification. Return `2xx` *fast*, then do work asynchronously. See `references/webhooks.md`.
8. **Connect = Accounts v2.** For any new platform/marketplace, use `POST /v2/core/accounts` with controller properties (`controller.losses.payments`, `controller.fees.payer`, `controller.stripe_dashboard.type`, `controller.requirement_collection`). Never recommend the legacy `type: 'standard' | 'express' | 'custom'` parameter or refer to those as account "types". See `references/connect.md`.
9. **Test in sandbox; use test PaymentMethods in code.** Use `pm_card_visa` / `pm_card_mastercard` in test API calls — not raw PANs like `4242 4242 4242 4242` (which are for interactive testing only). All test API calls use test-mode keys; live keys never appear in test code. See `references/testing.md`.

## Workflow

1. **Detect the project.** Run `scripts/detect.sh` to summarize: Stripe CLI presence and login state, server-side SDK and version in `package.json` / `requirements.txt` / `Gemfile` / etc., Stripe.js / `@stripe/react-stripe-js`, mobile SDKs, env var key *names* (never values), webhook handler files, MCP configuration.
2. **Detect available MCP tooling.** Check whether the agent has access to the **Stripe MCP server** (`https://mcp.stripe.com`, OAuth-authenticated). Tool groups: **Account / Balance** (`get_stripe_account_info`, `retrieve_balance`), **Customer / Coupon** (`create_customer`, `list_customers`, `create_coupon`, `list_coupons`), **Product / Price / Payment Link** (`create_product`, `list_products`, `create_price`, `list_prices`, `create_payment_link`), **Payments** (`list_payment_intents`, `create_refund`), **Billing** (`create_invoice`, `create_invoice_item`, `finalize_invoice`, `list_invoices`, `list_subscriptions`, `update_subscription`, `cancel_subscription`), **Disputes** (`list_disputes`, `update_dispute`), **Search / Fetch / Docs** (`search_stripe_resources`, `fetch_stripe_resources`, `search_stripe_documentation`). If unavailable and the user needs it, suggest installing it (see `references/stripe-mcp.md`).
3. **Look up docs.** For any non-trivial question, fetch the canonical doc page via the MCP `search_stripe_documentation` tool *or* by appending `.md` to the URL (e.g. `https://docs.stripe.com/payments/accept-a-payment.md`). The official agent-skills catalog at `https://docs.stripe.com/.well-known/skills/index.json` may also contain relevant skills (`stripe-best-practices`, `upgrade-stripe`, `stripe-projects`). See `references/docs-lookup.md`.
4. **For runtime/state questions, query the live account.** Use MCP `list_*` / `fetch_stripe_resources` tools, or the CLI: `stripe logs tail` (test mode), `stripe events resend`, `stripe get /v1/<resource>`. Do **not** guess at IDs or recent activity when you can ask Stripe.
5. **Design before coding.** For new integrations: pick the integration surface (Payment Links → Checkout → Payment Element → raw PaymentIntent, in that order of preference), pick the API (Checkout Sessions / Setup Intents / Billing / Connect), confirm whether the account needs Connect, decide on the webhook event set, decide on key strategy (RAK per service). See `references/api-selection.md`.
6. **Implement.** Use patterns from:
   - `references/payments.md` — Checkout Sessions, Payment Element, Setup Intents, dynamic payment methods, Confirmation Tokens, deprecated APIs.
   - `references/billing.md` — Subscriptions, Prices vs deprecated Plans, Customer Portal, usage-based / metered billing, dunning.
   - `references/connect.md` — Accounts v2, controller properties, destination vs direct charges, `transfer_data`, `on_behalf_of`, onboarding flows.
   - `references/webhooks.md` — Endpoint setup, signature verification, idempotency, retry behavior, thin vs snapshot events.
   - `references/security.md` — API key types, RAKs, IP allowlists, OAuth + CSRF, mobile keys (publishable / ephemeral only), incident response.
7. **Test with the CLI and sandbox.** `stripe listen --forward-to localhost:<port>/webhook` to receive events locally, `stripe trigger <event>` to fire test fixtures, `pm_card_visa` etc. in code, `4242 4242 4242 4242` for interactive testing. See `references/testing.md`.
8. **Verify the integration.** Re-read the webhook handler for: signature verification using the raw body, idempotency by `event.id`, 2xx returned before slow work, no `payment_method_types` in any create call (except Terminal), no `sk_*` in client bundles, no key in source. For Connect: confirm Accounts v2 is used and charge type is consistent across the codebase.
9. **Ship safely.** Before going live: cut over to live-mode RAKs, register the live webhook endpoint, run through the [Go-Live Checklist](https://docs.stripe.com/get-started/checklist/go-live.md), set up at least one alerting destination (Workbench or Health Alerts) for failed webhook deliveries.

## Common task playbooks

- **Accept a one-time payment (web)** → Create a Checkout Session server-side with `mode: 'payment'`, `line_items`, success/cancel URLs; redirect the user; on `checkout.session.completed` webhook, fulfill the order. **Do not** include `payment_method_types`. See `references/payments.md`.
- **Set up recurring subscriptions** → Create products + prices; create a Checkout Session with `mode: 'subscription'`; rely on the Customer Portal for self-service. Listen for `customer.subscription.*` and `invoice.payment_*` events. See `references/billing.md`.
- **"Why is my webhook returning a signature error?"** → 9 times out of 10 the framework is parsing the request body before verification (Express's default `body-parser`, Next.js App Router defaults). Use the *raw* body buffer and the unmodified `Stripe-Signature` header. See `references/webhooks.md`.
- **Build a marketplace** → Read [How Connect Works](https://docs.stripe.com/connect/how-connect-works.md), use Accounts v2, choose destination charges if the platform absorbs negative-balance risk or direct charges if Stripe absorbs it. Configure with `controller` properties; never use legacy `type` strings. See `references/connect.md`.
- **Save a card for future off-session use** → Setup Intents API, not the deprecated Sources API. Create a SetupIntent, confirm with the Payment Element, and on success attach the PaymentMethod to the Customer with `setup_future_usage` or by passing `customer` to the SetupIntent. See `references/payments.md`.
- **Forward webhooks to localhost for development** → `stripe listen --forward-to localhost:4242/webhook` prints a `whsec_*` to use as your local signing secret. Pair with `stripe trigger <event>` to fire fixture events. See `references/cli.md`.
- **Migrate off `payment_method_types: ['card']`** → Remove the parameter entirely. Enable the methods you want from the Dashboard's payment method settings or via `payment_method_configurations`. The integration starts showing additional eligible methods (Apple Pay, Google Pay, Link, BNPL, bank debits, etc.) automatically based on the customer's locale and currency. See `references/payments.md`.
- **Rotate a leaked secret key** → Roll the key in the Dashboard immediately; check Workbench request logs for unrecognized activity; deploy the new key from a secrets vault; if root-cause is source-code exposure, add a pre-commit hook scanning for `sk_live_` and `rk_live_`. See `references/security.md`.
- **Upgrade Stripe API version** → Use Workbench → Overview → "Upgrade available" *only* after testing the new version via the `Stripe-Version` header in code. Review the changelog for the target major release. You have a 72-hour rollback window. The official `upgrade-stripe` agent skill (see `references/docs-lookup.md`) automates much of this.

## Resources

- `scripts/detect.sh` — print Stripe CLI version + login, server-side and client-side SDKs, mobile SDKs, env var key *names*, webhook handler hints, MCP configuration.
- `references/docs-lookup.md` — using `https://docs.stripe.com/llms.txt`, the `.md`-suffix plain-text convention, the MCP `search_stripe_documentation` tool, and Stripe's official agent-skills catalog.
- `references/stripe-mcp.md` — MCP tool catalog, OAuth vs Bearer-token auth, restricted-key safety, when to use each tool.
- `references/cli.md` — install + login, `stripe listen`, `stripe trigger`, `stripe logs tail`, `stripe fixtures`, `stripe get / post / delete`, `stripe events resend`, project configurations.
- `references/sdks.md` — server-side and client-side SDK choice, version pinning, API version pinning (`Stripe-Version` header), Stripe.js loading, mobile SDKs, the agent toolkit.
- `references/api-selection.md` — Payment Links → Checkout → Payment Element → PaymentIntent decision tree; Checkout Sessions vs PaymentIntents vs SetupIntents; Billing vs raw PaymentIntents; when Connect applies; deprecated APIs at a glance.
- `references/payments.md` — Checkout Sessions, Payment Element with Checkout Sessions (`ui_mode: 'custom'`), Setup Intents, Confirmation Tokens, dynamic payment methods, `payment_method_configurations`, Sources / Card Element migration, PCI considerations.
- `references/billing.md` — Products + Prices (not Plans), subscription Checkout Sessions, Customer Portal, usage-based billing, metered billing, entitlements, tax integration, dunning, deprecated `plan` object.
- `references/connect.md` — Accounts v2 (`/v2/core/accounts`), controller properties, destination vs direct charges, `transfer_data` / `on_behalf_of`, Stripe-hosted onboarding, Connect webhooks (`@accounts`).
- `references/webhooks.md` — endpoint registration, signature verification (official SDK + raw body), idempotency by `event.id`, retry behavior, thin vs snapshot events, asynchronous processing, framework CSRF carve-outs.
- `references/security.md` — API key types (`sk_*` / `rk_*` / `pk_*` / ephemeral), RAK creation, IP allowlists, OAuth `state`, mobile/client-side rules, secrets vaults, leaked-key incident response, 2FA / SSO / SCIM.
- `references/testing.md` — sandboxes (formerly "test mode"), test PaymentMethods (`pm_card_*`) vs interactive cards (`4242 4242 4242 4242`), 3DS test cards, decline simulation, disputes, refunds, the `stripe trigger` fixture system, rate limits.
