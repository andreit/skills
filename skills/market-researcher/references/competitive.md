# Competitive — landscape, tracker, teardown, public-sources discipline

Competitive research at the market-researcher level builds **structured, defensible, public-source views** of a category and its players. It is **not** an espionage exercise; it is **not** a salesperson's "win-loss anecdote pile"; and it is **not** the same as a `product-manager` teardown of a single competitor.

---

## Three deliverable shapes

| Shape | Scope | Cadence | Typical owner |
|---|---|---|---|
| **Landscape** (this skill) | Whole category, all major players, multi-dimensional | Quarterly / semi-annually | market-researcher |
| **Tracker** (this skill) | Specific KPIs (share, SoV, SoSearch, NPS) across time | Continuous / quarterly | market-researcher |
| **Teardown** (`product-manager`) | One competitor in depth, product-focused | One-off | product-manager |

If the request is a single-competitor product / strategy deep-dive, hand off to `product-manager` and their `competitive-teardown.md` asset.

## The public-sources-only rule

We use **publicly available information** unless we have explicit license to use private data. Sources include:

- Company website, blog, changelog, press releases, investor materials (if public).
- Job postings (huge tell on roadmap and team).
- Conference talks / podcasts / interviews.
- Trade press, analyst reports (with license).
- Third-party review sites: G2, Capterra, Trustpilot, Reddit, App Store, Google Play.
- Public APIs, app teardowns where ToS-compliant.
- Trademark / patent filings.
- Litigation records (public).
- LinkedIn (with discipline — note: per LinkedIn ToS).
- Search-volume / SoV tools (with caveats about methodology).
- Government data (SEC filings, EU registrations, FTC actions, FDA approvals, etc.).
- Industry trackers (Nielsen, Kantar, Circana, Euromonitor, Mintel — paid, licensed).

### What we do not do

- Pose as customers without disclosure (mystery shopping is fine if disclosed in methodology).
- Use stolen / leaked materials.
- Pay current / former employees for non-public information.
- Quote unverified rumor as fact.

When a claim cannot be sourced, write `[TBD — needs source]` and leave it. Better an honest gap than a confident fabrication.

## Landscape structure

A defensible landscape contains:

1. **Competitor set** with explicit tiering (direct / indirect / substitute / status quo).
2. **Per-competitor profile** (size, funding, positioning, target customer, top features, claimed differentiation, public weaknesses).
3. **Market share** estimates (where sourceable) with citations and dates.
4. **Share of voice** / share of search (proxy metrics where market share isn't available).
5. **Positioning map** on the 2 axes that matter for buyers in this category.
6. **Porter's Five Forces** *(optional but useful for big-bet questions)*.
7. **Implications** for our positioning, product, and pricing.

See `assets/competitor-landscape.md` for the template.

## Tiering competitors

| Tier | Definition |
|---|---|
| **Tier 1 — Direct** | Same buyer, same JTBD, same price band. Head-to-head. |
| **Tier 2 — Indirect** | Same buyer, different JTBD or different price band. Partial overlap. |
| **Tier 3 — Substitute** | Solves the same JTBD with a different shape (e.g. spreadsheet vs SaaS, DIY vs full-service). |
| **Tier 3 — Status quo / "doing nothing"** | Often the real competitor. Don't omit. |

A common omission: status-quo. In many categories, the dominant "competitor" is *not switching*.

## Share metrics

| Metric | What it measures | When useable |
|---|---|---|
| **Share of market (SoM)** | % of category revenue / units / customers | When data is available (Nielsen / Kantar / SEC). Often partial. |
| **Share of voice (SoV)** | % of category media spend / mentions | Proxy when SoM unavailable; correlates with share growth. |
| **Share of search (SoSearch)** | % of category-relevant search queries | Free / cheap proxy via Google Trends index; works best for direct-brand queries. |
| **Share of attention / mention** | % of category mentions on social / review sites | Brand health signal; volatile. |
| **Share of wallet** | % of a customer's category spend | Requires panel / single-source data; B2C heavy. |

Report what you have, label it correctly, don't invent.

## Positioning map

Plot competitors on the 2 axes that matter most to buyers in this category. Common axes:

- Price × performance.
- Breadth × depth.
- Self-serve × full-service.
- B2C × B2B (when the category serves both).
- Premium × mass.
- Specialist × generalist.

The axes are themselves a finding. Test them with users / buyers before committing.

## Porter's Five Forces *(optional)*

For big-bet questions (new market entry, category re-positioning, major investment), apply Porter:

- **Industry rivalry** — number of players, growth rate, exit costs, differentiation.
- **Threat of new entrants** — capital intensity, regulatory barriers, network effects, brand strength of incumbents.
- **Threat of substitutes** — price-performance of alternatives, switching costs, buyer propensity.
- **Bargaining power of buyers** — concentration, switching costs, price sensitivity, backward integration.
- **Bargaining power of suppliers** — concentration, switching costs, forward integration.

Use it as a structured prompt, not as a numerical model. The output is qualitative.

## Implications discipline

Every competitive finding ends with a **so-what** for the user:

- Confirms our differentiation.
- Threatens our differentiation.
- Opens a positioning shift.
- Opens a pricing move.
- Reveals a gap we can fill.
- Reveals a gap we should *not* try to fill (someone is already winning that ground).

Without the so-what, a landscape is a chart deck.

## Refresh cadence

- **Live tracker metrics** (SoV, SoSearch, mention sentiment): continuous; dashboard-style.
- **Full landscape refresh:** quarterly is standard for fast-moving categories; semi-annually for slower ones.
- **Trigger-based refresh:** major competitor launch, M&A, funding event, key talent move — refresh the relevant section immediately.

## Handoff

- **Single-competitor deep-dive** → `product-manager` and their `competitive-teardown.md`.
- **Positioning implications** → `product-manager` `positioning.md`.
- **Pricing implications** → pricing study in this skill (`pricing-vw.md` / `pricing-gabor-granger.md` / `pricing-conjoint.md`).
- **Brand-health implications** → brand tracker in this skill (`brand-tracker.md`).
