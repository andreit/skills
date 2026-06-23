# Segmentation plan — <market>

**Business question:** <…>
**Decision to inform:** <…>
**Brief:** <link to research-brief.md>
**Type of segmentation:** Needs-based · Behavioral · Attitudinal · Occasion-based · Hybrid
**Method:** K-means cluster · Latent Class Analysis (LCA) · Hierarchical · Other
**Sample size:** n = <800–2000 typical for a robust segmentation>
**Typing tool:** Yes — short-form (~10 questions) for ops use

---

A segmentation is only useful if (a) the segments are **distinct** (different on the basis vars), (b) **identifiable** in the wild (a typing tool exists), (c) **substantial** (each segment is big enough to matter), (d) **actionable** (you can do something different for each), and (e) **stable** (replicates across time / sub-samples). See `references/segmentation.md`.

---

## Basis variables (what drives the cluster)

The segmentation will cluster on:

- <Needs / attitudes statements — 15–25 items, balanced Likert>
- <Behaviors — frequency, channels, occasions>
- <Mindset / values items>

> **Do not cluster on demographics.** Demographics are *profiling* variables used to describe segments after the fact, not to create them.

## Profiling variables (descriptive only)

- Demographics: age, gender, income, region, household, life-stage.
- Behavioral: brand usage, frequency, spend.
- Brand: awareness, consideration, preference for in-category brands.
- Channel / media: where they discover, where they buy, how they share.
- Open-ends: in their own words.

## Method choice

| Method | When to pick | Trade-offs |
|---|---|---|
| **K-means** | Many basis vars, continuous-ish, simple interpretability | Sensitive to scaling, k chosen heuristically, hard boundaries |
| **Latent Class (LCA)** | Categorical / ordinal basis, probabilistic membership, formal model fit | Heavier compute, model-selection nuance |
| **Hierarchical** | Smaller n, dendrogram useful for explanation | Doesn't scale, no probabilistic membership |
| **Hybrid (LCA → k-means seed)** | Best of both for medium n | Complexity |

**Choice:** <…> — **rationale:** <…>

## Solution-selection criteria

- Number of segments: 4–7 is the sweet spot for actionability (≤ 3 = too coarse, ≥ 8 = ops can't manage).
- Smallest segment ≥ 8–10% of the market (substantial).
- Statistical fit: BIC / silhouette / log-likelihood for the chosen method.
- **Replication test:** split sample in half, re-cluster, compare assignments.

## Typing tool design

Produce a **~10-question short form** that classifies a new respondent into the correct segment with ≥ 75% accuracy. This is what makes segmentation operational — sales / marketing / product can deploy it in CRM, intake forms, surveys.

| Tool variable | From basis var | Predictive power |
|---|---|---|
| <…> | <…> | <…> |

Validation: hold-out 20% of the sample; classify with the typing tool; measure hit-rate against full-instrument assignment.

## Profiling output

For each segment, deliver a **persona card**:

- Name (memorable, not condescending — avoid "Lazy Larry").
- Size (% of population + estimated population count).
- Demographic profile.
- Behavioral profile.
- Brand relationships.
- Top 3 needs / drivers.
- Top 3 frustrations / barriers.
- One representative verbatim.
- Implication for product / brand / pricing / channel.

## Activation plan

- **Product:** which segments to prioritize / de-prioritize.
- **Brand:** messaging hooks per segment.
- **Channel:** where to reach each segment.
- **Pricing:** willingness-to-pay per segment.
- **Sales:** how to qualify segment in-call.

## Handoff

- `product-strategy` → JTBD framing + opportunity assessment per prioritized segment.
- Marketing → messaging architecture per segment.
- Sales → typing tool integration in CRM / intake.

## Limitations

- <Sample frame, self-report, attitudinal stability over time, single-market-only, etc.>

## Open questions

- [ ] <…>
