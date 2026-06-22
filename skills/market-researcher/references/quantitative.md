# Quantitative — scales, statistics, cuts

Quantitative research answers *how many* and *how much*. Done well, it provides a defensible read on the population (or — for non-probability sampling — a quota-controlled approximation). Done poorly, it's confident noise. This file is the working reference for scale design, statistical reads, and crosstab discipline.

---

## Scale design

| Scale | Use | Notes |
|---|---|---|
| **Binary (yes / no)** | Behavior, recall, ownership | Cleanest; use when there's no in-between. |
| **5-point Likert** | Agreement, satisfaction, importance, appeal | The market-research default. Balanced anchors; neutral midpoint. |
| **7-point Likert** | When mid-fine discrimination matters | More variance available; older academic preference. |
| **10-point** | Likely to recommend, broad performance reads | Common in CX; harder to interpret a "7". |
| **NPS (0–10)** | Recommendation only | Reichheld convention. Don't confuse with general 0–10 scales. |
| **Semantic differential** | Brand image, personality | Bipolar adjective pairs (cold / warm, modern / traditional). |
| **Frequency (numeric)** | Behavior counts | Always numeric anchors; avoid "often / sometimes" verbal scales. |
| **MaxDiff / BWS** | Relative importance across many items | See `pricing.md`. Free of scale-use bias. |
| **Constant sum** | Allocate 100 points / dollars across options | Forces trade-off; good for budget allocation. |
| **Rank order** | Preference order over a small set | Don't use for > 7 items; respondents satisfice. |

### Scale-use discipline

- Pick **one scale** length per study (NPS aside).
- Balance positive and negative anchors (1–5 with 3 as neutral; not 1–5 with anchors "OK / Good / Great / Excellent / Outstanding").
- Use the **same anchor wording** across grids (don't switch "very" for "extremely").
- Offer **DK / N/A** on attitudinal items; don't force an opinion.

## Scale-use bias by culture

- **East Asian respondents** tend to use the midpoint more (avoid extremes).
- **Latin American respondents** tend to use extremes more.
- **Northern European respondents** trend muted.
- **Implication:** never compare absolute scale scores across countries without acknowledging this. NPS in Japan reads systematically lower than in Brazil for reasons that have nothing to do with the brand.

## Descriptive vs inferential statistics

| Type | What it does | Examples |
|---|---|---|
| **Descriptive** | Summarizes the achieved sample | Mean, median, mode, %, top-2-box, distribution |
| **Inferential** | Generalizes to the population | Confidence interval, significance test, regression |

Most market-research read-outs are descriptive with significance markers. Heavy inferential modeling (regression, SEM, latent class) belongs in segmentation, conjoint, driver analysis, and similar dedicated studies.

## Significance testing

The standard tests for market research:

- **Two-proportion z-test** — comparing two %s (most common: wave-over-wave, brand-A vs brand-B).
- **Two-sample t-test (or Welch)** — comparing two means on a scale.
- **Chi-square** — testing association between two categorical variables in a crosstab.
- **ANOVA / regression** — when you need to test multiple groups or model multiple factors.

### Significance pitfalls

- **Multiple comparisons** — running 30 tests, ~1.5 will be "significant" at p < 0.05 by chance. Apply Bonferroni / FDR correction, or pre-register the tests you'll run.
- **Statistical significance ≠ practical significance** — a 0.4-point shift on a 5-pt scale can be "significant" at n = 5000 and meaningless commercially.
- **Subgroup n** — significance reads on n < 100 are unstable; mark every chart with the n.
- **Weighted significance** — use the effective sample size (`n_eff`), not the raw n, when weighting is applied. Otherwise significance is over-stated.

## Crosstab / cut discipline

Pre-declare cuts in the brief. The standard set:

- **Total sample** (always).
- **Demographic cuts**: age band, gender, region, income, household.
- **Behavioral cuts**: category usage (heavy / medium / light), brand usage, lapsing.
- **Strategic cuts**: segment (if a segmentation exists), priority subgroup.
- **Mode / source cuts** (QA only): different panel sources should produce similar results; if not, investigate.

**Banner book:** the systematic crosstab document. Each column is a cut; each row is a question. Vendors deliver this as a spreadsheet or PDF.

### Cut anti-patterns

- **Reading every possible cross** post-hoc and reporting the "interesting" ones (p-hacking).
- **Pulling out a tiny subgroup** (n = 23) and naming a finding from it.
- **Re-naming an outlier** as "the future-of-the-category" without pre-registering.
- **Failing to test against the total** — a 60% on the cut means nothing without knowing total is 55%.

## Open-ends (verbatim) analysis

Even in quant studies, open-ends are the most actionable read-out. They are *qualitative-in-quant-clothes*.

- **Code** them into a stable taxonomy (start a-priori from the brief; add emergent codes).
- **Quantify the codes** (% mentioning each theme) — this is the legitimate quantification.
- **Quote in proportion** to theme prevalence.
- **Tools:** spreadsheet hand-coding, NLP-assisted coding, AI-assisted (with a human in the loop and a documented codebook).

## Driver analysis

When you have an outcome (NPS / satisfaction / preference) and a set of attribute scores, you can compute the **derived importance** of each attribute — the relationship between that attribute and the outcome.

Common methods:

- **Correlation / Pearson** — quickest; weak when attributes are correlated with each other.
- **Multiple regression** — accounts for inter-attribute correlation; reports standardized coefficients.
- **Shapley regression / dominance analysis** — better when attributes are highly correlated (the usual case); fairer attribution.
- **Random Forest / gradient boosting feature importance** — non-linear and interaction-aware; harder to communicate.

Pair derived importance with **stated importance** (asked directly). Disagreement is itself a finding:

- *Stated high, derived low* — claimed but doesn't actually move behavior (table-stakes or "hygiene").
- *Stated low, derived high* — moves behavior but customers can't articulate why (hidden driver).

## Reporting

- **Lead with the implication.** See `reporting.md`.
- **Chart-by-chart, one point per chart.** Title states the finding.
- **Always show n on every chart** (and effective sample size if weighted).
- **Mark significance** (deltas vs comparison group) clearly and consistently.
- **Show the question wording verbatim** in the chart footnote — readers need to interpret answers in context.
