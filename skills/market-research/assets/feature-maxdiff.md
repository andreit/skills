# MaxDiff — <feature list>

**Business question:** Which features matter most to buyers? Which should we build / lead with / drop?
**Decision to inform:** Feature roadmap prioritization, messaging hierarchy, claim selection, naming
**Brief:** <link to research-brief.md>
**Sample size:** n = <300+ for the full list; ≥ 500 if reading by segment>
**Mode:** CAWI

---

MaxDiff (Best-Worst Scaling) asks respondents to choose the **most** and **least** important item from successive small subsets. Output: an interval-scaled importance score per item, free of the scale-use bias of Likert grids. Better than "rate each of these 1–5" because it forces trade-off. See `references/pricing.md`.

---

## Item list

> 8–25 items is the comfort zone. ≥ 30 fatigues respondents; < 8 doesn't justify the technique.

| # | Item | Short label (for the choice task) |
|---|---|---|
| 1 | <Feature / claim / benefit> | <short label> |
| 2 | <…> | <…> |
| 3 | <…> | <…> |
| … | <…> | <…> |

### Writing rules

- Items must be **parallel in grammar** (all verbs, or all nouns, or all benefits).
- Items must be **mutually independent** (one item per concept; no compound items).
- Items must be **clearly distinct** (no near-duplicates).
- Items must be **comparable in granularity** (don't mix "fast checkout" with "trust").

## Task design

- **Tasks per respondent:** typically `(items × K) / 4`, where K = number of times each item should appear (≥ 3). For 16 items, ~12 tasks of 4 items each.
- **Items per task:** 4 (most common) or 5.
- **Block / version balance:** ensure every item appears equally often and pairs equally often across respondents.

## Question stem

> "Of the items below, which is **most important** to you when <buying / choosing> <category>? Which is **least important**?"

Render as a clean, scannable list. No more than 4–5 items per task.

## Estimation

- **Model:** Hierarchical Bayes (HB) for individual-level scores (preferred) or aggregate count analysis for first reads.
- **Validation:** holdout-task hit rate ≥ 60% (random with 4 items, best+worst = ~6%).
- **Diagnostics:** RLH (root likelihood) ≥ 0.50 typical.

## Read-out

- **Mean importance score per item**, rescaled to sum to 100 across all items (so the *relative* importance reads naturally).
- **Top-3-share** per item (% for whom the item is in their top 3).
- **Segment-level scores** (require n ≥ 200 per segment for stable scores).
- **Latent class** *(optional)* — discover preference segments based on importance patterns.

## Pre-registered decision rule

- **Top-tier features** (ship / lead with): items in the top quartile of importance AND ≥ <X%> top-3-share.
- **Mid-tier features**: items in 25th–75th percentile.
- **Drop or defer**: items in the bottom quartile AND no segment where they enter the top quartile.

## Cuts to plan

- Total category buyers.
- Priority segments (≥ n 200).
- Brand-loyal vs switchers.
- Heavy vs medium vs light users.
- Adopter type (early / mainstream / late).

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <Feature X scores highest> | Lead the value proposition with it; verify it's the lead claim in messaging. | product-strategy / marketing |
| <Feature Y scores in bottom quartile> | De-prioritize on roadmap; remove from messaging. | product-strategy |
| <Feature Z scores high in one segment only> | Segmented offer / variant opportunity. | product-strategy / segmentation |

## Limitations

- MaxDiff reveals **relative importance**, not absolute willingness-to-pay. For dollar value of features, run a CBC conjoint.
- Item-list quality is the ceiling. Garbage-in → false hierarchy.
- Importance ≠ delivery. A feature can be important *and* well-delivered (maintain) or important *and* poorly delivered (priority gap). Pair with delivery scores from a U&A or driver matrix.

## Open questions

- [ ] <…>
