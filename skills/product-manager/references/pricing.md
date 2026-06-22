# Pricing

Pricing is the highest-leverage product decision most teams under-think. A 1% price improvement typically yields ~10× the profit impact of a 1% cost reduction.

**Important — stance of this skill:** the PM **frames** the pricing question; the PM does **not** decide pricing alone. Pricing decisions affect revenue, sales motion, contracts, accounting, and brand — they need **finance + sales + commercial + (sometimes) legal** input. This skill produces a *pricing frame*, not a pricing decision.

## Three pricing methodologies

| Method | How you price | Best when | Weakness |
|---|---|---|---|
| **Cost-plus** | Cost of goods + markup | Commodity / regulated markets | Ignores willingness to pay; leaves money on the table for differentiated products |
| **Competition-based** | Match / slightly under / slightly over competitors | Mature, well-understood markets | Anchors you to competitors; punishes differentiation |
| **Value-based** | What customers gain ÷ what's reasonable to capture | Differentiated products with quantifiable value | Hardest to do; requires deep customer + segment understanding |

Most strong products price **value-based with a competitive sanity check**.

### Value-based pricing

The frame: *"What economic value does the customer get? What share is fair for us to capture?"*

Example: a tool that saves a sales rep 10 hours per month. At a fully-loaded cost of $80/hour, that's $800/month of value. Pricing at $150/month captures ~19% of the value — typical range is 10–25% for SaaS.

This requires:
- A defensible **value model** (the $800/month is *believable*, not invented).
- Knowing the **segment** (a $150 tool is unaffordable to a freelancer and trivial to an enterprise).
- **Sales conversations** that validate willingness to pay before public pricing.

## Willingness-to-pay (WTP)

WTP is **segment-specific**. Common methods:

| Method | What you learn | Caveats |
|---|---|---|
| **Van Westendorp** (4 price points: cheap / expensive / too cheap / too expensive) | Plausible price band | Survey artifact; loses fidelity below ~100 responses |
| **Gabor-Granger** (would you buy at $X? at $Y?) | Demand curve | Requires real intent; better with credit-card capture |
| **Conjoint analysis** | Trade-offs between features + price | High effort; needs ≥ 200 responses |
| **A/B test on the pricing page** | Real conversion behavior | Risk of brand damage if buyers see different prices |
| **Sales-call validation** | Per-customer ceiling | Doesn't scale; biased by sales rep |

For early-stage products, **start with sales-call validation + sanity-check against competitors.** Surveys come later.

## Tiering

Three pricing tiers (**Good / Better / Best**) is the modern default. Why three:
- **Anchoring** — the middle tier looks reasonable next to the top.
- **Decoy effect** — top tier makes middle tier feel like a deal.
- **Self-selection** — customers segment themselves into the right tier.

### Tier design rules

1. **Each tier has a clear job.** Hobbyist / professional / team. Don't mix dimensions arbitrarily.
2. **No feature is gated for the sake of gating.** Each gated feature should target a tier with the willingness + need to pay.
3. **Top tier should anchor high.** Even if few buy it, it makes middle tier acceptable.
4. **Annual discount → annual revenue commitment.** Standard: 15–20% off annual.
5. **Free tier** (if any) should attract the *right* prospects, not the wrong ones. A bad free tier fills your funnel with users who will never convert.
6. **Enterprise = "talk to sales"** — don't list a price for the biggest deals.

### Tiering anti-patterns

- ❌ **Same tier list as competitors.** Look the same → easy to swap out.
- ❌ **8 tiers.** Decision paralysis. 3–4 max for self-serve; up to 5 for enterprise sales.
- ❌ **Feature gates inside tiers** ("Slack integration costs extra at every tier"). Confuses buyers.
- ❌ **"Per user" pricing for solo-use products.** Mismatch with the value driver.

## Pricing models

