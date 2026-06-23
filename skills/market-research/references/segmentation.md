# Segmentation — basis variables, methods, typing

A segmentation is **a hypothesis about how the market divides** into groups that are meaningfully different and worth treating differently. Most segmentations fail not because the statistics were wrong but because the segments couldn't be **identified in the wild**, weren't **acted on**, or didn't **persist** beyond the launch deck. This file is the working playbook.

---

## What makes a good segmentation

A useful segmentation is **DISA-S**:

1. **D**istinct — segments differ on the basis variables.
2. **I**dentifiable — you can classify a new respondent into a segment (typing tool).
3. **S**ubstantial — each segment is big enough to matter (rule of thumb: ≥ 8–10% of the population).
4. **A**ctionable — you can do something different per segment (product, message, channel, price).
5. **S**table — replicates across sub-samples and time waves.

If you can't deliver all five, you've built a chart, not a strategy.

## Basis vs profiling variables

| Variable type | Used for | Examples |
|---|---|---|
| **Basis variables** | Building the clusters | Needs / attitudes statements, behaviors, occasions, mindset items |
| **Profiling variables** | Describing the clusters | Demographics, brand usage, media consumption, channel preference |

**Critical rule:** never cluster on demographics. Demographic-based segments are easy to identify but rarely DISA-S. Cluster on what makes people different in the category; *describe* with demographics.

## Segmentation types

| Type | Basis | When to use |
|---|---|---|
| **Needs-based** | What people want from the category | Most product / messaging segmentations |
| **Behavioral** | What people do (frequency, occasion, channel, basket) | Activation segmentations; programmatic targeting |
| **Attitudinal / psychographic** | Beliefs, values, mindset | Brand / lifestyle segmentations |
| **Occasion-based** | When / why / where the category is used | Activation; messaging by moment |
| **Hybrid** | Combination of the above | Most real-world segmentations are hybrid |

## Method choice

| Method | When | Trade-offs |
|---|---|---|
| **K-means** | Many basis vars; continuous-ish; need fast iteration | Sensitive to scaling; arbitrary k; hard boundaries |
| **Latent Class Analysis (LCA)** | Categorical / ordinal basis; probabilistic membership | More compute; model-fit nuance; more defensible |
| **Hierarchical clustering** | Smaller n; explanatory dendrogram | Doesn't scale; no probabilistic membership |
| **Hybrid LCA → k-means seed** | Larger n with LCA-style structure | Complexity; vendor-dependent |
| **Convex / kernel methods** | Non-linear separation | Rarely needed in consumer research; hard to communicate |

## Solution selection — how many segments?

The "right" k is the one that is most actionable, not the one with the lowest statistical fit. Practical guidance:

- 3 segments = often too coarse to drive action.
- 4–7 segments = sweet spot for most consumer studies.
- 8+ segments = operations can't tell them apart in practice.

Fit metrics support the choice but rarely determine it:

- **K-means:** elbow method, silhouette coefficient, gap statistic, replicability across sub-samples.
- **LCA:** BIC (Bayesian Information Criterion), entropy (≥ 0.80 for clean segments), log-likelihood.

Always run a **replication test**: split the sample in half, re-cluster each half, compare the segment assignments. Stable solutions replicate.

## Building the typing tool

The typing tool is what makes the segmentation operational — sales, marketing, product can deploy it in CRM, intake forms, surveys.

### Goal

Classify a new respondent into the correct segment with **≥ 75% accuracy** using **≤ 10 questions** (often ≤ 7 for digital surveys).

### Approach

1. From the basis variables, identify the items with the highest **predictive power** (regression coefficient, random-forest feature importance, decision-tree splits) for segment assignment.
2. Pick the smallest item set that hits the accuracy target.
3. Build a scoring algorithm — typically a tree or a small logistic-regression / scoring model.
4. Validate on a hold-out 20% of the original sample (not used in training).
5. Document the typing tool as a stand-alone artifact: questions, scoring rules, expected accuracy by segment.

### Common typing-tool pitfalls

- **Overfitting** — typing tool nails the original sample but fails on new data. Always hold out.
- **Sensitive items** — if the typing tool depends on income / political views / religion, deployment in real customer-facing surveys is restricted.
- **Negative-defined segments** — "Other" segments that are everyone who isn't anything else are hard to act on; re-examine.

## Persona cards

For each segment, deliver a memorable persona card (also called a "segment card" or "pen portrait"):

| Section | Content |
|---|---|
| Name | Memorable; **not condescending** ("Lazy Larry" disrespects respondents). |
| Size | % of population; estimated count if possible. |
| Demographic profile | Age, gender, income, region, household. |
| Behavioral profile | Category usage, brand mix, occasions, channels. |
| Brand relationships | Which brands they use, prefer, ignore. |
| Top 3 needs / drivers | The why. |
| Top 3 frustrations / barriers | What we have to fix. |
| Verbatim quote | One representative voice. |
| Activation implication | What we should do differently for this segment. |

## Activation — segmentation is a means to an end

A segmentation only earns its keep if downstream teams **change something** because of it:

- **Product:** which segments to prioritize / de-prioritize for the roadmap.
- **Brand / marketing:** messaging architecture per segment (one global story, segment-specific proof points).
- **Channel / media:** which channels reach which segments efficiently.
- **Pricing:** WTP per segment; tiered offers.
- **Sales:** typing tool integrated into CRM / qualification questions / discovery scripts.
- **CX:** prioritization of segment-specific friction.

Pre-bake an **activation plan** into the deliverables. A segmentation without an activation plan is a deck.

## Maintenance

- Re-run the segmentation every **2–3 years**, not annually (segments shouldn't churn that fast; if they do, the basis is too volatile).
- Re-validate the typing tool **annually** by classifying a fresh wave and reading segment distribution; drift signals real change or measurement drift.
- Avoid "evolving" a segmentation mid-flight — if the structure changes, you've broken the trend; document explicitly.

## Handoff

- `product-strategy` → JTBD framing per prioritized segment; opportunity assessment.
- Marketing → messaging architecture; channel plan.
- Sales → typing-tool integration; segment qualification.
- CX → segment-specific friction prioritization.
