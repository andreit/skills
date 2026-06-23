# Anti-patterns — common failure modes

A taxonomy of the most common ways market research goes wrong, with fixes. Use as a self-critique checklist and as a peer-review prompt.

---

## Briefing & design

### "Just go and find out what customers want."

- **Why it fails:** no decision; no business question; no kill criterion.
- **Fix:** refuse to field without a brief that names the decision the research will inform.

### "Validation" research

- **Why it fails:** the question is rigged to confirm a foregone conclusion; no result would change behavior.
- **Fix:** pre-commit a kill criterion in the brief. Refuse studies where the answer can't move the decision.

### Method picked before the question is clear

- **Why it fails:** the method drives what gets asked; if the question evolves, the method may be wrong.
- **Fix:** clarify the question with 5 Whys before picking method; consult `methods.md`.

### Survey with no pilot

- **Why it fails:** ambiguous questions surface only in the field; once full sample is in, you can't fix them.
- **Fix:** pilot n ≥ 20–30; review open-ends for misinterpretation; iterate.

### Brief with no kill criterion

- **Why it fails:** every result becomes a "validation"; no rule for when to stop.
- **Fix:** pre-register what would invalidate the bet, by metric and threshold.

## Sampling

### "Just do 100"

- **Why it fails:** fine for a directional total read; useless for any cut.
- **Fix:** size by the smallest meaningful subgroup, not by total.

### Sample of the CEO's spouse / 5 friends / Slack channel

- **Why it fails:** convenience sample, no frame, no quotas, severe selection bias.
- **Fix:** define the frame and recruit against it; never confuse engagement with representativeness.

### Subgroup reads on n < 100

- **Why it fails:** confidence intervals so wide as to be useless; noise looks like signal.
- **Fix:** boost the cell and weight back, or refuse to read the subgroup.

### Single panel source, no quality controls

- **Why it fails:** panel quality varies hugely; speeders, bots, professional respondents skew results.
- **Fix:** attention checks, speeder removal, straight-line detection, duplicate detection. Document removals.

### Weighting away half the sample

- **Why it fails:** heavy weighting amplifies a few cells' views; effective n drops below what's claimed.
- **Fix:** report design effect and effective sample size; set targets *before* fielding.

## Question wording

See `bias.md` for the full taxonomy. Most common:

- Leading ("Don't you agree …?").
- Double-barreled ("Rate quality and value").
- Loaded ("the amazing new feature").
- Ambiguous quantifiers ("often / sometimes").
- Missing DK / PNS on attitudinals.
- Inconsistent scale anchors.

Run `scripts/survey-check.sh`.

## Analysis

### P-hacking on crosstabs

- **Why it fails:** 30 tests at p < 0.05 yields ~1.5 false positives by chance. Reporting them creates fake findings.
- **Fix:** pre-register the cuts and the tests in the brief. Apply multiple-comparison correction.

### Storytelling — one anecdote dressed as a finding

- **Why it fails:** a single quote can't bear the weight of a population claim.
- **Fix:** triangulate. A finding is what *multiple* sources (qual + quant + secondary) agree on.

### Quote dumps in qualitative

- **Why it fails:** a slide of unanchored verbatims is unsynthesized data, not insight.
- **Fix:** synthesize themes; quote in proportion to theme strength.

### Confusing significance with importance

- **Why it fails:** a 0.4-point shift on a 5-pt scale can be "significant" at n = 5000 and commercially meaningless.
- **Fix:** report effect size alongside significance; ask "would we act differently if this were 0.2 vs 0.6?".

### Reading averages, ignoring segments

- **Why it fails:** the average is often nobody's experience.
- **Fix:** always read cuts before claiming an aggregate finding.

### Survivorship bias

- **Why it fails:** studying only customers (or only winners) and inferring why others lost.
- **Fix:** include lapsed users / non-customers / churned customers in the frame.

### Trend declared from a single wave delta

- **Why it fails:** waves move; a single move can be noise.
- **Fix:** require 2 consecutive waves directionally consistent + statistically significant.

## NPS / brand-tracker specific

### NPS as a vanity number

