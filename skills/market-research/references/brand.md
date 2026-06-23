# Brand — equity, funnel, tracker, NPS

Brand research measures the **perception of the brand** in the market, separate from product, price, or current-period sales. The canonical frameworks are Aaker's brand equity, Keller's CBBE, and the marketing funnel. NPS (Reichheld) is the single most-deployed metric. This file is the working reference.

---

## What "brand" measures

Brand metrics fall into four buckets:

1. **Awareness** — do they know you exist?
2. **Funnel progression** — familiarity → consideration → preference → trial → repeat.
3. **Equity / image** — what associations / attributes does the brand own?
4. **Advocacy / loyalty** — would they recommend? Do they repeat?

A complete brand-tracker design covers all four. See `assets/brand-tracker.md`.

## The brand funnel

| Stage | Question | Scale |
|---|---|---|
| **Unaided awareness** | "When you think of <category>, what brands come to mind?" | Open-end → coded |
| **Aided awareness** | "Which of the following have you heard of?" | Multi-select |
| **Familiarity** | "How familiar are you with each?" | 1–5 grid |
| **Consideration** | "Which would you consider for your next <purchase>?" | Multi-select |
| **Preference** | "If you had to choose one, which would it be?" | Single-select |
| **Trial / past usage** | "Which have you <used / bought> in the past <window>?" | Multi-select |
| **Repeat / current usage** | "Which do you currently <use / buy>?" | Multi-select |
| **Advocacy (NPS)** | "How likely are you to recommend?" | 0–10 |

### Funnel diagnostics

Track stage-to-stage conversion. Common patterns:

- **Awareness leak**: unaided << aided. Brand is recognized but not top-of-mind. Investment in distinctive memory structures (Byron Sharp).
- **Familiarity leak**: aware but not familiar. Awareness is shallow; deeper exposure required.
- **Consideration leak**: familiar but not considered. Differentiation / category-fit issue.
- **Preference leak**: considered but not preferred. Value-prop or proof issue.
- **Trial leak**: preferred but not tried. Availability / friction / pricing.
- **Repeat leak**: tried but not repeated. Product or expectation mismatch.

Each leak points to a different intervention.

## Brand equity — the dimensions

### Aaker (1991)

- **Brand awareness** (recognition + recall).
- **Brand associations** (attributes + benefits + emotions).
- **Perceived quality**.
- **Brand loyalty** (behavioral + attitudinal).
- **Other proprietary assets** (patents, channels, partnerships).

### Keller — Customer-Based Brand Equity (CBBE) pyramid

Four levels, bottom-up:

1. **Salience** — who are you? (awareness, depth, breadth).
2. **Performance / Imagery** — what are you? (functional + symbolic associations).
3. **Judgments / Feelings** — what about you? (quality, credibility, consideration, superiority + warmth, fun, excitement, security, social approval, self-respect).
4. **Resonance** — what about you and me? (loyalty, attachment, community, engagement).

### Operational item set

A balanced equity item set asks agreement (5-pt Likert) for each priority brand:

- "<Brand> is a brand I trust."
- "<Brand> is for people like me."
- "<Brand> is high quality."
- "<Brand> is innovative."
- "<Brand> is worth what I pay for it."
- "<Brand> stands for something I agree with."
- "<Brand> would be missed if it disappeared tomorrow." *(consequentiality)*

## NPS — what it is and what it isn't

**Net Promoter Score** (Reichheld, 2003):

- One question: "How likely are you to recommend <brand> to a friend or colleague?" (0–10).
- Score = % Promoters (9–10) − % Detractors (0–6).
- Range: −100 to +100.
- Passives (7–8) excluded.

### What NPS is good for

- Single, comparable, easy-to-explain metric.
- Tracking trend in advocacy intent over time (relationship NPS).
- Triggered moment-of-truth diagnostics (transactional NPS — post-event).
- Driver analysis when paired with an open-end "why" question.

### What NPS is not good for

- A **prediction of growth** without other context (the original Reichheld claim has been contested; treat NPS as a brand-health metric, not a growth forecast).
- **Cross-country comparison** without acknowledging culture-driven scale-use bias.
- **Subgroup reads** below n ≈ 200 — the −100..+100 range is noisy on small samples.
- **A substitute for retention** — measure both.

### NPS hygiene

- **Same wording every wave** ("How likely are you to recommend <brand>?" — no variations).
- **Same 0–10 scale, anchored** at "not at all likely" and "extremely likely".
- **Open-end "why"** asked immediately after.
- **Throttle** transactional NPS triggers (max 1 / customer / 30 days across all sources).
- **Close the loop** — outreach to detractors; activation of promoters.

## CSAT and CES (companions to NPS)

| Metric | Question | Scale | Use case |
|---|---|---|---|
| **CSAT** | "Overall, how satisfied were you with <experience>?" | 1–5 | Moment satisfaction |
| **CES** (Customer Effort Score) | "<Brand> made it easy to <handle my issue>." | 1–7 agreement | Friction / process diagnostics |

NPS measures *loyalty / advocacy*. CSAT measures *moment satisfaction*. CES measures *friction*. They are not interchangeable.

See `assets/nps-csat-program.md` for the full program template.

## Brand tracker design

The canonical brand tracker:

- **Wave cadence:** quarterly is standard; bi-annual works for stable categories; monthly for high-velocity markets.
- **Sample per wave:** 300–500 per market (≥ 200 per priority segment).
- **Quotas:** age × gender × region × category usage (matched to category universe).
- **Weighting:** to category universe; report weight efficiency.
- **Stability rules:** never change wording, order, scale, or panel source between waves without explicit documentation. Trend integrity > wave-on-wave optimization.

See `assets/brand-tracker.md` for the template.

## Significance testing on funnel and NPS

- Use a **two-proportion z-test** for binary funnel metrics (awareness, consideration, etc.) wave-over-wave or brand-over-brand.
- For NPS, the standard error is `sqrt((1 - NPS²/10000) / n)` × 100 (approximation). Use this for confidence intervals; for differences, use a difference-of-proportions test on Promoter % and Detractor % independently.
- Mark significance at 95% CL.
- Do **not** declare a "trend" from a single wave-over-wave shift; require ≥ 2 consecutive waves directionally consistent + significant.

## Brand strategy implications (handoff to `product-strategy`)

| Pattern in the tracker | Implication |
|---|---|
| Awareness ↑, consideration flat | Top-of-funnel works; mid-funnel needs help. |
| Consideration ↑, preference flat | Differentiation or category-positioning weak → revisit `product-strategy/assets/positioning.md`. |
| Preference ↑, trial flat | Distribution / availability / friction → channel / sales. |
| Trial ↑, repeat ↓ | Product or value-for-money issue → product / pricing. |
| NPS ↑, repeat flat | Measurement artifact or detractor self-selection — investigate. |
| Equity dimension X declining | Brand-health intervention; messaging or proof-points needed. |
