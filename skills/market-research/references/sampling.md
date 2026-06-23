# Sampling — frames, sizes, quotas, weighting

Sample design is **the most common cause of indefensible research**. Get this wrong and even a perfect questionnaire produces noise. This file is the working playbook.

---

## The two big sampling families

| Family | Examples | When defensible |
|---|---|---|
| **Probability sampling** | Random digit dial (RDD), address-based sampling (ABS), random selection from a complete frame | Statistical inference to a defined population; gold standard for government / academic / political polling. Expensive and slow. |
| **Non-probability sampling** | Online panel, river sampling, intercept, social-media recruit, customer database, snowball | Standard for commercial market research. Defensible *only* with quotas + weighting + transparent caveats. Cannot claim true probabilistic inference. |

> Be honest about which family you're in. Most commercial CAWI is non-probability. Don't quote a "margin of error" without noting the non-probability caveat.

## Defining the sampling frame

A sampling frame is the **operational list** of who *could* be sampled. Common frames:

- **General-population online panel** — broad reach, must be quota-managed.
- **Custom-recruited panel** — bespoke for niche audiences (e.g. medical specialists, IT decision-makers).
- **Customer database** — strong relevance, weak generalizability (only your customers).
- **Intercept** (in-aisle, on-site, in-app) — moment-of-truth context, but skewed to high-activity users.
- **River** — visitors to participating sites at the moment they're invited; broad but variable quality.
- **Social media / open recruit** — fast, free, biased toward your audience.

For every study, declare the frame in the brief and note its known biases.

## Sample size — the working formulas

For a proportion at the population level (large / unknown population):

```
n = z² × p × (1 - p) / e²
```

Where:
- `z` = z-score for the confidence level (1.96 for 95%; 2.58 for 99%).
- `p` = expected proportion (use 0.5 for max variance / conservative).
- `e` = desired margin of error (e.g. 0.05 for ±5%).

Standard table at p = 0.5, 95% CL:

| Margin of error | Required n |
|---|---|
| ±3% | 1068 |
| ±5% | 385 |
| ±7% | 196 |
| ±10% | 96 |

Use `scripts/sample-size.py` to compute precisely (with finite-population correction).

### Finite-population correction (FPC)

When the population is small (≤ ~20,000), apply FPC:

```
n_fpc = n_inf / (1 + ((n_inf - 1) / N))
```

For N = 50,000 and target ±5%, FPC reduces n from 385 → 382 (small impact). For N = 1,000 and target ±5%, FPC reduces n from 385 → 278 (large impact).

### Subgroup minimums (the killer of segmentation studies)

You need **sample inside every segment you want to read separately**. Rules of thumb:

| Subgroup read | Minimum n |
|---|---|
| Directional only | 50 |
| Comparable to others | 100 |
| Stable for segmentation profiling | 200 |
| Stable for conjoint utilities | 300 |
| Stable for latent class | 400+ |

If you have 5 segments and want each at n ≥ 200, you need a total achieved sample of ≥ 1000 (possibly more if natural incidence is uneven — *boost* small segments).

### Sample-size pitfalls

- **"Just do 100"** — fine for a directional read on the total, useless for any cut.
- **Adding 50 more to a finished study** — sample-mix effects make this dangerous; if you must boost, boost a cell and weight back.
- **Reading a tiny subgroup (n = 27)** — flag the n on every chart; refuse to draw a conclusion.

## Quotas

Quotas are caps you place on the recruit so the achieved sample matches a target distribution. Common variables:

- Age (deciles or 5-year bands).
- Gender.
- Region.
- Category usage / behavior.
- Brand usage (often interlocked with category).

**Hard vs soft quotas:** hard quotas terminate over-fills; soft quotas slow them. Hard quotas are cleaner but can lengthen field.

**Interlocked quotas:** cells defined by 2+ variables simultaneously (e.g. "Women 25–34 in the West"). Required when the marginal distributions don't capture the structure you need.

## Weighting

After fielding, weight to fix distributions that didn't quite hit target.

| Method | When |
|---|---|
| **Cell weighting (post-stratification)** | Interlocked targets available; cells are well-populated |
| **Rim / raking (iterative proportional fitting)** | Multiple marginals, not enough cell density |
| **Propensity weighting** | Non-probability panels matched to a probabilistic benchmark |

**Discipline:**

- Set the target distribution **before** fielding (in the brief). Don't invent it post-hoc.
- Report **weight efficiency** (the design effect, `deff`) and **effective sample size** (`n_eff = n / deff`). If weighting drops `n_eff` below your target, your significance reads are over-stated.
- Don't weight more than necessary. Heavy weighting amplifies the views of small cells.

## Incidence & over-recruit

- **Incidence:** the % of the frame that qualifies. Affects cost and field length linearly.
- **Over-recruit:** 10–20% buffer above target n to absorb screen-outs, quality drops, no-shows (qual).

## Panel quality controls

- Attention checks (e.g. "select 'Strongly agree' to show you're reading").
- Speeder removal (drop the bottom 5–10% by completion time).
- Straight-line response detection (same answer down a grid).
- Open-end quality screen (random text / one-character answers).
- Duplicate detection (IP / device / panelist ID).
- Bot screening (CAPTCHA, behavioral signals).
- Geo-validation.

Document removals transparently in the methodology appendix.

## The non-probability caveat (always disclose)

> *"Sample sourced from an online panel; results are quota-controlled and weighted to category targets but are not a probability sample. Margin of error is reported as a directional indicator only."*

Use language like this. The reader who knows statistics will respect you; the reader who doesn't won't notice. Both are fine.

## Sample size for qualitative

- **IDIs:** 8–12 per segment is the conventional "saturation" point.
- **FGDs:** 4–6 groups per segment / market.
- **Ethnography:** 6–15 households / sites.
- **Diary studies:** 20–60 participants over 1–4 weeks.

Saturation rule: stop when the next interview adds no new themes (track this explicitly; don't just stop at n = 8 because the budget said so).