| Model | When it fits | Examples |
|---|---|---|
| **Flat / subscription** | Predictable usage | Most SaaS apps |
| **Per-seat / per-user** | Value scales with team size | Slack, GitHub, Linear |
| **Usage-based** | Value scales with consumption | Stripe, Snowflake, AWS, Vercel |
| **Hybrid (base + usage)** | Want both predictability and scale | Datadog, Twilio |
| **Per-customer / per-transaction** | Marketplace / payments | Stripe, Shopify |
| **Enterprise / custom** | Large deals, custom terms | Salesforce, ServiceNow |

**The trend (2020s):** away from pure seat-based toward usage-based or hybrid. Customers prefer paying for value consumed; investors prefer the expansion economics.

## Price localization

A price that's right in the US is often wrong in India, Brazil, or much of Europe. Options:

- **Pure FX conversion** — easy; ignores ability to pay; leaves money on table in high-WTP markets, prices out low-WTP markets.
- **Purchasing-power adjusted** — Spotify-style; lower prices in lower-GDP markets.
- **Single global price in USD** — simplest; can hurt growth in price-sensitive regions.
- **Local-currency pricing with regional adjustments** — best for established markets.

Test before committing. Localization is reversible but expensive to flip.

## B2C vs B2B differences

### B2C pricing

- **One buyer, one user.** Lower decision threshold; emotional + functional drivers.
- **Anchoring matters a lot.** "$9.99/month" vs "$10/month" — measurable behavioral difference.
- **Free trial vs freemium vs free** — pick one carefully; each attracts different segments.
- **Price-test cautiously.** Cross-customer price variance can erode trust quickly. Stick to test-then-rollout, not permanent variance.

### B2B pricing

- **Buyer ≠ user.** Procurement asks different questions than the user (security, compliance, contract terms, billing flexibility).
- **List vs negotiated.** Most enterprise prices are negotiated; the list price is an anchor.
- **Contract terms matter as much as price.** SLAs, indemnification, term length, payment terms.
- **Volume discounts** are expected at scale.
- **Annual / multi-year commitments** are the default in enterprise; monthly is the SMB / mid-market norm.
- **Procurement-friendly artifacts:** order forms, SLAs, DPAs, security questionnaire answers, SOC 2 reports.

A B2C tactic (price tests, dynamic pricing) applied to B2B will breach trust. A B2B tactic (sales-only enterprise pricing) applied to B2C kills self-serve velocity.

## Pricing-frame template (what this skill produces)

Use `assets/pricing-frame.md`. Contains:

- Pricing methodology recommendation.
- Target buyer + segment.
- Willingness-to-pay evidence.
- Proposed tiers (Good / Better / Best) — feature distribution, prices, gross-margin assumptions.
- Comparison vs alternatives.
- B2C / B2B considerations.
- Localization plan.
- Decision log (who reviewed, what they said).
- **Open questions for finance / sales / commercial / legal.**

The frame **proposes**; it does **not** decide. The output should be reviewed by finance, sales, and commercial before being made real.

## Frequent mistakes

- ❌ **Setting price once, never revisiting.** Re-test annually.
- ❌ **Pricing by competitor matching.** Anchors you to competitor logic.
- ❌ **Discounting to close deals without measuring.** Discounts become the default expectation.
- ❌ **Free tier that's too generous.** Cannibalizes paid plans; expensive to retract.
- ❌ **Paid tier that's too cheap.** Leaves money on the table; signals low value.
- ❌ **Identical tiers to competitors.** Erodes differentiation.
- ❌ **Pricing without sales / finance input.** PM frames; cross-functional team decides.
- ❌ **Visible cross-customer price variance** (especially B2C). Breaches trust.

## When to escalate (do NOT produce a final pricing recommendation in this skill)

Escalate to finance + sales + commercial review before publishing pricing when:

- The change affects existing customers (grandfathering risk).
- The change crosses a regulatory threshold (tax, billing-jurisdiction).
- The change requires sales-comp restructuring.
- The change requires accounting recognition changes.
- The pricing crosses currency / region boundaries.
- The pricing affects a public contract.

In these cases, the PM's role is to **frame** the question with options + recommended direction; cross-functional review owns the decision.
