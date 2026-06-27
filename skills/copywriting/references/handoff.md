# Handoff

Copywriting is one phase of a longer chain. Where the work goes next, and where the upstream work *should* have come from. Use these routing rules to avoid duplicating work and to keep the discipline boundaries clean.

## Upstream — what should already exist

Before you write copy, these things should be locked. If they aren't, route to the right skill first.

| Missing input | Route to | Why |
|---|---|---|
| Positioning / ICP / value proposition | `product-strategy` | You need a defined audience and a defined "why us" before you can write headlines for them. Don't invent positioning while writing copy. |
| Pricing model / packaging | `product-strategy` | Can't write a pricing page without the tier structure. |
| Customer research / VoC data | `market-research` or user-provided | Copy without VoC is a guess. Surface this gap and ask. |
| Brand voice spec | (Internal brand team) or `references/voice-and-tone.md` | If no spec exists, build a one-pager before writing. |
| Product naming for new feature | This skill (`naming` workflow) | Owned here. |

If any of the upstream inputs are missing and critical, stop, surface it, and route.

## Downstream — where copy goes next

After copy is drafted and humanized, route to:

| What | Route to | Why |
|---|---|---|
| "Which headline converts better?" | `market-research` | Concept test / A/B test design. |
| "Test the email subject line variants." | `market-research` | Sample design, statistical power, holdout. |
| Final humanizer pass on draft | `humanizer` | Mandatory step in workflow. |
| Visual identity for the asset | `brand-guidelines` (if Anthropic) or design team | Copy and visual are separate disciplines. |
| Coding the landing page | Engineering / web dev | Copy ≠ code. |
| Tracking setup for the asset | Analytics / marketing ops | Pixel, UTM, conversion event. |
| Translation / localization | Localization team + `references/localization.md` | Direct translation rarely works for marketing copy. |
| Legal / compliance review | Legal team + `references/compliance.md` | Especially for regulated categories. |
| Internal launch comms | `internal-comms` | "Here's how to talk about the launch internally" is a different deliverable. |
| Sales enablement (battlecards, decks) | Could stay here for short copy, otherwise sales/marketing | Bigger deliverables = different skill. |
| PR pitches / journalist outreach | Stays here for the press release; outreach is PR firm / comms team | Press release copy is in-scope; outreach strategy is not. |

## Cross-skill collaboration

Some workflows span multiple skills. Note the sequence:

### "Launch a new product"

1. **Strategy** (`product-strategy`) — positioning, GTM, target buyer, key messages.
2. **Research** (`market-research`) — concept test, message test if budget allows.
3. **Backlog** (`product-backlog`) — product requirements, what's actually shipping.
4. **Copywriting** (this skill) — landing page, ads, emails, press release, case studies.
5. **Humanizer** (`humanizer`) — pass over every deliverable.
6. **Brand / design** — visual identity for the launch.
7. **Internal comms** (`internal-comms`) — internal launch update, sales enablement.

### "Improve homepage conversion"

1. **Research** (`market-research`) — VoC mining from existing customers and lost deals.
2. **Copywriting** (this skill) — rewrite hero, CTA, social proof, objection sections.
3. **Humanizer** (`humanizer`) — pass.
4. **Test** (`market-research`) — A/B test new vs old hero.

### "Launch a new ad campaign"

1. **Strategy** — buyer, channel, budget, goal (already done if you're here).
2. **Copywriting** (this skill) — variants per platform.
3. **Humanizer** — pass on every variant.
4. **Compliance** — check banned terms per platform.
5. **Test** (`market-research`) — A/B variants in-platform.
6. **Iterate** — top performers feed next round.

### "Name a new feature"

1. **Copywriting** (this skill, `naming` workflow) — generate, filter, present finalists.
2. **Legal** — TM clearance for finalists.
3. **Backlog** (`product-backlog`) — finalist locked, update specs / docs / UI strings.

## When something is out of scope entirely

| Request | Route |
|---|---|
| "Write a 3,000-word SEO article on X" | Out of repo. Use a content-writing tool or a writer. |
| "Run a full SEO audit" | Out of repo. Technical SEO tool. |
| "Plan a paid media budget" | Out of repo. Performance marketing skill. |
| "Set up email automation flows" | Out of repo (this skill writes the copy; ops/eng implements the flow). |
| "Design the visual identity" | `brand-guidelines` (if Anthropic) or designer. |
| "Code the landing page" | Engineering. |
| "Run the social media account" | Out of repo. Community / social skill. |
| "Generate ad creative (images / video)" | Out of repo. |

## Internal vs external audience

This is a frequent confusion. The dividing line:

| Audience | Skill |
|---|---|
| Customers (prospects or paying) | `copywriting` |
| Prospective hires (careers pages, recruiting emails) | `copywriting` (it's external marketing) |
| Investors (pitch decks, investor updates as fundraising) | Borderline — pitch deck is `copywriting`, ongoing investor update is `internal-comms`. |
| Employees (status updates, FAQs, all-hands) | `internal-comms` |
| Press / journalists (press releases, pitches) | `copywriting` (press release); PR comms outside repo. |
| Partners / channel resellers (sales enablement) | Borderline — short asset (battlecard) = `copywriting`; comprehensive program = sales ops. |

When unclear, ask: who is the reader? If it's a customer or someone you're trying to win over, this skill. If it's a teammate, `internal-comms`.

## "I'm not sure where this fits"

When in doubt:

1. **State the boundary clearly.** "This is outside copywriting because it's [reason]."
2. **Name the correct skill or external function.**
3. **Don't try to do it anyway.** Doing out-of-scope work poorly damages trust in the skill.

Example response: "Designing the visual identity for this launch is outside this skill — that's `brand-guidelines` or your design team. I can help write the copy that goes inside the visual once you have it."
