# Pricing — Van Westendorp, Gabor-Granger, conjoint, MaxDiff

Pricing research is one of the most error-prone areas of market research because **stated price-sensitivity routinely diverges from revealed behavior** and because the wrong method can produce a confidently wrong number. This file is the decision tree.

The `market-researcher` skill *frames* pricing with research; the *decision* to set or change a price involves finance, sales, commercial, and product. We supply the evidence; we do not pull the lever alone.

---

## Method picker

| Question | Best-fit method |
|---|---|
| "What price will the market accept for a *new / unfamiliar* product?" | **Van Westendorp PSM** (`pricing-vw.md`) |
| "At what point on a *known* price ladder do buyers tip in / out?" | **Gabor-Granger** (`pricing-gabor-granger.md`) |
| "What's each *feature* / *attribute* worth, and which *bundle* wins?" | **Choice-based conjoint (CBC)** (`pricing-conjoint.md`) |
| "Which of *N candidate features* matter most to buyers?" | **MaxDiff** (`feature-maxdiff.md`) |
| "How will demand change at *one specific price change*?" | **Monadic monadic A/B in-market test** (outside this skill — engineering / growth) |
| "What's the *real* price elasticity given actual purchasing behavior?" | **Behavioral / transactional analysis** (outside this skill — analytics / data-science) |

Don't run a survey-based pricing study if you can run an actual in-market test cheaply.

## Van Westendorp Price Sensitivity Meter (PSM)

The four-question canonical sequence (asked in this order, no anchor price shown):

1. At what price would <product> be **too expensive** to consider?
2. At what price would <product> be so **inexpensive** that you would question its quality?
3. At what price would <product> be getting **expensive** but you would still consider buying it?
4. At what price would <product> be a **bargain** — a great buy for the money?

### The four outputs

| Point | Intersection | Interpretation |
|---|---|---|
| **PMC** — Point of Marginal Cheapness | Too cheap × Cheap | Lower bound |
| **PME** — Point of Marginal Expensiveness | Expensive × Too expensive | Upper bound |
| **OPP** — Optimal Price Point | Too cheap × Too expensive | Where the % rejecting for "too cheap" equals the % rejecting for "too expensive" |
| **IPP** — Indifference Price Point | Cheap × Expensive | Median of "considered neither cheap nor expensive" |

**Acceptable range:** PMC → PME.
**Likely optimum:** OPP (sometimes IPP if curves are asymmetric).

### Newton-Miller-Smith extension (optional)

Add two purchase-intent questions at OPP and IPP to estimate **revenue** under different price points.

### PSM strengths and limits

- **Good for:** new / unfamiliar products; setting an initial price band.
- **Weak for:** commoditized categories (respondents already know the going price); estimating actual revenue.
- **Pitfall:** sensitive to product description. Vague description → wide, indecisive curves.

## Gabor-Granger

Ask each respondent **purchase intent at successive price points** along a ladder (randomized starting rung). Output: a demand curve and a revenue curve.

### When to use

- **Known** product category where respondents have an internal price reference.
- Single-attribute (price-only) read; no feature trade-offs.

### Ladder design

- Span: bracket the expected price by ±50% on each side.
- 6–10 rungs.
- Randomize the starting rung to neutralize order / anchor effects.

### Outputs

- **Demand curve:** % "would buy" at each price.
- **Revenue curve:** price × % buy × addressable population. **Peak = revenue-optimal price.**
- **Definitely-would** (top-box on intent) = often the best predictor of actual trial.

### Gabor-Granger strengths and limits

- **Good for:** picking a price from a ladder; setting a list price on a known category.
- **Weak for:** new categories with no reference; multi-attribute trade-offs (use conjoint).
- **Pitfall:** stated intent over-states actual purchase. Apply a category-specific calibration if available.

## Choice-based conjoint (CBC)

Ask respondents to make **repeated trade-off choices** between full product profiles (combinations of attributes at varying levels). Statistical models recover the value of each attribute and level.

### When to use

- Multi-attribute decisions where price interacts with features.
- Need a **share-of-preference simulator** to predict choice under any scenario.
- Bundle / tier composition decisions.

### Design constraints

- **Attributes:** cap at 6 (≤ 8). Beyond that, respondents satisfice.
- **Levels per attribute:** 3–5.
- **Tasks per respondent:** 8–12.
- **Alternatives per task:** 3 profiles + None.
- **None option:** include to recover non-buyers.
- **No dominant attribute:** if price > all other attributes combined in importance, the design is broken — re-examine.

### Outputs

- **Attribute importance:** % of total preference variance per attribute.
- **Level part-worths:** utility delta within an attribute.
- **Willingness-to-pay per feature:** utility delta converted via the price coefficient.
- **Share-of-preference simulator:** plug in any scenario (your offer + competitor offers), read predicted share.

### CBC strengths and limits

- **Good for:** complex pricing + feature decisions; head-to-head competitive simulation.
- **Weak for:** new categories with no clear attributes; > 8 attributes (cognitive load).
- **Pitfall:** the "None" share rarely matches real-world non-buyer rates. Predicted share is **relative**, not absolute.

## MaxDiff (Best-Worst Scaling)

Ask respondents to pick the **most** and **least** important item from successive small subsets. Output: interval-scaled importance scores, free of scale-use bias.

### When to use

- Prioritize a list of 8–25 features / claims / benefits / values.
- Choose which 2–3 messages to lead with.
- Pick the right items for a typing tool or claim test.

### Why MaxDiff beats "rate each on 1–5"

- Likert grids suffer from **scale-use bias** (some respondents rate everything 4 / 5; others avoid extremes).
- MaxDiff forces trade-off, which is what buyers actually do.
- Output is interval-scaled, so a 10-point gap means the same thing anywhere on the scale.

### Pitfalls

- **Item list quality is the ceiling.** Garbage in → false hierarchy.
- Items must be **parallel in grammar** and **comparable in granularity**.
- MaxDiff reveals **relative importance**, not absolute willingness-to-pay. Pair with CBC if you need dollar values.
- **Importance ≠ delivery.** Pair with delivery scores from a U&A or driver matrix.

## Common pricing-research anti-patterns

- **Asking "what would you pay for this?"** — open-ended pricing questions produce noise; people don't know.
- **Anchoring before measuring** — showing a price in the stem destroys the read.
- **Stated intent → revenue forecast** without calibration — over-states by a known fudge factor (category-dependent).
- **Single-point reads** — always plot the curve; round-number effects and non-linearities are common.
- **Ignoring competitor price** — a price set without reference to alternatives ignores the choice context.
- **Reading the average** — pricing is segment-driven; always read by segment / behavior tier.
- **"The conjoint says raise prices by 12%"** — conjoint informs; finance / commercial decide. The model is one input.

## Handoff

- Pricing **frame** (research output, evidence, bands, simulator) → `product-manager`'s `pricing-frame.md`.
- Pricing **decision** (the price we set / change) → finance + commercial + sales + product-manager together. The market-researcher's seat is at the table, not in the chair.
