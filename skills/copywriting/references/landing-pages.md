# Landing pages

The landing page exists to take one specific reader and convert them to one specific action. Everything else is decoration.

## The hero is the page

50% of visitors don't scroll past the fold on desktop. 60%+ on mobile. **The hero section must do the entire job** for half your traffic.

### Hero anatomy

1. **Headline (H1)** — outcome-led, ultra-specific. See `headlines.md`.
2. **Sub-head** — mechanism, proof, or specificity. Does what H1 can't.
3. **Primary CTA** — verb-first, single action. See `ctas.md`.
4. **Secondary CTA (optional)** — only if for a clearly different reader.
5. **Reassurance microcopy** — "No credit card." "Setup in 8 min." "Cancel anytime."
6. **Social proof bar** — logos of recognizable customers, or a single quote with a name + role + company.
7. **Hero visual** — product screenshot showing the outcome. Not a stock photo. Not an abstract illustration.

### Hero anti-patterns

- **Vague headline + clever sub-head.** Reader bounces. The H1 must stand alone.
- **No CTA above the fold.** Conversion drops sharply.
- **Hero illustration of nothing.** Use a real product shot.
- **Marketing-speak headline.** "Reimagine your workflow." Dead on arrival.
- **Two equal-weight CTAs.** Hick's Law. Pick one primary.
- **Logo bar with companies nobody recognizes.** Worse than no logo bar.
- **Carousel slider as hero.** Conversion-killer; nobody clicks the dots.

## Message match (the one rule that wins or loses ad-funnel pages)

If the visitor clicked an ad that said "Cut your AWS bill 40%," the landing page H1 must say **the same thing** — or as close as possible. Mismatched message = bounce.

This means: **one landing page per ad campaign**, not one landing page per product. The cost of producing multiple LPs is recovered in conversion lift within a week.

## Above-the-fold ladder

Most converting landing pages follow this ladder, top to bottom of the fold:

1. **Logo + nav** (minimal — every nav link is an exit door)
2. **Headline + sub-head**
3. **Primary CTA + reassurance**
4. **Social proof bar (logos or one quote)**
5. **Hero visual** (or to the right of the H1/CTA in a 2-column layout)

That's the fold. Everything else is below.

## Below-the-fold structure

Standard long landing page, top to bottom:

1. **Problem section** — name the pain (PAS-style). Show the cost.
2. **Solution section** — what you do, in plain words. One sentence at the top.
3. **How it works** — 3 steps max. Numbered. Visual per step ideal.
4. **Feature blocks** — 3–6 features. Each = H2 + 1 paragraph + visual. Lead with outcome, not feature name.
5. **Social proof / case study** — quote pull, customer logo grid, named result.
6. **Pricing teaser** — if applicable. Or link to pricing page.
7. **Objection handling / FAQ** — see `objections.md`. The objections you don't address are the ones that kill conversion.
8. **Secondary CTA + final reassurance** — same primary CTA as the hero. Reinforce.
9. **Footer** — minimal nav, legal links, contact.

## CTA cadence

The CTA should appear **every 1.5–2 screen heights** on long pages. Reader who's convinced shouldn't have to scroll to find the button.

Rough cadence for a long page:
- Hero CTA
- After "How it works" section
- After feature blocks
- After social proof
- After pricing teaser
- Final CTA section before footer

That's 5–6 CTA placements. Each is the **same CTA** (same button text, same destination). Not different CTAs at each placement — that creates decision fatigue.

## Social proof placement

In order of impact:

1. **Single named quote with role + company + photo** above the fold. Highest impact.
2. **Logo bar** above the fold. "Used by [recognizable brand], [recognizable brand], [recognizable brand]."
3. **Stat bar** — "12,000 teams • 4.8★ on G2 • $2B processed." Specific numbers only.
4. **Long-form case study link** — below the fold, mid-page.
5. **Multiple testimonial grid** — below the fold, before final CTA.

