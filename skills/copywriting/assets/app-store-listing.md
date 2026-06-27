# App Store Listing (ASO copy)

**Brief link:** <link to filled copy-brief.md>
**App:** <name>
**Store:** Apple App Store | Google Play Store | both
**Category:** <Productivity / Business / Education / etc.>

> ASO copy is one of the highest-leverage things you'll write. The icon, app name, subtitle, and screenshots are the entire conversion funnel.

---

## Apple App Store

### App name (≤ 30 chars)

| # | Variant | Chars | Notes |
|---|---|---|---|
| A | <"Linear"> | 6 | Pure brand |
| B | <"Linear — Issue Tracking"> | 23 | Brand + category keyword |
| C | <"Linear: Project Management"> | 27 | Brand + broader keyword |

> Apple ranks heavily on the app name. Include 1 high-volume keyword if not damaging the brand.

### Subtitle (≤ 30 chars)

> Shown under the app name on the App Store. Critical for ranking.

| # | Variant | Chars |
|---|---|---|
| A | <"Plan, build, and ship faster"> | 28 |
| B | <"Issue tracking that doesn't suck"> | 31 — too long, trim |
| C | <"Built for software teams"> | 24 |

### Promotional text (≤ 170 chars)

> Above the description. Editable without app review — use it for limited-time messaging.

<e.g. "New: Roadmap view, AI triage, and 30% faster sync. Try free — no signup needed for read-only access.">

### Description (≤ 4,000 chars)

#### Opening paragraph (above the fold — most users see this only)

<e.g. "Linear is the issue tracking tool built for high-performance software teams. Track issues, plan sprints, and ship faster with a tool designed for speed and focus.">

> First 2–3 lines visible without "more". Make them count.

#### Body sections

**What's in [App]:**

- <Feature framed as outcome — e.g. "Track issues in seconds, not minutes">
- <Feature framed as outcome — e.g. "Plan sprints with drag-and-drop ease">
- <Feature framed as outcome — e.g. "Integrate with GitHub, Slack, Figma">
- <Feature framed as outcome — e.g. "Keyboard-first, lightning-fast">
- <Feature framed as outcome — e.g. "Built for offline, syncs instantly">

**For software teams:**

- Engineering teams
- Product managers
- Designers
- Anyone shipping software

**Built by people who ship software, for people who ship software.**

<Close with social proof or named customer mention.>

#### Anti-patterns in description
- [ ] No "industry-leading" / "best-in-class"
- [ ] No keyword stuffing
- [ ] No emoji-heavy decoration
- [ ] No long marketing prose (users skim)

### Keywords (≤ 100 chars total, comma-separated)

> Apple-specific. Not visible to users. Influences search ranking.

<e.g. `issue tracker,project management,bug tracker,product roadmap,sprint planning,kanban,gtd,jira alternative`>

> Use `scripts/char-count.py keywords` to count.

### What's New (per version, ≤ 4,000 chars)

> Release notes. Shown at top of listing when updated.

<e.g.:
> Version 2.4.0 — Roadmap view, AI triage, faster sync.
>
> • New: Roadmap view for visualizing initiatives across cycles
> • New: AI triage suggests labels and assignees
> • 30% faster sync with our new background engine
> • Fixed: 7 reported issues — thanks for the feedback>

### Screenshots (10 max, brief for design)

| Screenshot | Purpose | Caption copy |
|---|---|---|
| 1 | Hero / value | <"Issue tracking built for speed"> |
| 2 | Top feature | <"Keyboard-first navigation"> |
| 3 | Top feature | <"AI-powered triage"> |
| 4 | Integration | <"Connect to GitHub, Slack, Figma"> |
| 5 | Social proof | <"Trusted by 12,000 teams"> |

> Captions should be readable in store thumbnail. Aim for ≤ 4 words.

### App Preview video (optional, ≤ 30s)

- **Opening shot:** <description>
- **Middle:** <description — show 2–3 key features>
- **End frame:** <CTA + brand>

---

## Google Play Store

### App title (≤ 30 chars)

| # | Variant | Chars |
|---|---|---|
| A | <"Linear"> | 6 |
| B | <"Linear — Issue Tracking"> | 23 |

### Short description (≤ 80 chars)

> Above the long description. Critical for conversion.

<e.g. "Issue tracking and project management for high-performance software teams.">

### Full description (≤ 4,000 chars)

Same as Apple description but adjusted for Play Store norms:

- Play Store users tolerate slightly longer descriptions
- Bullet lists work well
- Include keyword variations (Play indexes the description for search)
- End with a clear CTA

#### Anti-patterns
- [ ] No keyword stuffing (Play penalizes)
- [ ] No fake reviews / testimonials
- [ ] No competitor TM mentions
- [ ] No deceptive screenshots

### Categories
- Primary: <…>
- Secondary: <…>

### Tags
<5 max — use sparingly>

### Screenshots (8 max + 1 feature graphic)

Same structure as Apple section.

### Feature graphic (1024×500)

- **What it shows:** <description>
- **Headline overlay:** <≤ 5 words>

### Promo video (YouTube link)

- Auto-plays on listing
- ≤ 30 seconds ideal
- Caption + sound-off optimized

---

## What works for ASO copy

- **Keyword in the title** (boosts ranking; Apple > Play).
- **Subtitle / short description** does serious ranking work — use the highest-volume keyword that doesn't damage the brand.
- **First 2 lines of description** convert; everything else is for ranking.
- **Screenshots tell the story**; very few users read the description.
- **Localize for top markets**. ASO copy translated well to es-MX, pt-BR, ja-JP, de-DE often doubles installs in those regions.

## What fails for ASO copy

- **Keyword stuffing** in description (Play penalizes).
- **Generic descriptions** indistinguishable from competitors.
- **Marketing-speak heros**: "Welcome to the future of X."
- **Hidden pricing** (Apple requires in-app purchase disclosure).
- **Screenshots without captions.**
- **Long videos that don't get to the value in 5s.**

---

## Compliance check

- [ ] No misleading screenshots / videos
- [ ] No fake reviews (both stores ban)
- [ ] No competitor name in title / subtitle
- [ ] In-app purchases / subscriptions clearly disclosed
- [ ] Privacy policy URL present
- [ ] Age rating accurate
- [ ] No banned content for the category (see Apple / Google guidelines)
- [ ] If health / financial / kids category: extra review

---

## Self-audit

- [ ] `scripts/char-count.py aso` passes all fields
- [ ] App name + subtitle includes one high-volume keyword
- [ ] First 2 lines of description sell the app
- [ ] Screenshots tell a clear story with captions
- [ ] Keywords field uses the full 100 chars
- [ ] Localized versions planned for top markets
- [ ] No banned anti-patterns
- [ ] Humanizer pass complete

---

## Test plan

- **App name / subtitle A/B**: Apple's product page optimization (custom product pages + tests)
- **Screenshots A/B**: highest-impact ASO variable; test order and content
- **Description**: less impact on conversion, more on ranking; test keyword density
- **Hand off** test design to growth team

---

## Localization

| Market | Language | Translated? | Reviewed in-market? |
|---|---|---|---|
| US | en-US | n/a | n/a |
| Mexico | es-MX | Yes / No | Yes / No |
| Brazil | pt-BR | Yes / No | Yes / No |
| Germany | de-DE | Yes / No | Yes / No |
| Japan | ja-JP | Yes / No | Yes / No |
| (add as needed) | | | |

See `references/localization.md` for ASO localization rules.
