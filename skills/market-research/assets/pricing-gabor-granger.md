# Pricing — Gabor-Granger — <product>

**Business question:** What share of the market would buy at each candidate price point?
**Decision to inform:** Choose a price from a defined ladder; build a demand curve
**Brief:** <link to research-brief.md>
**Sample size:** n = <300+ per cell; ≥ 500 for stable curves and segment reads>
**Mode:** CAWI

---

Gabor-Granger asks each respondent **purchase intent at successive price points** (randomized order). Output is a demand curve and revenue curve. Best for known products / categories where the buyer can react meaningfully to a price. For new / unfamiliar products, prefer Van Westendorp. For trade-offs across features, prefer conjoint. See `references/pricing.md`.

---

## Pre-question setup

Show respondent a **fixed configuration** of the product. Same description across all respondents.

## The Gabor-Granger sequence

For each respondent:

1. Show a randomly chosen price point from the ladder.
2. Ask: "At <$X>, how likely would you be to <buy / subscribe to> <product>?" *(5-point intent: definitely would not → definitely would)*.
3. Branch:
   - If they answer "definitely would" or "probably would" → show the **next-higher** price.
   - If they answer "might or might not", "probably would not", or "definitely would not" → show the **next-lower** price.
4. Continue until the respondent's switch-point is identified (where they tip from "would buy" to "would not buy") or the ladder is exhausted.

## Price ladder

> Span: bracket the expected price by ±50% on each side; 6–10 rungs.

| Rung | Price |
|---|---|
| 1 | $… |
| 2 | $… |
| 3 | $… *(planned list price)* |
| 4 | $… |
| 5 | $… |
| 6 | $… |
| 7 | $… |

## Analysis output

For each price point on the ladder, compute:

- **% who would buy** at that price (definitely + probably).
- **% who would definitely buy** (often a better predictor of trial than top-2-box).
- **Estimated revenue** at that price = % buy × price × addressable population.

## Demand & revenue curves

- Plot price (x) vs % buy (y) → demand curve.
- Plot price (x) vs revenue index (y) → revenue curve. The peak of the revenue curve is the **revenue-optimal price**.

> Caveats: the revenue-optimal price is not always the same as the strategic price. Brand positioning, churn dynamics, competitor reaction, and lifetime value matter.

## Pre-registered decision rule

- **Greenlight planned price** if it sits at or near the peak of the revenue curve AND maintains ≥ <X%> "would definitely buy".
- **Adjust price** if the revenue peak is at a different rung by > 1 rung.
- **Re-examine product** if demand is < <Y%> even at the lowest rung.

## Cuts to plan

- Total category buyers.
- Priority segments.
- Brand-loyal vs switchers.
- Heavy vs medium vs light users.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | product-strategy / pricing / finance |

## Limitations

- Stated intent over-states actual purchase by a known fudge factor (varies by category). Apply a trial-rate adjustment if you have one.
- Sensitive to anchor effects within the ladder; randomize the starting rung.
- Does not handle tier or feature trade-offs; if you have feature variants, run a conjoint.
- Single-price-point reads can mask non-linearities (e.g. round-number effects); plot the curve, don't just compare two points.

## Open questions

- [ ] <…>