**Rules:**
- Real names, real photos, real companies. No "Sarah J., entrepreneur."
- If you don't have permission, don't fake it. Use a logo bar instead.
- Recent quotes (within 12 months) read more credibly.
- Specific quotes beat enthusiastic quotes. "Cut our onboarding time from 3 weeks to 2 days" beats "Game-changer for our team!"

## Pricing page craft

Pricing pages are landing pages where the reader is most-aware (Schwartz stage 5). Different rules:

- **Tier headlines do the work.** Each tier name = a clear use case. "Free for solo," "Pro for teams," "Enterprise for compliance."
- **Lead each tier with the value clause**, then features. "For teams up to 10 — everything you need to ship daily."
- **Anchor the middle tier.** Most B2C/B2B pricing pages want you on the middle tier; design pulls eyes there.
- **Feature lists**: outcome > feature. "Unlimited integrations" > "API access."
- **One CTA per tier.** Same destination (signup flow) or different (enterprise → talk to sales).
- **Comparison table below the cards** for product-aware buyers comparing line-items.
- **FAQ below the table.** Pricing-specific: "Can I change plans?" "What's your refund policy?" "Do you offer annual discounts?"
- **Money-back guarantee in the reassurance line** if you offer one.

## Long-form sales page (Schwartz-graded)

Used for high-ticket products, infoproducts, complex B2B. Length: 2,000–10,000 words. Structure:

1. **Pre-head** — small text above H1 hooking a specific reader.
2. **H1 / hook** — the big promise.
3. **Sub-head** — mechanism + proof.
4. **Lede** — story / scenario / problem framing.
5. **Agitation** — show the cost of inaction.
6. **Introduction of the product** — finally name it.
7. **Mechanism** — how it works, in plain language. Why it's different.
8. **Proof** — case studies, testimonials, named results.
9. **Offer** — what they get, broken down.
10. **Pricing + bonuses + guarantee**.
11. **Risk reversal** — money-back guarantee, no-questions, named.
12. **CTA** — clear, specific, action.
13. **FAQ** — objection handling.
14. **PS** — second-chance pitch, often a different angle.
15. **Final CTA**.

This is direct-response canon. Use it for high-ticket. Don't use it for SaaS pricing pages — wrong audience.

## Mobile-specific

- **Single column.** No 2-column layouts that re-stack weirdly.
- **Tap targets ≥44×44 px.**
- **Sticky CTA** at bottom of viewport on long pages.
- **Compress hero** — H1 visible, sub-head visible, CTA visible, hero image optional.
- **Phone number tap-to-call** if it's a phone-led business.

## Page speed kills conversion

A 1-second delay in page load = ~7% conversion loss (Akamai, Walmart, Amazon data). Tell design + eng:

- Optimize hero image.
- Lazy-load below-fold images.
- Inline critical CSS.
- Skip the carousel.

Not strictly copywriter's job, but flag it. A great LP that loads in 5s loses to a mediocre one that loads in 1s.

## Anti-patterns

- **Hero video that autoplays with sound.** Banned. Mute or no video.
- **Modal popups on page load.** Conversion-killers. If you must, fire on exit-intent or after 30s.
- **Cookie banners covering the CTA.** Coordinate with legal — minimum-viable banner.
- **"Coming soon" pages with a single email field.** Acceptable for a launch list; not acceptable for a product page.
- **About / Company sections on a product LP.** Reader doesn't care yet. Save it for /about.
- **Generic "Sign up for our newsletter" footer CTA** — actively distracts from primary CTA.
- **Live chat widget covering 20% of the screen.** Make it dismissible.

## What to ask before drafting

1. What is the source of traffic? (Ad campaign, organic, email?) Determines headline & message match.
2. What is the single desired action? (Trial signup, demo book, download, purchase?)
3. What awareness stage is the reader? (See `awareness-stages.md`.)
4. What competitors will they compare you to?
5. What are the top 3 objections from sales?
6. Do you have customer logos / quotes we can use? Named or anonymous?
7. Mobile-first or desktop-first traffic?
8. Page-length constraint? (Hero only? Long-form ok?)
