# SDKs

Stripe ships official SDKs for every major server-side language, plus Stripe.js (web) and mobile SDKs. **Always pin a version, always use the latest stable release unless the user explicitly wants an older one, and always verify the current version against the registry before pinning.**

## Don't guess SDK versions

Training-data versions are stale. Before installing or pinning:

```sh
npm view stripe version                          # node
pip index versions stripe                        # python
gem search ^stripe$ --exact --remote             # ruby
go list -m -versions github.com/stripe/stripe-go/v82
composer show -a stripe/stripe-php               # php
mvn dependency:tree -Dverbose | grep stripe-java # java
dotnet list package --vulnerable                 # .net
```

Or check the registry directly:

- npm: `https://www.npmjs.com/package/stripe`
- PyPI: `https://pypi.org/project/stripe/`
- RubyGems: `https://rubygems.org/gems/stripe`
- Maven: `https://central.sonatype.com/artifact/com.stripe/stripe-java`
- Packagist: `https://packagist.org/packages/stripe/stripe-php`
- NuGet: `https://www.nuget.org/packages/Stripe.net`
- Go modules: pinned via `go get github.com/stripe/stripe-go/v82@latest`

## Server-side SDKs

| Language | Package | Repo |
|---|---|---|
| Node.js / TypeScript | `stripe` | `github.com/stripe/stripe-node` |
| Python | `stripe` | `github.com/stripe/stripe-python` |
| Ruby | `stripe` | `github.com/stripe/stripe-ruby` |
| Go | `github.com/stripe/stripe-go/v<N>` | `github.com/stripe/stripe-go` |
| Java | `com.stripe:stripe-java` | `github.com/stripe/stripe-java` |
| PHP | `stripe/stripe-php` | `github.com/stripe/stripe-php` |
| .NET | `Stripe.net` | `github.com/stripe/stripe-dotnet` |

All follow semver. Breaking changes correspond to API-version bumps (e.g. a major SDK release supports a new dated codename like `2026-05-27.dahlia`).

### Initialization patterns

```ts
// Node
import Stripe from 'stripe';
const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!, {
  apiVersion: '2025-02-24.acacia',               // pin per request via SDK option
  typescript: true,
});
```

```py
# Python
import stripe, os
stripe.api_key = os.environ['STRIPE_SECRET_KEY']
stripe.api_version = '2025-02-24.acacia'
# Or per-call: stripe.PaymentIntent.create(..., stripe_version='2025-02-24.acacia')
```

```rb
# Ruby
require 'stripe'
client = Stripe::StripeClient.new(ENV.fetch('STRIPE_SECRET_KEY'))
# Or set globally:
Stripe.api_key = ENV.fetch('STRIPE_SECRET_KEY')
Stripe.api_version = '2025-02-24.acacia'
```

```go
// Go
import "github.com/stripe/stripe-go/v82"
stripe.Key = os.Getenv("STRIPE_SECRET_KEY")
stripe.SetAppInfo(&stripe.AppInfo{ Name: "Acme/api", Version: "1.0.0" })
```

### Stripe-Version header

Always pin the API version in code, not just on your account. Otherwise your code silently inherits whatever the Dashboard says, and a Dashboard upgrade can break production. Per-SDK methods to pin vary; the per-request override usually wins over global config.

For raw HTTP requests:

```sh
curl -H "Stripe-Version: 2025-02-24.acacia" -u sk_test_…: https://api.stripe.com/v1/payment_intents
```

## Web SDKs — Stripe.js

For client-side payment collection (Payment Element, Express Checkout, Address Element, etc.):

| Package | Use |
|---|---|
| `@stripe/stripe-js` | Loader that fetches `https://js.stripe.com/v3/stripe.js`. **Use this, not a direct `<script>` tag** — Stripe requires loading from their CDN. |
| `@stripe/react-stripe-js` | React bindings for Elements. |

```ts
// loader
import { loadStripe } from '@stripe/stripe-js';
const stripePromise = loadStripe(process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY!);
```

