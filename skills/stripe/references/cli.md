# Stripe CLI

The Stripe CLI is the most useful tool for local development. It can forward webhook events to your laptop, trigger fixture events, tail API request logs in real time, and run any REST call without writing code.

## Install + login

```sh
# macOS
brew install stripe/stripe-cli/stripe
# Linux / Windows / other: https://docs.stripe.com/stripe-cli

stripe login                                 # OAuth → creates a CLI key
stripe login --project-name=acme             # scoped project profile
stripe login --interactive                   # paste a key manually (CI / headless)
```

Config lives at `~/.config/stripe/config.toml`. Multi-project: prefix any command with `--project-name=<profile>`.

API key precedence (highest first): `STRIPE_API_KEY` env → `--api-key` flag → project config → global config.

## Webhook forwarding (the killer feature)

```sh
# Forward all events to a local handler
stripe listen --forward-to localhost:4242/webhook

# Filter to specific events
stripe listen --events payment_intent.succeeded,checkout.session.completed \
  --forward-to localhost:4242/webhook

# Forward connected-account events
stripe listen --forward-connect-to localhost:4242/connect-webhook

# Mirror your registered Dashboard endpoint (uses its event filter)
stripe listen --load-from-webhooks-api --forward-to localhost:4242/webhook

# Live mode (requires explicit flag)
stripe listen --live --forward-to https://staging.example.com/webhook
```

On start, the CLI prints `Your webhook signing secret is whsec_…`. **Use this as the `STRIPE_WEBHOOK_SECRET` for your local handler** — it doesn't change between restarts of the same `stripe listen` session.

## Triggering events

```sh
stripe trigger checkout.session.completed       # fires the event + sets up fixtures
stripe trigger payment_intent.succeeded
stripe trigger customer.subscription.created
stripe trigger invoice.payment_failed
stripe trigger charge.dispute.created

# Modify the underlying fixture
stripe trigger checkout.session.completed \
  --override checkout_session:metadata.order_id=ord_123 \
  --add checkout_session:line_items[0].quantity=2

# List supported events
stripe trigger --help
```

Trigger creates **real test-mode objects** as side effects (a customer, a price, etc.). Use `--skip <step>` to reuse existing fixtures.

For events not supported by `trigger`, build a fixture JSON file and run `stripe fixtures path/to/fixture.json`. Fixtures support templating: reference prior responses with `${name:json_path}` and env vars with `${.env:VAR_NAME}`.

## Tailing logs

```sh
stripe logs tail                                 # all test-mode API requests
stripe logs tail --filter-status-code-type 4XX,5XX
stripe logs tail --filter-request-path /v1/payment_intents --format JSON
stripe logs tail --filter-account connect_in     # incoming Connect requests
```

`logs tail` is test mode only. For live request logs, use Workbench in the Dashboard.

## Resending an event

```sh
stripe events resend evt_1PH9HU2eZvKYlo2CrSrLx8y1 \
  --webhook-endpoint=we_abc123
```

Useful for replaying a missed webhook against your local listener or a fixed production handler. Works for events up to 30 days old.

## Resource and HTTP commands

Two ways to make API calls from the CLI:

**Resource commands** — typed, with subcommands per resource:

```sh
stripe customers create --email=jenny@example.com --name="Jenny Rosen"
stripe customers update cus_… -d "metadata[plan]=pro"
stripe customers retrieve cus_…
stripe customers list --limit 10
stripe products list
stripe prices list --product prod_…
```

**HTTP commands** — direct REST against any path:

```sh
stripe get /v1/charges --limit 50
stripe get /v1/subscriptions -d status=past_due
stripe post /v1/payment_intents -d amount=2000 -d currency=usd -d customer=cus_…
stripe delete /v1/customers/cus_…
```

Pipe to `jq` for scripting. The CLI supports `--expand`, `--idempotency`, `--stripe-account` (for Connect), `--stripe-version` per request, `--live` to leave sandbox mode, and `--show-headers`.

## Opening Dashboard pages

```sh
stripe open dashboard/webhooks
stripe open dashboard/apikeys --live
stripe open --list                           # list all shortcuts
```

## Tips for agents

- Always use sandboxes (test mode). The CLI defaults to test mode; pass `--live` only when the user explicitly requests it.
- Pair `stripe listen` with `stripe trigger` for end-to-end webhook testing in one terminal session — the CLI prints both directions.
- When debugging a "no webhook received" issue, `stripe logs tail` shows whether the event was even created on Stripe's side.
- For Connect platforms, set `--stripe-account=acct_…` to make a call on behalf of a connected account (legacy v1 accounts) or use the `Stripe-Context` header (Accounts v2).
- The CLI's `STRIPE_DEVICE_NAME` env var labels the device in the Dashboard's request logs — useful for distinguishing agent traffic from your own.