- **Why it fails:** NPS without retention is theatre. A rising NPS with flat retention = measurement artifact or detractor self-selection.
- **Fix:** pair NPS with retention, repeat-purchase, referral-rate.

### Changing the NPS question wording across waves

- **Why it fails:** any change resets the trend.
- **Fix:** lock canonical wording; document any change explicitly.

### Cross-country NPS comparison without cultural adjustment

- **Why it fails:** scale-use bias is real and predictable (East Asian markets cluster low; Latin American markets cluster high).
- **Fix:** compare *direction of change* across markets, not absolute scores.

## Pricing-research specific

### Open-ended "what would you pay?"

- **Why it fails:** people don't know.
- **Fix:** use VW (new), Gabor-Granger (known), or conjoint (multi-attribute).

### Anchoring before measuring

- **Why it fails:** showing a price in the stem destroys the read.
- **Fix:** never anchor before the four PSM questions or before the ladder is presented.

### Conjoint with 15 attributes

- **Why it fails:** respondents satisfice; utilities degrade.
- **Fix:** cap at 6 attributes; ≤ 8 absolute max; consolidate or prune.

### "The conjoint says raise prices by 12%"

- **Why it fails:** conjoint informs; finance + commercial + product decide.
- **Fix:** report as evidence + simulator; pair with retention / churn / competitive context before any price move.

## Sizing-specific

### "If every dentist bought one"

- **Why it fails:** no penetration discount; ignores realistic ceiling.
- **Fix:** apply penetration ceilings; cite category-relevant adoption curves.

### Single-source TAM

- **Why it fails:** one analyst's definition treated as fact; no triangulation.
- **Fix:** run at least two approaches (top-down + bottom-up); document gaps.

### Mixing geographies / time periods

- **Why it fails:** US-only source × global price; 2019 base × 2025 price.
- **Fix:** every number gets a geo + date stamp.

## Reporting

### Methodology before findings

- **Why it fails:** readers stop reading; the answer is buried.
- **Fix:** management summary first; methodology in the appendix.

### No so-what

- **Why it fails:** charts without implications are data, not research.
- **Fix:** every chart and every finding ends with a so-what sentence.

### Recommendations as paragraphs

- **Why it fails:** no owner, no by-when, no accountability.
- **Fix:** table format with owner, effort, confidence, by-when.

### No limitations

- **Why it fails:** invites legitimate skepticism; signals naivety or dishonesty.
- **Fix:** always include limitations. Always.

## Boundary anti-patterns (skills overlap)

### Doing PM's job

- **Symptom:** the report ends with strategic recommendations, OKRs, prioritized backlog, or a product vision.
- **Fix:** stop at the *implication for product*. Hand off to `product-strategy`. Don't write the strategy.

### Doing PO's job

- **Symptom:** the report contains user stories, acceptance criteria, or sprint plans.
- **Fix:** hand off to `product-backlog`. Findings ≠ backlog items.

### Doing BI's job

- **Symptom:** the deliverable is a dashboard, an event-tracking spec, or a SQL query.
- **Fix:** market research designs and analyzes studies. BI / analytics-engineering / data-engineering builds dashboards and pipelines. Refer.

### Doing data-science's job

- **Symptom:** the deliverable is a predictive model deployed in production, MMM, attribution modeling, or in-market experimentation infrastructure.
- **Fix:** market research informs these workstreams. Production modeling belongs to data-science / analytics-engineering.

### Mimicking academic research

- **Symptom:** the brief asks for IRB approval, p-values to 4 decimals, and a literature review.
- **Fix:** academic research has different standards and incentives. Refer if the work is genuinely academic; otherwise re-scope to a commercial deliverable.

## Ethical anti-patterns

- **Sugging** — selling under the guise of research. Forbidden.
- **Frugging** — fundraising under the guise of research. Forbidden.
- **Sharing panelist identities** with the sponsor. Forbidden.
- **Using research participants for sales follow-up** without explicit downstream consent. Forbidden.
- **Coercive honoraria** that exploit economically vulnerable populations. Forbidden.
- **Studies of children without parental consent.** Forbidden.
- **Sensitive-topic studies with no signposting / aftercare.** Negligent.

See `ethics.md`.
