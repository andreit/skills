# Sizing — TAM / SAM / SOM

Market sizing is one of the most often-requested and most often-fabricated deliverables. A defensible sizing is **transparent** (every number sourced), **bounded** (range, not a single guess), **triangulated** (multiple approaches converge), and **modest** (caveats stated). This file is the operating playbook.

---

## The three layers

| Term | Definition | Example for a B2B HR-tech SaaS |
|---|---|---|
| **TAM** — Total Addressable Market | Total revenue opportunity if 100% of an abstract universe bought | All HR-tech spend globally |
| **SAM** — Serviceable Addressable Market | TAM filtered to the segment you can serve (geo, size, language, regulation, channel) | English-speaking SMB HR-tech spend in North America + Europe |
| **SOM** — Serviceable Obtainable Market | SAM filtered to what you can realistically win in a defined horizon | 3-year obtainable share given your channel, sales capacity, and competition |

TAM is the headline; SAM is the prize; SOM is the plan. A board cares about SOM but the deck usually leads with TAM. Be honest about which is which.

## The three approaches (always triangulate)

### 1. Top-down (analyst / industry report)

Take a published category number (Mintel, Forrester, Gartner, IDC, Statista, IBISWorld), slice it down by segment / geo / sub-category to your SAM.

- **Pros:** fast, citable, defensible if the source is credible.
- **Cons:** category definitions vary; double-counting common; "global" numbers often hide methodology.

### 2. Bottom-up (units × price)

Count the addressable units (households, businesses, employees, devices, transactions) × an average revenue per unit.

- **Pros:** transparent, decomposable, easy to challenge assumptions.
- **Cons:** sensitive to assumptions about price and adoption.

### 3. Value-theory (value created × capturable share)

Estimate the dollar value the product creates (cost savings, revenue lift, risk reduction) × the % you can capture in pricing.

- **Pros:** ties sizing to value proposition; B2B-friendly.
- **Cons:** requires assumptions about per-customer value and pricing power.

**Discipline:** run at least two approaches. If they disagree by > 2x, surface the disagreement; do not average them mechanically.

## A worked example

> Sizing a SaaS for U.S. independent dentists at $200 / month per practice.

**Bottom-up:**
- U.S. dental practices (single-site, owner-operator): ~135,000 (ADA data).
- Of those, ~80% have basic IT (digital scheduling): 108,000.
- Of those, ~70% are likely buyers in 3 years (early + early-majority adopters): 75,600.
- Annual revenue: 75,600 × $200 × 12 = **$181M**.

**Top-down:**
- U.S. dental-practice-management-software market: ~$1.5B *(cite source + year)*.
- Independent / SMB share of that: ~25% = $375M.
- Sub-segment matching the product (scheduling + comms vs full PMS): ~50% of SMB = **$187M**.

The two approaches land within ~3% of each other. That's defensible.

If they had been $181M vs $1.2B, you would *not* split the difference. You would document the disagreement and dig into category definitions.

## The "if every dentist bought one" fallacy

The most common sizing failure is multiplying every member of a category by your full price, with no penetration discount.

- "There are 60M U.S. dogs × $50 / mo for our dog app = $36B TAM" — meaningless.
- Apply realistic penetration ceilings (most software hits 10–25% of the addressable category at maturity).
- Apply realistic price realization (discounts, churn, mix).

## Sourcing discipline

Every number in a sizing memo gets a citation:

| # | Claim | Source | Date | Confidence |
|---|---|---|---|---|
| 1 | "U.S. dental practices: 135,000" | ADA Health Policy Institute, 2024 Q3 | YYYY-MM-DD | High |
| 2 | "Practice-management software market: $1.5B" | <Analyst report name + page #> | YYYY-MM-DD | Medium |
| 3 | "70% likely buyers" | Internal U&A, n=412, fielded YYYY | YYYY-MM-DD | Medium |

If a number can't be cited, write `[TBD — needs source]` and leave it. Better an honest gap than a confident fabrication.

## Common sizing pitfalls

- **Mixing geographies** (US-only source vs global price).
- **Mixing time periods** (2019 base vs 2025 price).
- **Double-counting** (TAM that includes both subscribers and one-time buyers without de-dup).
- **Currency drift** (mixing USD / EUR without conversion + date).
- **Stale data** (anchoring on a pre-pandemic baseline for a category that's shifted).
- **Single-source dependence** (one report's number quoted as fact).
- **Including markets you cannot serve** (regulatory blocks; language; channel).
- **Including non-buyers as buyers** (anyone who could theoretically use the product).
- **Ignoring substitutes / status quo** (the real competitor for many categories is "doing nothing").

## SOM realism (the part that gets ignored)

SOM is the **plan**, not the dream. Constraints:

- Sales / marketing capacity (how many accounts can the team service per year?).
- Channel reach (which segments can the channel actually access?).
- Competitive density (what share is realistically grabbable from a 3-player oligopoly?).
- Build-out timelines (can you serve all of SAM with current product, or does part need new build?).
- Churn (gross MRR ≠ net MRR; SOM should be net).

A defensible SOM is usually **0.5–5% of SAM in a 3-year horizon** for most early-stage products. Higher than that, and either the SAM is too narrow or the SOM is fantasy.

## Sizing deliverable shape

A sizing memo (no template in this skill — use a slide or short Markdown doc with the structure below):

1. **Headline:** TAM = $X, SAM = $Y, SOM-3yr = $Z.
2. **Bottom-up walk:** unit count → conversion → average revenue per unit → total.
3. **Top-down walk:** category source → segment slice → cross-check vs bottom-up.
4. **Value-theory walk** *(if applicable)*: value created → capturable share → total.
5. **Triangulation table:** the three approaches side by side; explanation of any gap.
6. **Sources & assumptions:** every number cited, every assumption stated.
7. **Sensitivity:** how SOM changes under ±20% on the riskiest 2–3 assumptions.
8. **Limitations:** what we don't know; what would tighten the range; what's stale.

## Handoff

- TAM / SAM headline → `product-strategy` for strategy / GTM framing.
- SOM model → `product-strategy` for the business case / OKRs.
- Underlying penetration / WTP assumptions → pricing study (this skill).
