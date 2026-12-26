# Security

The single most common cause of compromised Stripe accounts is leaked API keys. The second most common is unverified webhooks. Both are preventable with discipline.

## API key types

| Prefix | Used for | Where it can live |
|---|---|---|
| `pk_test_*` / `pk_live_*` | Publishable. Identifies your account to Stripe.js / mobile SDKs | Anywhere (browser, mobile, source code) |
| `sk_test_*` / `sk_live_*` | Secret. Full account access | Server only, secrets vault preferred |
| `rk_test_*` / `rk_live_*` | Restricted. Subset of permissions you grant | Server only, secrets vault preferred |
| `whsec_*` | Webhook signing secret | Server only |
| ephemeral keys | Short-lived client tokens scoped to one resource (e.g. Issuing card details) | Mobile / client — but minted server-side per request |

**Never use a secret or restricted key in browser code, mobile app code, or any code that runs outside your own infrastructure.** Decompile a mobile app and the key is extractable.

## Restricted API keys (`rk_*`) — the default

A RAK has only the permissions you grant when creating it. A leaked RAK that can only `read:invoices` is far less damaging than a leaked secret key.

Default to RAKs:

1. **Per service / per job, not per environment.** "Webhook handler RAK" with write access to subscriptions; "reporting RAK" with read-only access to invoices; "agent toolkit RAK" with creates on customers / prices / payment links.
2. **Migrate existing secret keys:**
   - Review the secret key's request logs in Workbench → catalog the API calls it makes.
   - Create a RAK in test mode with matching permissions.
   - `stripe logs tail` to monitor while testing.
   - Fix any `403` errors by adding the missing permission.
   - Create the equivalent live-mode RAK and rotate the secret out.
3. **Use RAKs with the agent toolkit and the Stripe MCP server.** Both support Bearer-token auth — pass an `rk_*`, never an `sk_*`.

## Key handling rules

- **Never in source code**, even comments, even temporary debug branches.
- **Never in chat / email / screenshots / Slack** — they get indexed and leaked.
- **Secrets vault preferred** (AWS Secrets Manager, GCP Secret Manager, Azure Key Vault, HashiCorp Vault, Doppler, 1Password). When the platform doesn't have one, environment variables marked sensitive are acceptable.
- **One key per environment** (separate keys for production, staging, QA, CI). Compromise of one shouldn't expose others.
- **Pre-commit hook scanning for `sk_live_`, `rk_live_`, `whsec_`** — every repo with Stripe should have one. Stripe also runs its own scan; if it detects a leaked key, it notifies you and may proactively expire it.
- **Periodic rotation** even without a known compromise. Audit access annually.

```sh
# Example pre-commit hook (place in .git/hooks/pre-commit, chmod +x)
#!/usr/bin/env sh
if git diff --cached --name-only | xargs grep -lE '(sk_live_|rk_live_|whsec_)' 2>/dev/null; then
  echo "ERROR: Stripe key detected in staged changes. Rotate it and remove before committing."
  exit 1
fi
```

## IP allowlists

Restrict each key to the IP addresses it should be called from. Dashboard → API keys → key → **Limit access**.

- Webhook handler RAK: allowlist your servers' egress IPs (NAT gateway, load balancer source).
- CI / scripts RAK: allowlist the runner's IP range.
- Separate allowlists per key — compromising one shouldn't unlock others.

## Webhook security

See `webhooks.md` for full implementation guidance. The non-negotiables:

