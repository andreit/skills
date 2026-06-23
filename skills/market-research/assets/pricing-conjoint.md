# Pricing — Choice-based conjoint (CBC) — <product>

**Business question:** Which combination of features and price wins share against alternatives? What's the value of each feature?
**Decision to inform:** Bundle / tier composition, list price, feature prioritization, share-of-preference simulator
**Brief:** <link to research-brief.md>
**Method:** Choice-based conjoint (CBC) · Adaptive CBC · MaxDiff for ranking only (see `feature-maxdiff.md`)
**Sample size:** n = <500–1000 typical; require ≥ 300 per segment for stable utilities>
**Mode:** CAWI

---

CBC asks respondents to make repeated **trade-off choices** between product profiles. From these choices, we estimate **part-worth utilities** for every level of every attribute (including price). Output: a **share-of-preference simulator** to predict choice under any combination of features / prices / competitor responses. See `references/pricing.md`.

---

## Attribute / level design

> Cap attributes at **6 (≤8)** and levels at **3–5 per attribute** to keep cognitive load manageable.

| # | Attribute | Levels |
|---|---|---|
| 1 | Price | $ <low>, $ <mid>, $ <mid-2>, $ <high> |
| 2 | <Feature attribute> | <Level a>, <Level b>, <Level c> |
| 3 | <Feature attribute> | <Level a>, <Level b>, <Level c> |
| 4 | <Brand> | <Brand A>, <Brand B>, <Brand C>, <Brand D> |
| 5 | <Service / SLA> | <Level a>, <Level b>, <Level c> |
| 6 | <Channel / format> | <Level a>, <Level b>, <Level c> |

### Attribute design rules

- **No dominant attribute.** If price > all others combined in importance, the design is broken.
- **No prohibited pairs unless commercially impossible.** Excessive prohibitions inflate utility error.
- **Brand attribute is optional but powerful.** Including brand reveals brand premium; excluding it isolates feature value.
- **None option:** include "None of these" in every task to recover non-buyers.

## Task design

- **Tasks per respondent:** 8–12 (10 is typical).
- **Alternatives per task:** 3 product profiles + None.
- **Design type:** Balanced overlap or random.
- **Holdout tasks:** 2 fixed holdouts (not used in utility estimation) to validate simulator accuracy.

## Question stem

> "Imagine you are <buying / choosing> <category> today. Which of the following would you choose? If you would not choose any, select 'None of these'."

Render each profile as a clean comparison table. Use icons or short labels to reduce reading load.

## Estimation

- **Model:** Hierarchical Bayes (HB) for individual-level utilities (preferred) or aggregate logit for first reads.
- **Validation:** holdout-task hit rate ≥ 70% (random = 25% with 4 choices).
- **Diagnostics:** RLH (root likelihood) ≥ 0.50 typical for HB.

## Read-out

- **Attribute importance:** % range of utilities per attribute (sums to 100%). Tells which attribute drives choice the most.
- **Level part-worths:** utility delta per level within an attribute. Tells which specific feature changes matter.
- **Willingness-to-pay per feature:** convert utility deltas to dollar values via the price coefficient.
- **Share-of-preference simulator:** specify a scenario (you + competitors) and read predicted share.

## Scenarios to simulate (pre-plan)

| Scenario | Our offer | Competitor offers | Predicted share |
|---|---|---|---|
| Status quo | <…> | <…> | <%> |
| Our planned launch | <…> | <…> | <%> |
| Competitor responds | <…> | <…> | <%> |
| Premium tier | <…> | <…> | <%> |
| Value tier | <…> | <…> | <%> |

## Cuts to plan

- Total category.
- Priority segments (require n ≥ 300 per segment for stable utilities).
- Brand-loyal vs switchers.
- Channel.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | product-strategy / pricing |

## Limitations

- Conjoint measures **trade-offs in a stated-preference context** — not real purchases. Apply category-specific calibration if available.
- Number-of-alternatives effect: real shelves have more alternatives than the task; predicted share is *relative*, not absolute.
- A "None" share that's much higher than real-world non-buyer rates indicates the configurations are unattractive — re-examine attribute levels.
- Feature lift estimates assume the feature is **explained the same way at the point of purchase**. If real-world communication is weaker, the lift overestimates.

## Open questions

- [ ] <…>
