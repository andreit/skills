# Stripe docs lookup

Stripe publishes LLM-friendly docs in three layers. Always prefer these over training data — the Stripe API ships breaking releases and product updates frequently.

## The `.md` suffix convention

Every `docs.stripe.com` URL has a plain-text mirror at `<url>.md`. Examples:

- `https://docs.stripe.com/payments/accept-a-payment` → `https://docs.stripe.com/payments/accept-a-payment.md`
- `https://docs.stripe.com/webhooks` → `https://docs.stripe.com/webhooks.md`
- `https://docs.stripe.com/api/payment_intents/create` → `https://docs.stripe.com/api/payment_intents/create.md`

The `.md` version contains all content (including content hidden behind tabs in the rendered page) with no JavaScript / markup overhead. **This is the preferred format for any agent.**

## The `llms.txt` index

`https://docs.stripe.com/llms.txt` is Stripe's [llms.txt](https://llmstxt.org/) index. It lists the canonical pages grouped by domain (Payments, Checkout, Billing, Connect, Issuing, Treasury, Tax, Identity, Terminal, Climate, etc.) and includes embedded **LLM agent instructions** at the bottom on integration best practices — read those first when in doubt about which API to recommend.

Top of the index also includes a critical reminder:

> When installing Stripe packages, always check the npm registry for the latest version rather than relying on memorized version numbers. Run `npm view stripe version` or check the registry before pinning a version.

## Stripe's official agent-skills catalog

Stripe maintains its own catalog of Agent Skills at `https://docs.stripe.com/.well-known/skills/index.json`. Currently:

- **`stripe-best-practices`** — API selection, Connect setup, billing, Treasury, integration surfaces, security. Has sub-references at `https://docs.stripe.com/.well-known/skills/stripe-best-practices/references/{payments,billing,connect,security,tax,treasury}.md`.
- **`stripe-projects`** — Stripe Projects CLI for provisioning third-party services (databases, auth, caching, etc.) — distinct from payments.
- **`upgrade-stripe`** — Automates Stripe API version + SDK upgrades.

The catalog index includes the file list per skill. Fetch with `curl -sL` (fetch tools may summarize). Example:

```sh
curl -sL https://docs.stripe.com/.well-known/skills/stripe-best-practices/SKILL.md
curl -sL https://docs.stripe.com/.well-known/skills/stripe-best-practices/references/payments.md
```

Stripe's `stripe-best-practices/SKILL.md` is the most up-to-date single source for "which API should I pick?" guidance and is worth fetching when designing a new integration.

## Workflow

1. **Prefer the MCP `search_stripe_documentation` tool** when the Stripe MCP server is available — it returns ranked results across the Stripe knowledge base (docs + support articles).
2. Otherwise, **start from `https://docs.stripe.com/llms.txt`** to find the topic, then fetch the linked `<url>.md` page.
3. For SDK questions, fetch the GitHub README of the relevant library (`github.com/stripe/stripe-node`, `stripe-python`, `stripe-go`, etc.) — they include version-specific examples and link to the changelog.
4. For API-reference questions, every `https://docs.stripe.com/api/<resource>/<action>` page also has a `.md` mirror.
5. For changelog / version questions, fetch `https://docs.stripe.com/changelog.md` and the per-release pages (e.g. `https://docs.stripe.com/changelog/acacia.md`).

## When NOT to refetch

If you've already loaded a doc in this session and the user's follow-up is a clarification, reuse the loaded content. Refetch only when the topic shifts (e.g. moving from payments to Connect) or the user explicitly asks for the latest.

## Version notes

- Stripe API versions are date-stamped with a codename (e.g. `2026-05-27.dahlia`). Monthly releases share the codename and are backward-compatible. Major releases (the codename changes) introduce breaking changes.
- The default API version for an account is set in the Dashboard. SDK requests can pin a different version per-request via the `Stripe-Version` header. Always pin in code — never silently inherit the account default.
- Docs are versioned implicitly to the latest stable API. When a user is on an older API version, recommend upgrading (see `https://docs.stripe.com/upgrades.md`) before adopting newer guidance.