1. **Verify the `Stripe-Signature` header** with the official SDK and the raw body.
2. **Allowlist Stripe's IPs** (`https://docs.stripe.com/ips.md`) on the webhook endpoint as defense in depth.
3. **Rotate webhook signing secrets** periodically (Workbench supports staged rollover with two active secrets for up to 24 hours).
4. **Reject events older than 5 minutes** to defeat replay attacks (the SDK does this by default with a 5-minute tolerance — don't lower it to 0).

## Mobile and client-side integrations

- **Publishable key only** in client code.
- For client operations that need account-scoped permissions (e.g. presenting saved cards in a wallet), use **ephemeral keys** — short-lived, single-resource-scoped tokens minted by your backend:

  ```ts
  // server
  const ek = await stripe.ephemeralKeys.create(
    { customer: 'cus_…' },
    { apiVersion: '2025-02-24.acacia' },
  );
  return Response.json(ek);
  ```

  Pass `ek` to the mobile SDK on the client. The SDK uses it to fetch the customer's payment methods directly.

- For everything else, **proxy through your backend**. Mobile apps shouldn't call the Stripe API directly with full keys.

## OAuth + CSRF protection

For Connect OAuth flows (and Link / Stripe Apps OAuth), always pass a unique unguessable `state` parameter and verify it on callback:

```ts
// initiate
const state = crypto.randomUUID();
await persistState(state, userId, expiresInMinutes(10));
const authUrl = `https://connect.stripe.com/oauth/authorize?response_type=code&client_id=ca_…&scope=read_write&state=${state}`;
return Response.redirect(authUrl, 303);
```

```ts
// callback
const { code, state } = parseQuery(req.url);
const ownerId = await consumeState(state);
if (!ownerId) return new Response('invalid state', { status: 400 });
const tokens = await stripe.oauth.token({ grant_type: 'authorization_code', code });
await persistAccount(ownerId, tokens.stripe_user_id);
```

## Two-factor authentication

For Dashboard access (humans, not API):

- **Passkeys or authenticator apps** strongly preferred.
- **SMS 2FA is vulnerable to SIM-swap attacks** — disable in favor of stronger methods.
- Audit team members' 2FA methods regularly; enforce stronger methods at the account level.

## SSO + SCIM (teams)

For organizations with shared Dashboard access:

- **SSO via SAML** (Dashboard → Settings → Single Sign-On). Federates with Okta / Google Workspace / Azure AD.
- **SCIM provisioning** (`https://docs.stripe.com/get-started/account/sso/scim.md`) — automate user provisioning and deprovisioning. When an employee leaves, their Dashboard access disappears with their IdP entry.

## Incident response — leaked key

If a key is exposed (even just visible somewhere it shouldn't be — assume compromise):

1. **Roll the key immediately.** Dashboard → API keys → roll or delete the key. Don't wait to confirm misuse.
2. **Check Workbench request logs** for the key — look for activity from unfamiliar IPs, unusual volumes, or operations the key shouldn't be doing.
3. **Contact Stripe support** if you see unauthorized activity.
4. **Replace the key** in your application (from your secrets vault). Redeploy if needed.
5. **Root-cause** — where did the leak come from? Add a pre-commit hook / scrub git history if necessary.
6. **Audit for related leaks.** A leak in one repo often indicates broader hygiene issues.

See `https://support.stripe.com/questions/protecting-against-compromised-api-keys`.

## Connect-specific security

- **Account "type" choice has security implications.** With Accounts v2, set `defaults.responsibilities` and `dashboard` explicitly. The platform absorbs negative balances whenever `losses_collector` is `'application'`, and must also collect KYC information if `dashboard` is `'none'` — make sure that's intentional.
- **Stripe-hosted onboarding > custom.** Custom onboarding requires the platform to handle KYC PII, increasing regulatory burden.
- **`stripeAccount` header** scopes API calls to a connected account. Treat the value like a user ID — never inject it from unverified client input without authorization.

## Anti-patterns

- **`new Stripe('sk_live_…')`** literal in source.
- **Logging API keys** or environment variables in error pages.
- **Same key across all environments.**
- **A single secret key for everything** instead of per-service RAKs.
- **No webhook signature verification** ("it works in test, ship it").
- **`payment_method_types: ['card']`** — not a security issue per se, but it locks out additional eligible methods and reduces conversion. Use dynamic methods.
- **Treating `event.data.object` from a webhook as the source of truth** for authorization decisions. Re-fetch with `stripe.<resource>.retrieve(id)` for sensitive operations.

## Authoritative references

- `https://docs.stripe.com/keys-best-practices.md`
- `https://docs.stripe.com/keys/restricted-api-keys.md`
- `https://docs.stripe.com/security.md`
- `https://docs.stripe.com/security/guide.md`
- `https://docs.stripe.com/ips.md`
- `https://docs.stripe.com/get-started/account/sso.md`
- `https://docs.stripe.com/get-started/account/sso/scim.md`
- `https://support.stripe.com/questions/protecting-against-compromised-api-keys`
