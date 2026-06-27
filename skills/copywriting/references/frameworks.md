# Copywriting frameworks

Reference for picking the right framework for the asset and audience. **Pick one** per asset. Stacking five frameworks produces mush.

## Decision table

| Audience awareness | Channel | Asset | Use |
|---|---|---|---|
| Unaware of problem | Cold ad, cold email | Long-form, story-led | **Schwartz stage 1** — start with the world they live in |
| Problem-aware, no solution awareness | Top-of-funnel ad, landing | Hero + body | **PAS** (Problem / Agitate / Solve) |
| Solution-aware, comparing options | Mid-funnel ad, comparison page | Body, feature blocks | **BAB** (Before / After / Bridge) |
| Product-aware, evaluating you | Pricing page, demo CTA | CTA, objection handling | **FAB** (Features / Advantages / Benefits) + objection-handling |
| Most aware (ready to buy) | Renewal email, checkout, expansion | CTA, microcopy | Offer + urgency + reassurance. Skip story. |
| Any audience, narrative product | Brand site, About, founder letter | Long-form | **StoryBrand** (hero = customer, brand = guide) |
| Headline scoring on any asset | All | Headlines, taglines | **4U test** (Useful / Urgent / Unique / Ultra-specific) |

## AIDA — Attention / Interest / Desire / Action

The oldest direct-response framework (Elias St. Elmo Lewis, 1898). Use for **mid-funnel landing pages** and **long-form ads** when the reader already has some problem awareness.

- **Attention** — headline that promises a specific outcome or interrupts a pattern. Not "clever."
- **Interest** — sub-head + first paragraph expand the promise. Specific. Concrete.
- **Desire** — proof, story, mechanism, social proof. Why this works, why for them, why now.
- **Action** — one CTA. One. Verb-first. Friction-reducing.

Failure mode: skipping "Desire" and going Attention → Interest → Action. The reader believes the problem but not the solution.

## PAS — Problem / Agitate / Solve

The workhorse of direct-response. Use for **cold audiences**, **ads**, **cold email**, **landing pages where the reader has a known pain**.

- **Problem** — name the specific pain in the reader's words.
- **Agitate** — show the cost of leaving it unsolved (time, money, embarrassment, missed opportunity). Stay concrete. Not "this hurts your business" — "this costs you 6 hours every Thursday."
- **Solve** — your product, framed as the mechanism. Outcome first, mechanism second.

Failure mode: agitation that feels manipulative because the pain isn't real to that reader. Cure: VoC mining.

## BAB — Before / After / Bridge

Use for **solution-aware readers** comparing options. Especially good for **case studies** and **mid-funnel landing pages**.

- **Before** — what the reader's day looks like now. Specific friction.
- **After** — what their day looks like with the product. Specific outcome.
- **Bridge** — your product is the bridge. How it works in one paragraph.

Failure mode: vague "After" that could be anyone's product. Cure: name the unique mechanism.

## FAB — Features / Advantages / Benefits

Use for **product-aware readers** evaluating you. Pricing pages, feature blocks, comparison pages.

- **Feature** — what the product has or does. (Technical.)
- **Advantage** — what that lets the reader do. (Functional.)
- **Benefit** — why that matters in their life. (Emotional / outcome.)

Format: `[Feature] so you can [Advantage], which means [Benefit].` Then drop the connector words.

Failure mode: stopping at Features. Engineers do this. Cure: "so what?" pass on every bullet.

## 4U — Useful, Urgent, Unique, Ultra-specific

Mike McCarthy / AWAI headline test. **Score every headline** against the four U's. Aim for 3/4.

- **Useful** — does it promise a benefit the reader wants?
- **Urgent** — is there a reason to read now, not later?
- **Unique** — does it say something the competitor can't say?
- **Ultra-specific** — exact numbers, named things, dated events?

Use `scripts/tagline-score.py` for a heuristic pass. A 0/4 headline is decoration, not copy.

## StoryBrand — Donald Miller

Use for **brand sites**, **About pages**, **founder letters**, **long-form sales pages** with a narrative product.

Seven beats: A **character** (the customer, not the brand) has a **problem** and meets a **guide** (the brand) who gives them a **plan** and calls them to **action** that helps them avoid **failure** and end in **success**.

Failure mode: brand casts itself as the hero. The customer is always the hero. The brand is Gandalf, not Frodo.

## Schwartz 5 stages of customer awareness

Eugene Schwartz, *Breakthrough Advertising* (1966). Maps copy length, style, and emphasis to where the reader is on the awareness spectrum. See `references/awareness-stages.md` for the full table.

- **Stage 1: Unaware** — doesn't know they have the problem. Story-led, long.
- **Stage 2: Problem-aware** — knows the pain, no solution. PAS, medium length.
- **Stage 3: Solution-aware** — knows solutions exist, doesn't know yours. BAB, comparison.
- **Stage 4: Product-aware** — knows you exist, comparing. FAB, proof, objection handling.
- **Stage 5: Most aware** — ready to buy. Offer + urgency + reassurance. Short.

**Critical rule:** the further along the awareness spectrum, the shorter and more offer-focused the copy. A long-form sales page for a most-aware reader insults them. A 50-word ad for an unaware reader fails to set up the problem.

## Ogilvy's 10 headline rules

David Ogilvy, *Confessions of an Advertising Man* (1963) and *Ogilvy on Advertising* (1983). Old, but the data still holds.

1. Headlines that promise a benefit get read.
2. Use news in your headline (new product, new use, new mechanism).
3. Use specific facts, not generalities. Numbers beat adjectives.
4. Long headlines outperform short ones when they say something useful.
5. Avoid "blind" headlines that don't say what the product does.
6. Always include the brand name in the headline.
7. Quotes from real users beat copywriter prose.
8. Local appeals beat generic ones when the audience is local.
9. Don't be clever at the expense of clear. Cleverness loses readers.
10. Test multiple headlines. Always.

## Caples headline patterns

John Caples, *Tested Advertising Methods* (1932). Proven headline templates:

- **How to** — "How to win friends and influence people."
- **They laughed when I…** — surprise reveal. (Original: "They laughed when I sat down at the piano, but when I started to play…")
- **Question headline** — "Do you make these mistakes in English?"
- **Numbered list** — "7 mistakes engineers make when…"
- **Warning** — "Warning: don't buy a Mac until you read this."
- **Reason why** — "Why our customers renew at 94%."
- **Direct benefit** — "Lose 10 pounds in 30 days."

Caples tested these against each other in mail-order ads for decades. The patterns work because they map to how humans scan headlines.

## When to use no framework at all

Headlines, microcopy, and email subject lines for **most-aware** audiences. A renewal subject line doesn't need PAS — it needs "Your subscription renews on March 4." A delete-confirmation button doesn't need AIDA — it needs "Delete forever."

For these: clarity > cleverness > framework.
