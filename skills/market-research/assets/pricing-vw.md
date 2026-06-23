# Pricing — Van Westendorp PSM — <product>

**Business question:** What price range will the market accept for <product>? Where is the optimum?
**Decision to inform:** List price · Tier price · Promotional floor / ceiling
**Brief:** <link to research-brief.md>
**Sample size:** n = <300+ for stable curves; ≥ 500 if reading by segment>
**Mode:** CAWI

---

The Van Westendorp Price Sensitivity Meter (PSM) is the **four-question** technique. It produces four cumulative curves whose intersections name an acceptable price range and a likely optimum. See `references/pricing.md`. Best used for new / unfamiliar products. For known products, prefer Gabor-Granger; for trade-offs across features, prefer conjoint.

---

## Pre-question setup

Show the respondent a **clear description** (one paragraph, image if useful) of the <product> at a *single* configuration: what it is, what it does, who it's for, what's included. Do not anchor a price.

> **Critical:** the four questions must be asked **in this order**, with **no anchor price shown** in the stem.

## The four questions

PSM1. At what price would you begin to think <product> is **too expensive** to consider — at this price, you would not buy it? *(open numeric, currency, validate > 0)*

PSM2. At what price would you begin to think <product> is so **inexpensive** that you would question its quality and not buy it? *(open numeric)*

PSM3. At what price would you start to think <product> is getting **expensive** but you would still consider buying it? *(open numeric)*

PSM4. At what price would you consider <product> a **bargain** — a great buy for the money? *(open numeric)*

## Analysis — the four curves

Build cumulative distributions:

| Curve | Built from | Direction |
|---|---|---|
| **Too cheap** | PSM2 | Cumulative *descending* (% who think the price is at most this cheap) |
| **Cheap / bargain** | PSM4 | Cumulative *descending* |
| **Expensive** | PSM3 | Cumulative *ascending* |
| **Too expensive** | PSM1 | Cumulative *ascending* |

## Intersection points (the four PSM outputs)

| Point | Intersection | Interpretation |
|---|---|---|
| **PMC** — Point of Marginal Cheapness | Too cheap × Cheap | Lower bound; below this, quality is suspect |
| **PME** — Point of Marginal Expensiveness | Expensive × Too expensive | Upper bound; above this, demand collapses |
| **OPP** — Optimal Price Point | Too cheap × Too expensive | Price at which the *same* % rejects for "too cheap" and "too expensive" |
| **IPP** — Indifference Price Point | Cheap × Expensive | Median price the market considers neither cheap nor expensive |

**Acceptable price range:** PMC → PME.
**Likely optimum:** OPP (sometimes IPP if the curves are asymmetric).

## Read-out plan

- Plot all four curves on a single chart with price on x-axis, cumulative % on y-axis.
- Mark PMC, PME, OPP, IPP on the chart.
- Read OPP, IPP, PMC, PME for:
  - Total sample.
  - Priority segments (require n ≥ 100 per segment).
  - By usage / familiarity tier if available.

## Newton-Miller-Smith extension (optional)

Add two purchase-intent questions to the four PSM items:

- PSM5. At <OPP>, how likely are you to buy? *(5-point)*
- PSM6. At <IPP>, how likely are you to buy? *(5-point)*

Use to scale demand and forecast revenue at candidate price points.

## Pre-registered decision rule

- **If OPP is within ±10% of our planned list price** → confirm.
- **If OPP is below planned price by > 10%** → consider lowering or re-positioning value.
- **If OPP is above planned price by > 10%** → consider raising, or test a premium tier.

## Cuts to plan

- Total category buyers.
- Segment (if a segmentation exists).
- Brand-loyal vs switchers (different price sensitivities).
- Heavy vs medium vs light users.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | product-strategy / pricing / finance |

## Limitations

- PSM measures **stated** price sensitivity, not behavior. Expect over-statement of "too expensive".
- Sensitive to product description; vague descriptions yield wider curves and less useful intersections.
- Less useful for known / commoditized categories where respondents already know the going rate — use Gabor-Granger.
- Does not measure trade-offs across features — use conjoint for that.

## Open questions

- [ ] <…>
