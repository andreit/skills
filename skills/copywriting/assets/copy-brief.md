# Copy brief — <asset name>

**Author:** <name>
**Sponsor:** <name + role>
**Date drafted:** YYYY-MM-DD
**Status:** Draft | Locked | In production | Shipped

---

A copy brief is a **contract**. For full pages, campaigns, and sequences, settle every section below and run `scripts/brief-check.sh` before drafting.

The brief exists to force you to answer the hard questions upstream — *before* writing copy, where it's cheap to fix.

---

## Asset and channel

- **Asset type:** <landing page | hero section | pricing page | Google ad | Meta ad | LinkedIn ad | X ad | TikTok script | cold email | lifecycle email | subject lines | tagline | product name | microcopy | app store listing | press release | case study | sales page | outbound sequence>
- **Channel:** <where this lives — exact placement, URL, platform>
- **Format constraints:** <char limits, file types, designs, video lengths>

## The one job

- **Single desired reader action:** <e.g. "Click 'Start free trial' button">
- **Success metric:** <e.g. "Trial-start conversion rate", "Reply rate to cold email">
- **Baseline (if known):** <e.g. "Current LP converts at 2.3%; goal is 3.5%">

> If you can name two desired actions, this is two assets, not one.

## The reader

- **Audience segment:** <named persona, role, company stage, industry>
- **Awareness stage (Schwartz):** Unaware | Problem-aware | Solution-aware | Product-aware | Most-aware
- **What's bringing them here:** <traffic source — ad campaign / organic search / referral / list / cold outbound>
- **What they searched / clicked / read** to land on this asset: <verbatim if known>
- **What they already know about us:** <nothing / heard of us / on free plan / in trial / customer>
- **What they don't yet know:** <the gap to close>

## Voice of customer

- **VoC sources used:** <reviews / call transcripts / support tickets / Reddit / G2 / surveys — list them>
- **Top 3 pain verbatims** (in their words, sourced):
  - "<verbatim quote>" — <source>
  - "<verbatim quote>" — <source>
  - "<verbatim quote>" — <source>
- **Top 3 outcome verbatims:**
  - "<verbatim quote>" — <source>
  - "<verbatim quote>" — <source>
  - "<verbatim quote>" — <source>
- **Top 3 objections** (from sales, surveys, churn data):
  - <objection> — neutralized by <approach>
  - <objection> — neutralized by <approach>
  - <objection> — neutralized by <approach>

> If you have no VoC sources, mark `[ASSUMPTION — verify with: <source>]` on every claim. Then go get VoC.

## The promise

- **Outcome we're promising:** <specific, named outcome — e.g. "Cut your AWS bill 40% in 30 days">
- **Mechanism:** <how the product delivers it, in one sentence>
- **Proof for the promise:**
  - <named customer + result>
  - <named number + source>
  - <named testimonial / case study link>

## Differentiation

- **What only we can credibly say:** <the thing competitors literally cannot claim>
- **Competitors to differentiate from:** <named, with the angle for each>
- **What we deliberately don't say:** <claims we won't make, often because they overpromise>

## Voice and tone

- **Voice spec:** <link to brand voice doc — or fill in summary>
- **Tone for this asset:** <calm | celebratory | empathic | direct | playful — match channel + state>
- **3 words this asset must feel:** <e.g. "specific, confident, calm">
- **3 words this asset must NOT feel:** <e.g. "salesy, jargon-y, hype">

## Framework

- **Framework:** AIDA | PAS | BAB | FAB | 4U | StoryBrand | Schwartz-led | No framework
- **Why this one:** <one sentence tying framework to awareness stage>
- **(See `references/frameworks.md` for decision table.)**

## CTAs

- **Primary CTA:** <verb-first, specific outcome — e.g. "Start free trial">
- **Primary CTA destination:** <URL>
- **Secondary CTA (if any):** <only if serves a different reader>
- **Reassurance microcopy below CTA:** <"No credit card." "Cancel anytime." "Setup in 8 min.">

## Constraints

- **Channel-specific:** <char limits, banned words for the platform, file types>
- **Legal / compliance:** <required disclosures, claim substantiation, regulated category flags>
- **Brand:** <voice rules, prohibited words, required mentions>
- **Technical:** <CMS field lengths, image dimensions, video format>

## Variants required

- **Headlines:** <N — default 3>
- **CTAs:** <N — default 2>
- **Body hooks:** <N — default 2>
- **Total variant package:** <e.g. "3 headlines × 2 sub-heads × 2 CTAs = 12 combinations for testing">

## Test plan

- **Will this be tested?** Yes / No
- **If yes, test framework:** A/B | multivariate | sequential
- **Hand off testing design to:** `market-research` skill | growth team | <named owner>

## Compliance check

- [ ] No unsubstantiated superlatives ("best", "leading", "#1")
- [ ] All claims have sources
- [ ] Testimonials are real and we have permission
- [ ] Email assets: physical address + unsubscribe + truthful subject
- [ ] Regulated category (health / financial / kids)? Extra review by legal.
- [ ] Platform-specific banned terms checked.

## Humanizer pass

- [ ] Workflow step 8 — pass deliverable through `humanizer` skill before sign-off.

## Timeline

| Milestone | Owner | Date |
|---|---|---|
| Brief sign-off | <sponsor> | YYYY-MM-DD |
| First draft | <writer> | YYYY-MM-DD |
| Self-audit (`scripts/copy-check.sh`) | <writer> | YYYY-MM-DD |
| Stakeholder review | <reviewers> | YYYY-MM-DD |
| Humanizer pass | <writer> | YYYY-MM-DD |
| Production / handoff to design + eng | <owner> | YYYY-MM-DD |
| Ship | <owner> | YYYY-MM-DD |
| Post-ship review | <owner> | YYYY-MM-DD |

## Links

- VoC swipe file: <link>
- Brand voice doc: <link>
- Previous version (if rewrite): <link>
- Design mockups: <link>
- Analytics dashboard: <link>

## Open questions

- [ ] <Question> — owner: <name> — needed by: <date>
