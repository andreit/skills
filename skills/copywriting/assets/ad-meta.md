# Meta ad (Facebook + Instagram)

**Brief link:** <link to filled copy-brief.md>
**Campaign objective:** Awareness | Consideration | Conversion | App installs | Retargeting
**Placement:** Feed | Stories | Reels | Marketplace
**Audience:** <segment, interest targeting, lookalike, custom audience>
**Landing page:** <URL>

---

## Char-limit cheat sheet

| Field | Visible | Max | Use `scripts/char-count.py meta` |
|---|---|---|---|
| Primary text | ~125 chars before "See more" | ~3,000 | required |
| Headline | ~27 chars | 40 | required |
| Description | ~27 chars | 30 | required |
| CTA button | (preset list) | n/a | required |

---

## Variant set — 3 ads minimum, different angles

> Algo prefers diversity. Don't ship 3 near-identical variants.

---

### Ad 1 — <angle name, e.g. "Pain-led / UGC">

#### Primary text

> **Line 1 — Hook (≤ 125 chars to stay above "See more"):**
> <Pattern interrupt or specific pain. Direct to camera if video.>
>
> **Lines 2–4 — Amplify + proof:**
> <Show the cost of the pain. Add a specific number, a customer name.>
>
> **Line 5 — CTA + URL:**
> <e.g. "→ Find your AWS savings in 5 min: yourbrand.com">

**Total char count:** <…>

#### Headline (27 visible / 40 max)

<e.g. "Cut Your AWS Bill 40%">  ·  chars: <…>

#### Description (27 visible / 30 max)

<e.g. "Free trial. No credit card.">  ·  chars: <…>

#### CTA button

<Pick from preset: Learn More | Shop Now | Sign Up | Download | Get Quote | Subscribe | Apply Now | Book Now>

#### Creative brief for design

- **Format:** Single image | Carousel (2–10 cards) | Video (15-60s) | Reel
- **Hook visual** (first 3s for video): <description>
- **What it shows:** <specific scene, product, outcome>
- **Captions** (for muted autoplay): <on-screen text, must reinforce primary text>
- **Branding:** <logo placement, color treatment>

---

### Ad 2 — <angle name, e.g. "Social proof">

#### Primary text

> **Line 1:** <e.g. "How Stripe cut their AWS bill 40% in 30 days:">
>
> **Lines 2–4:** <2-sentence summary of the result + mechanism.>
>
> **Line 5:** <e.g. "→ Read the full case study: yourbrand.com/stripe">

#### Headline

<…>

#### Description

<…>

#### CTA button

<…>

---

### Ad 3 — <angle name, e.g. "Founder-to-camera">

#### Primary text

> **Line 1:** <e.g. "I started this company after wasting $40k/mo on idle EC2.">
>
> **Lines 2–4:** <Origin story. 2-sentence pitch. Reason for the product.>
>
> **Line 5:** <CTA + URL>

---

## Hook patterns that work

For the first line of primary text + first 3s of video:

- **Pattern interrupt:** "Stop {common thing they do}."
- **Bold claim:** "Your {workflow} is broken. Here's why."
- **Direct question:** "Are you spending more than $5k/mo on AWS?"
- **POV:** "POV: You're trying to figure out where your AWS spend went."
- **Counterintuitive:** "Don't buy more EC2. Do this instead."
- **Specific customer:** "How {Customer} {achieved result} in {timeframe}."

## Hook patterns that fail

- "Hi everyone!" / "Hey there!" — wastes the first 3s.
- Logo for 3+ seconds before content — viewers scroll.
- Vague hooks: "We're excited to announce…"
- B2B-jargon openers: "Enterprise teams know…"

---

## Format-specific guidance

### Single image
- Image must work without sound and without primary text.
- Avoid 20% rule (Meta no longer enforces but text-heavy images still underperform).

### Carousel (2–10 cards)
- Each card stands alone — viewer may swipe randomly.
- Recommended: card 1 = hook, cards 2–N = features/benefits/proof, last card = CTA.
- Use carousel for product catalogs, multi-feature explainers, before/after sequences.

### Video (15–60s)
- Hook in first 3s.
- Captions burned in (85%+ watch muted).
- 1:1 (Feed) or 9:16 (Stories, Reels) — produce both if budget allows.
- Show the product or outcome by second 5.

### Reels (vertical, 15-90s)
- Native-feeling. Less polished = often better.
- Match TikTok pacing (see `ad-tiktok-script.md`).
- Sound matters here more than Feed.

---

## Anti-patterns

- [ ] No before/after weight-loss imagery
- [ ] No personal-attribute implications ("are you struggling with debt?", "as a {age}-year-old…")
- [ ] No "doctors hate this trick"-style misleading
- [ ] No cryptocurrencies (heavily restricted)
- [ ] No sexually suggestive content
- [ ] No engagement-bait ("comment YES if…")
- [ ] No ALL CAPS in headlines
- [ ] No multiple exclamation marks
- [ ] Hook isn't a logo or brand name

---

## Compliance check (Meta policy)

- [ ] No prohibited content (illegal, hate speech, weapons)
- [ ] No restricted content without authorization (alcohol, gambling, financial services)
- [ ] No personal-attribute implications
- [ ] Health claims substantiated
- [ ] Political ads have authorization (if applicable)
- [ ] No fake testimonials
- [ ] Pricing claims match landing page

---

## Self-audit

- [ ] `scripts/char-count.py meta` passes for all variants
- [ ] 3+ ads with genuinely different angles
- [ ] Hook copy works above "See more" (≤ 125 chars)
- [ ] CTA matches the landing page action
- [ ] Creative captioned for muted autoplay
- [ ] No banned terms / categories
- [ ] No em dashes (humanizer pre-check)
- [ ] Landing page message-matches the ad

---

## Test plan

- **Test sets:** 3 ads × 1 audience (creative test) or 1 ad × 3 audiences (audience test).
- **Budget:** $50–100/day/ad minimum to gather signal.
- **Optimization metric:** match campaign objective (CPC for traffic, CPA for conversions).
- **Iteration cadence:** weekly review; kill bottom variants, scale top.
- **Hand off** test design to `market-research` or growth team for proper holdout.
