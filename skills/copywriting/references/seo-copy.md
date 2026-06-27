# SEO copy — meta titles & descriptions

This reference covers the *copy* side of SEO: meta titles, meta descriptions, and SERP CTR optimization. It does **not** cover technical SEO (audits, schema, site speed), keyword research, or content brief generation — those are out of repo scope.

## Why meta copy matters

Meta titles and descriptions are the only copy Google shows in search results. They directly drive CTR. Higher CTR → better rankings (Google uses CTR as a ranking signal). A great page with bad meta copy gets buried.

## Meta title (the page's `<title>` tag)

### Length

- **Visible length**: ~55–60 characters on desktop, ~50 on mobile.
- **Hard limit**: ~600 pixels (Google uses pixel width, not char count).
- **Truncation**: ends in "..."; appearance of truncation lowers CTR.

Use `scripts/char-count.py meta-title` for a heuristic check (it uses 60 chars as the safe limit).

### Structure

Standard format:

```
Primary keyword | Secondary keyword | Brand
```

Or:

```
Primary keyword - Benefit / specificity - Brand
```

Examples:

- "AWS cost optimization tool — cut bills 40% | CloudFix"
- "Linear: project management for software teams"
- "Free invoice generator — create invoices in 30s"

### Rules

1. **Primary keyword early.** Google weights early-position keywords more.
2. **One title per page.** Duplicates hurt rankings.
3. **Match search intent.** If they searched "free X," the title says "Free X."
4. **Brand at the end** (usually). Brand at the start only for brand-led queries.
5. **Differentiate from competitor titles.** Look at the SERP and pick angles competitors don't.
6. **Numbers boost CTR.** "7 ways," "40% off," "in 30 seconds."
7. **Year freshness** for evergreen content. "in 2025" reads as up-to-date.

### Anti-patterns

- **Keyword stuffing.** "Cheap shoes, discount shoes, buy shoes online, shoe store." Hurts rankings.
- **Generic titles.** "Home" / "About Us" / "Services."
- **Same title across pages.** Duplicate titles tank specific-page rankings.
- **All caps.** Looks spammy.
- **Special characters that break formatting.** Some Unicode glyphs render oddly.
- **Title that doesn't match page content.** Bait-and-switch = high bounce → lower rankings.

## Meta description

### Length

- **Visible length**: ~150–160 characters on desktop, ~120 on mobile.
- **Truncation**: ends in "..." after 160 chars on desktop.

Use `scripts/char-count.py meta-description`.

### Structure

Meta description is a **mini ad** for the page. Hits two beats:

1. **What this page gives you** (specific value).
2. **Why click** (CTA, friction-reducer, proof point).

Example:

```
Cut your AWS bill 40% with automated EC2 rightsizing. Free 14-day trial,
no credit card. Used by Stripe, Netflix, and 2,400+ teams.
```

That's 138 chars. Hits: what (40% AWS savings), why click (free trial + no CC + social proof).

### Rules

1. **One description per page.** No duplicates.
2. **Match search intent.** Reinforce the keyword the user searched.
3. **Include keyword once** — Google bolds matched terms in SERP, boosting CTR.
4. **Call-to-action embedded.** "Start free trial." "Get instant quote." "See pricing."
5. **Specificity over generality.** "Cut bills 40%" beats "save money on AWS."
6. **Numbers + brands as social proof.** "Used by Stripe and Netflix" boosts CTR.
7. **Match the page tone.** Casual page = casual description.

### Anti-patterns

- **No description tag.** Google generates one from page content — often poorly.
- **Same description across pages.** Hurts CTR for individual pages.
- **Keyword stuffing.** Reads spammy; Google may rewrite or ignore.
- **Misleading claim.** Bait-and-switch hurts long-term rankings.
- **All caps.**
- **Description that's too short.** Wasted real estate; Google may auto-generate instead.

## SERP CTR optimization

Beyond title and description, factors that move CTR:

### Rich snippets

Schema markup on the page can produce rich results:

- **Reviews / star ratings** — huge CTR lift (sometimes 35%+).
- **FAQ schema** — expands the SERP listing.
- **Product schema** — shows price, availability.
- **Breadcrumbs** — replaces URL with cleaner navigation.
- **Sitelinks** (auto-generated) — appear for navigational queries.

Coordinate with engineering / SEO for schema implementation. Copy implication: provide review quotes, FAQ Q&As, product data that schema can pick up.

### URL

- Clean, readable URLs outperform query-string URLs.
- Include the primary keyword in the URL.
- Short URLs (`/aws-cost-optimization`) beat long ones (`/blog/2024/03/how-to-optimize-aws-costs-the-definitive-guide`).

### Title competition

Look at the SERP for the target keyword. Identify:

- **Common patterns** competitors use (e.g., "How to X in [year]").
- **Gaps** — angles nobody is taking.
- **Length pattern** — if everyone has 50-char titles, an 8-word punchy one stands out.

Differentiate from competitors. Same as you would in headline writing.

## Per-page type guidance

| Page type | Title approach | Description approach |
|---|---|---|
| **Homepage** | Brand-led + tagline | Value prop + CTA |
| **Product / feature page** | Feature keyword + benefit + brand | Mechanism + proof + CTA |
| **Pricing page** | "Pricing - Brand" | "Plans from $X. Free trial. No CC." |
| **Blog post (informational)** | "How to X" or "X: complete guide" | Article promise + reading time |
| **Comparison / "alternative-to"** | "X vs Y" or "X alternatives" | Differentiation + value |
| **Case study** | "How [Customer] [Result]" | Customer + result + brand |
| **Category / collection** | Category + qualifier + brand | Range + USP + CTA |
| **Product detail (e-com)** | Product + key feature + brand | Specs + price + CTA + reviews |

## Open Graph (OG) and Twitter Card copy

For when the page gets shared on social. Different from SEO meta:

- **`og:title`**: can mirror meta title or be punchier (social = different intent).
- **`og:description`**: 60–120 chars; punchier, more emotional.
- **`og:image`**: 1200×630 for Facebook/LinkedIn; 800×418 for Twitter card.

Copy implication: when writing meta, write OG variants too. Often shorter and more conversational.

## What's out of scope here

- **Keyword research** — use Ahrefs / Semrush / Google Search Console.
- **Content briefs** — long-form article specs are out of repo.
- **On-page SEO** (H tags, internal linking, image alt) — coordinate with technical SEO.
- **Schema markup** — coordinate with engineering.
- **Site speed, mobile-friendliness** — technical SEO.
- **Link building** — outside copywriting.

If the user asks for full SEO content briefs or technical SEO audits, route them out of this skill.

## Quick checklist for every page

- [ ] Meta title ≤60 chars, primary keyword first
- [ ] Meta description ≤160 chars, includes keyword, has CTA
- [ ] No duplicate titles / descriptions across pages
- [ ] Title and description match page content (no bait)
- [ ] OG title / description written separately
- [ ] Differentiated from SERP competitors
- [ ] Brand name in title (usually at end)
- [ ] Numbers / specifics where possible
- [ ] Schema markup considered (review, FAQ, product, breadcrumbs)
