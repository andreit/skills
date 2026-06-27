# Ads — per-platform craft

Every platform has hard character limits, banned terms, and a style the algorithm rewards. Encode the limits in the asset template; enforce with `scripts/char-count.py <platform>`.

## Google Search ads (Responsive Search Ads — RSA)

**Format:**
- Up to **15 headlines**, **30 chars each**.
- Up to **4 descriptions**, **90 chars each**.
- 2 display path fields, **15 chars each** (URL path slugs).

Google's algo mixes and matches; ship more variants, write each so any 3 work together.

**Headline patterns:**
1. **Brand + benefit**: "Linear — Issue Tracking That Doesn't Suck" (28)
2. **Direct match to query keyword**
3. **Outcome + number**: "Cut AWS Bill 40% in 30 Days" (29)
4. **Pain-led**: "Tired of Slow CI Builds?" (24)
5. **Social proof**: "Used by Stripe, Cash App, Vercel" (32 — too long, trim)
6. **CTA-led**: "Start Free 14-Day Trial" (23)
7. **Question**: "Spending Too Much on AWS?" (26)
8. **Specificity**: "12,000 Teams Trust Linear" (25)

**Description patterns:**
- Sentence 1: amplify the benefit / pain.
- Sentence 2: include the CTA + reassurance ("No CC. Cancel anytime.").

**Banned / restricted by Google Ads policy:**
- Excessive capitalization, excessive punctuation (`FREE!!!`).
- Misleading claims, unsubstantiated superlatives.
- Trademarks of competitors in ad text (in most regions).
- Restricted categories: alcohol, gambling, healthcare claims, financial products (need certifications).
- Personal attributes implications (health, finances) in user-targeting copy.

## Meta ads (Facebook + Instagram)

**Format:**
- **Primary text**: ~125 chars visible before "See more" truncation. Max ~3,000.
- **Headline**: 27 chars visible (40 max).
- **Description**: 27 chars visible (30 max).
- **CTA button**: pick from preset list (Learn More, Shop Now, Sign Up, Download, etc.) — not free text.

**What the algo rewards (as of 2025):**
- **Video** > carousel > single image.
- **Native-feeling content** (looks like UGC, not an ad).
- **Hooks in first 3 seconds** for video / first line for text.

**Primary text structure:**
- **Line 1**: hook / pattern interrupt. (Under 125 chars to appear above "See more.")
- **Lines 2–4**: amplify, add proof.
- **Line 5**: CTA + URL.

**Banned by Meta policy:**
- Before/after images for weight loss / health.
- Personal attributes implications ("are you struggling with debt?").
- Misleading claims ("doctors hate this trick").
- Sexually suggestive content.
- Cryptocurrencies (restricted).
- Political ads (regulated, need authorization).

**Common winning angles:**
- UGC-style testimonial video with on-screen captions.
- Founder-to-camera explainer (30–60s).
- Carousel showing before/after of a product use case.
- "Reasons we built X" narrative posts.

## LinkedIn ads

**Sponsored content (in-feed):**
- **Intro text**: 150 chars visible; max 600.
- **Headline**: 70 chars max.
- **Description**: 100 chars (sometimes shown).
- **CTA button**: preset list.

**Message ads (sponsored InMail):**
- **Subject line**: 60 chars.
- **Body**: 1,500 chars; under 500 for best results.
- **CTA button**: preset.
- **Sender**: must be a real person; pick someone senior with a real profile.

**What works on LinkedIn:**
- **B2B-specific** language. Industry jargon allowed (and expected) here.
- **Named numbers** ("44% of Fortune 500 use X").
- **Career-relevant angles** ("Skills the top 1% of PMs are hiring for").
- **Educational hooks** ("How {company} cut churn 40% — the playbook").

**What fails on LinkedIn:**
- B2C tone, casual emoji-heavy copy.
- Consumer-product framing for B2B audiences.
- "Hustle culture" hook fatigue ("If you're not doing X, you're losing").

