# Landing page — <page name>

**Brief link:** <link to filled copy-brief.md — required>
**Awareness stage:** <Schwartz stage 1–5 — drives length and structure>
**Traffic source:** <ad campaign / organic / email — must message-match>
**Primary CTA:** <verb-first, specific>

---

## Hero (above the fold)

### H1 (3 variants)

> **Variant A — outcome-led:**
> <Outcome-first headline. Specific. ≤ 12 words.>
>
> *Framework: <PAS | BAB | 4U | etc.>  ·  4U score: <e.g. 3/4>*

> **Variant B — mechanism-led:**
> <Mechanism-first headline.>
>
> *Framework: <…>  ·  4U score: <…>*

> **Variant C — pain-led:**
> <Pain-first headline.>
>
> *Framework: <…>  ·  4U score: <…>*

### Sub-head (under H1)

<One sentence. Does the work H1 can't — mechanism, specificity, or proof. ≤ 25 words.>

### Primary CTA

> **Button text:** <Verb-first. "Start free trial" / "Get my report">
> **Destination:** <URL>

### Reassurance microcopy (under button)

<"No credit card. Cancel anytime." | "Setup in 8 minutes." | "Used by 12,000 teams.">

### Secondary CTA (optional — only if for a different reader)

> **Button text:** <e.g. "Talk to sales"  ·  visually quieter than primary>
> **Destination:** <URL>

### Social proof bar

- **Logos:** <list 4–8 recognizable customer logos>
- **OR single named quote:** "<verbatim quote>" — <name>, <role>, <company> + photo

---

## Problem section (PAS — Problem + Agitate)

### H2

<Name the pain in the reader's words. ≤ 8 words.>

### Body (≤ 100 words)

<Paragraph that names the specific pain. Use VoC verbatims. Show the cost — time, money, frustration. Make it concrete.>

> *Includes 1–2 verbatim phrases from VoC.*

---

## Solution section

### H2

<What the product does, in plain language. ≤ 8 words.>

### Body (≤ 80 words)

<One paragraph. Outcome → mechanism. "We do X by doing Y." Skip features here.>

---

## How it works (3 steps max)

| Step | Action | Outcome |
|---|---|---|
| 1 | <One-line action> | <Specific outcome at this step> |
| 2 | <One-line action> | <Specific outcome at this step> |
| 3 | <One-line action> | <Specific outcome at this step> |

*Ideally pair each step with a small visual / screenshot.*

---

## Feature blocks (3–6 blocks)

### Block 1

**H3 (outcome-led, not feature-led):** <e.g. "Catch errors before they hit production">

**Body (≤ 60 words):** <Mechanism + concrete example. One specific use case.>

**Visual:** <screenshot description for design>

### Block 2

(Repeat structure.)

### Block 3

(Repeat structure.)

> *Don't lead with feature names. Lead with what the user can do or stop doing.*

---

## Social proof (mid-page)

### Option A: Stat bar

> **12,000 teams** · **4.8★ on G2** · **$2B processed** · **94% renewal**

### Option B: Named testimonial pull-quote

> "<Specific, verbatim testimonial. Names a number or outcome.>"
> — <Name>, <Title>, <Company> + photo + logo

### Option C: Case study teaser

> **How <Customer> cut <metric> by <%>**
> <2-sentence summary.> **[Read the full case study →]**

---

## Objection handling / FAQ

### FAQ (6–10 questions, ordered by importance)

**1. <Hardest objection in their words — e.g. "How long does setup take?">**
<Answer in 2–4 sentences. Specific. Acknowledge the concern.>

**2. <Next hardest objection>**
<Answer.>

**3. <Pricing objection if applicable>**
<Answer.>

**4. <Trust objection — security, longevity>**
<Answer.>

**5. <Fit objection — "Will this work for me?">**
<Answer.>

**6. <Switching objection — "I already use X">**
<Answer.>

*(See `references/objections.md` for the 12 core objection categories.)*

---

## Pricing teaser (optional, for product LPs)

> **Plans from $<X>/mo. Free trial. No credit card.**
> **[See full pricing →]**

---

## Final CTA section

### H2

<Restate the promise + urgency or reassurance. ≤ 12 words.>

### Body (≤ 50 words)

<Final paragraph. Risk-reversal language: "Try it free for 14 days. Cancel anytime. No credit card.">

### Primary CTA (same as hero)

> **Button text:** <same as hero CTA>
> **Destination:** <same URL>

### Reassurance microcopy (same as hero)

<Same as hero.>

---

## Footer (minimal)

- **Navigation:** <Product · Pricing · Customers · Docs · Company · Contact>
- **Legal:** <Privacy · Terms · Security · GDPR>
- **Contact:** <email or contact link>
- **Logo + tagline (small)**

---

## Self-audit (run before delivery)

- [ ] `scripts/copy-check.sh landing-page.md` passes
- [ ] Hero H1 + sub-head + CTA visible above fold (mobile and desktop)
- [ ] Message match: H1 reflects ad / source copy
- [ ] One primary CTA repeated 4–6 times down the page
- [ ] Social proof above fold + mid-page + before final CTA
- [ ] All claims sourced or marked `[TBD — needs proof]`
- [ ] No banned superlatives ("best", "leading", "world-class")
- [ ] Em dashes / curly quotes removed (humanizer pre-check)
- [ ] FAQ addresses top 6 objections from sales
- [ ] Final humanizer pass complete

---

## Variants for testing

| Element | Variant A | Variant B | Variant C |
|---|---|---|---|
| H1 | <…> | <…> | <…> |
| Sub-head | <…> | <…> | — |
| Primary CTA | <…> | <…> | — |
| Hero visual | <screenshot / illustration / video> | <alternative> | — |

*Hand off testing design to `market-research` skill.*