```tsx
// React
import { Elements, PaymentElement } from '@stripe/react-stripe-js';
<Elements stripe={stripePromise} options={{ clientSecret }}>
  <PaymentElement />
</Elements>
```

Never bundle Stripe.js — always load via `loadStripe`. Direct bundling violates PCI Type A SAQ eligibility.

## Mobile SDKs

| Platform | SDK |
|---|---|
| iOS | `Stripe` (SwiftPM / CocoaPods) — `github.com/stripe/stripe-ios` |
| Android | `com.stripe:stripe-android` — `github.com/stripe/stripe-android` |
| React Native | `@stripe/stripe-react-native` |

Use the **PaymentSheet** (mobile equivalent of the Payment Element) for almost all flows. Construct it from a PaymentIntent / SetupIntent's `client_secret`. Mobile SDKs handle Apple Pay / Google Pay, 3DS challenges, and saved payment methods automatically.

## Community SDKs

Stripe lists community SDKs at `https://docs.stripe.com/sdks/community.md` (Elixir, Crystal, Erlang, F#, etc.). These are **community-maintained, not Stripe-supported.** Use only when no official SDK exists and document the version pin explicitly.

## Infrastructure as code

| Tool | Use |
|---|---|
| Stripe Terraform provider | `github.com/stripe/terraform-provider-stripe` — manage products, prices, webhook endpoints, tax registrations, Connect platform settings, etc., as code. |
| OpenAPI spec | `github.com/stripe/openapi` — generate clients in unsupported languages, or generate types. |

Use Terraform for the long-lived configuration (products, prices, webhook endpoints) — keep this as part of the infrastructure repo so it round-trips through code review.

## The Agent Toolkit

`@stripe/agent-toolkit` (Node) / `stripe-agent-toolkit` (Python) wraps Stripe operations as LLM tools for agent frameworks (OpenAI Agents SDK, Vercel AI SDK, LangChain, CrewAI).

```ts
import { createStripeAgentToolkit } from '@stripe/agent-toolkit/ai-sdk';
const toolkit = await createStripeAgentToolkit({
  secretKey: process.env.STRIPE_SECRET_KEY!,
  configuration: {},
});
```

**Always use a restricted API key** with the agent toolkit. The toolkit auto-detects available tools from the key's permissions.

When building autonomous agents that need finance operations beyond payments (issuing cards, moving money via Treasury), see `https://docs.stripe.com/agents.md` and the Treasury preview.

## Versioning policy

- SDKs follow **semver**. A major version usually corresponds to a new API codename (e.g. Acacia → Basil → Clover → Dahlia).
- Within a major, only additive / non-breaking changes ship — safe to bump minor/patch.
- Across majors, follow the SDK's migration guide (linked from the release notes).
- API versions are date-stamped (`YYYY-MM-DD.codename`). The account's default API version is set in Workbench; you can pin a different version per-request via SDK options or the `Stripe-Version` header. **Always pin.**
- 72-hour rollback window after a Dashboard-initiated API upgrade.

## When to upgrade

- **Always**, eventually. New features only land on new API versions.
- The official `upgrade-stripe` agent skill (`https://docs.stripe.com/.well-known/skills/upgrade-stripe/SKILL.md`) automates much of the work.
- Test under the new version via the per-request `Stripe-Version` header *before* flipping the account default.
- Read the changelog for the target major release. Each major has a dedicated migration page (e.g. `https://docs.stripe.com/changelog/dahlia.md`).

## Authoritative references

- `https://docs.stripe.com/sdks.md`
- `https://docs.stripe.com/sdks/server-side.md`
- `https://docs.stripe.com/sdks/stripejs-react.md`
- `https://docs.stripe.com/sdks/versioning.md`
- `https://docs.stripe.com/upgrades.md`
- `https://docs.stripe.com/changelog.md`
- `https://docs.stripe.com/terraform.md`
- `https://docs.stripe.com/agents.md`
