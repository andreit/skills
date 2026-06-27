# X (Twitter) ad

**Brief link:** <link to filled copy-brief.md>
**Format:** Promoted Post | Promoted Account | Twitter Amplify | Takeover
**Audience:** <followers, interest targeting, keyword targeting, lookalike>
**Landing page:** <URL>

---

## Char limits

| Field | Limit |
|---|---|
| Promoted post body | 280 chars (same as organic) |
| Website Card headline | 70 chars |
| Website Card description | 200 chars |
| App Card | preset fields |

Use `scripts/char-count.py x` to verify.

---

## Promoted post variants (5 minimum)

> X favors brevity. One tight idea per post.

### Variant 1 — direct stance

> <e.g. "Most CI tools were built for monorepos. We built ours for the messy reality of microservices.">
>
> Chars: <…>

### Variant 2 — specific number / proof

> <e.g. "Stripe cut their CI time from 18 minutes to 3 — without rewriting their pipeline. Here's how:">
>
> Chars: <…>

### Variant 3 — pattern interrupt

> <e.g. "Stop tuning Postgres. Do this instead:">
>
> Chars: <…>

### Variant 4 — question hook

> <e.g. "Why does it take 18 minutes to deploy a 4-line change?">
>
> Chars: <…>

### Variant 5 — quote / customer voice

> <e.g. ""'We cut our AWS bill 40% in 30 days with {Brand}.' — VP Eng at Stripe">
>
> Chars: <…>

---

## Website Card (when linking out)

### Headline (≤ 70 chars)

| # | Headline | Chars |
|---|---|---|
| A | <e.g. "Cut CI Build Times 80% — Try Free"> | <…> |
| B | <e.g. "{Brand} — Built for Microservices Teams"> | <…> |

### Description (≤ 200 chars)

<e.g. "Set up in 8 minutes. No credit card required. Used by 800+ engineering teams including Stripe, Vercel, and Linear.">

### CTA button (preset)

<Visit site | Shop now | Book now | Sign up | Subscribe | Download>

---

## Creative brief for design

- **Format:** Image | GIF | Video (6-15s) | Multi-image (2-4)
- **Recommended size:** 1200×675 (16:9) or 1080×1080 (square)
- **Visual:** <description — product screenshot, data viz, customer quote graphic>
- **Branding:** <minimal — feed users dislike obvious ads>

---

## What works on X

- **Stance-led posts.** "We think X. Here's why." Reads as opinion, not marketing.
- **Single-idea posts.** Threads are organic-only; ads should be one tight idea.
- **Plain language.** Jargon dies fast.
- **Reply-worthy hooks.** Engagement (likes, RTs, replies) boosts paid reach.
- **Visuals.** A single image or 6–9s clip outperforms text-only most of the time.

## What fails on X

- **Marketing-speak.** "Synergize your workflow." Dead on arrival.
- **Vague hooks.** "Here's why this matters."
- **Emoji-heavy engagement bait.**
- **Multi-tweet ad threads.** X's paid product doesn't reward thread structures.
- **Generic "we're hiring" or "we launched" ads.** No reason to engage.

---

## Anti-patterns

- [ ] No "Game-changer!" or similar hype words.
- [ ] No "Here's a thread on…" — threads are organic.
- [ ] No vague hooks like "Read this if you're in tech."
- [ ] No fake-reply ("RT if you agree" / "Comment with X").
- [ ] No misleading content (X heavily restricts political).
- [ ] No banned categories (crypto in many regions, adult, hate).
- [ ] No multi-cta posts.

---

## Compliance check (X policy)

- [ ] No misleading content, especially political / civic.
- [ ] No hateful imagery or slurs.
- [ ] No crypto outside regulated regions / without approval.
- [ ] No adult content in ads.
- [ ] No false impersonation.
- [ ] Targeting doesn't exclude protected groups for employment ads.

---

## Self-audit

- [ ] Post ≤ 280 chars
- [ ] Single tight idea per variant
- [ ] Variants genuinely different angles, not near-duplicates
- [ ] Card headline + description present if linking out
- [ ] CTA matches landing-page action
- [ ] No emoji bait
- [ ] No banned content
- [ ] Landing page message-matches
- [ ] Humanizer pass complete

---

## Test plan

- **Variants:** 5 minimum.
- **Optimization metric:** depends on goal (engagement for awareness, conversion for performance).
- **Iterate weekly:** X is fast-moving; refresh creative every 7–14 days to combat ad fatigue.
- **Hand off** test design to `market-research` or growth team.
