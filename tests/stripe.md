# Tests: stripe

## Should trigger

- "Accept a one-time payment with Stripe Checkout for a $20 SKU."
- "Set up a Stripe subscription with a 14-day trial using Checkout Sessions."
- "Wire up a Stripe webhook handler in Next.js App Router with signature verification."
- "Why is my Stripe webhook failing signature verification on Vercel?"
- "Build a marketplace on Stripe Connect. Sellers should onboard themselves and the platform takes a 5% fee."
- "Migrate this Connect integration from `type: 'standard'` to Accounts v2."
- "Save a customer's card with a Setup Intent and charge it off-session later."
- "I'm passing `payment_method_types: ['card']` everywhere — should I change that?"
- "Replace the legacy Card Element with the Payment Element in this React app."
- "Use the Stripe CLI to forward `checkout.session.completed` events to `localhost:4242/webhook`."
- "Trigger a `payment_intent.payment_failed` event for local testing."
- "Tail Stripe API request logs for failed requests in test mode."
- "Generate a restricted API key with only the permissions our subscriptions cron needs."
- "Rotate this leaked Stripe live secret key — what's the right process?"
- "Set up Stripe Tax for a SaaS that sells to US, EU, and UK customers."
- "Configure the Customer Portal so users can self-cancel but not change plan."
- "Show me how to test 3D Secure / SCA flows in sandbox."
- "Test that my dispute-handling code works for `pm_card_createDispute`."
- "Build a metered billing setup where we charge $0.001 per API call."
- "Implement entitlements on top of an existing Stripe Billing subscription."
- "Add a Stripe Payment Link for an in-store gift card sale."
- "Upgrade this app from the Charges API to Checkout Sessions."
- "Use the Stripe MCP server to create a product, a price, and a payment link."
- "Connect the Stripe MCP server to this OpenCode workspace."
- "Implement Stripe Issuing — virtual cards for our connected merchants."
- "Bump our Stripe API version from Acacia to Dahlia."
- "Add idempotency keys to every PaymentIntent create in this codebase."
- "Why are duplicate `checkout.session.completed` events being processed?"
- "Forward webhook events from our registered Stripe endpoint to my local handler."
- "Set up Stripe Terminal for in-person payments — what's the correct PaymentIntent shape?"

## Should NOT trigger

- "Set up Adyen for European card payments." (different processor)
- "Compare Braintree and Authorize.net for a US-only checkout." (no Stripe context)
- "Implement Apple Pay via PassKit in a native iOS app." (Apple Pay outside Stripe SDK)
- "How does PCI-DSS Level 1 compliance differ from Level 2?" (generic PCI question, no Stripe)
- "Process crypto payments via Coinbase Commerce." (different stack)
- "Build a Shopify checkout customization." (Shopify checkout extension, not Stripe direct)
- "Set up Plaid for ACH account verification." (different banking API)
- "Migrate from PayPal Subscriptions to Recurly." (no Stripe)
- "What's the best way to host a static site on Cloudflare Pages?" (unrelated)
- "Compare Vercel KV and Redis Cloud." (no Stripe)
- "Write a SQL query to compute monthly active users." (generic SQL)