**Banned/restricted by LinkedIn:**
- Get-rich-quick schemes.
- MLM / pyramid structures.
- Personal-data-exposing claims.
- Most healthcare / financial claims without certification.

## X (Twitter) ads

**Promoted posts:**
- **Text**: 280 chars (same as organic).
- **Headline + description** for cards: 70 + 200 chars.
- **CTA button**: preset.

**What works on X:**
- **One tight idea per post.** Threads for organic; single posts for paid.
- **Plain language**, no jargon.
- **Stance / opinion** that's defensible.
- **Reply-worthy hooks** — engagement boosts paid reach.
- **Visuals**: a single image or 6–9s clip outperforms text-only.

**What fails on X:**
- Marketing-speak.
- Vague hooks ("here's why this matters").
- Emoji-heavy "engagement bait."

**Banned on X:**
- Misleading content, especially political.
- Hateful imagery, slurs.
- Most crypto outside regulated regions.
- Adult content in ads.

## TikTok ads

**Format:**
- **Video** (sponsored or Spark Ads from organic).
- **Caption**: ~150 chars visible; max 2,200.
- **Display name + sound** matter for credibility.

**The 3-second rule:**
The hook is in the **first 1–3 seconds**. If the viewer doesn't stop scrolling by second 3, the ad is dead. Average watch time at 2s determines whether the algo serves more.

**Script structure (15s spot):**
- **0–2s**: hook. Visual + verbal pattern interrupt.
- **2–8s**: problem / context.
- **8–12s**: solution / mechanism.
- **12–15s**: CTA.

**Script structure (30s spot):**
- **0–3s**: hook.
- **3–10s**: problem.
- **10–22s**: solution + proof.
- **22–30s**: CTA + reassurance.

**Hook patterns that work on TikTok:**
- "POV: [relatable scenario]"
- "Three things I wish I knew before [X]"
- "The reason your [X] isn't working"
- "Stop doing [X]. Do this instead."
- "This is going to sound crazy but…"
- Speaking directly to camera with a visual gag

**What fails on TikTok:**
- TV-commercial production quality. Too polished = ad. Too low-fi = native.
- Voiceovers without a face on camera.
- Brand logos in the first 3s.
- B2B copy in B2C voice.

**Banned/restricted on TikTok:**
- Most weight-loss claims.
- Gambling / crypto restricted heavily.
- Political ads.
- Anything depicting underage users with adult products.

## Universal ad anti-patterns

- **"Industry-leading" / "world-class"** — banned everywhere, fails everywhere.
- **Two CTAs in one ad** — pick one.
- **Headline that's also the body** — they should do different jobs.
- **No social proof in mid-funnel ads** — leave a hole the competitor fills.
- **Unsubstantiated numbers** — "10x faster" with no source.
- **Copy that requires the visual to make sense** — many platforms autoplay muted; copy alone should sell.

## Char-limit cheat sheet (use `scripts/char-count.py`)

| Platform | Field | Limit |
|---|---|---|
| Google RSA | Headline | 30 |
| Google RSA | Description | 90 |
| Google RSA | Path | 15 |
| Meta | Primary text (visible) | 125 |
| Meta | Headline | 40 |
| Meta | Description | 30 |
| LinkedIn Sponsored | Intro text | 150 visible / 600 max |
| LinkedIn Sponsored | Headline | 70 |
| LinkedIn Message | Subject | 60 |
| LinkedIn Message | Body | 1,500 (aim < 500) |
| X | Tweet | 280 |
| X Card | Headline | 70 |
| X Card | Description | 200 |
| TikTok | Caption | 150 visible / 2,200 max |
| App Store | App name | 30 |
| App Store | Subtitle | 30 |
| App Store | Keywords | 100 total |
| Play Store | Short description | 80 |
| Play Store | Full description | 4,000 |
