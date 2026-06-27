# Lifecycle email — <email name>

**Brief link:** <link to filled copy-brief.md>
**Lifecycle type:** Welcome | Activation | Re-engagement | Win-back | Renewal | Upgrade | Transactional
**Trigger:** <signup / day 7 / 30-day inactive / cancellation / renewal-14d / threshold-hit>
**Audience:** <free signup / trial user / paid user / churned / cohort>
**Single goal:** <e.g. "Connect first integration" / "Upgrade to Pro" / "Reactivate paid subscription">

---

## Subject line variants (5)

| Variant | Subject | Char count | Why |
|---|---|---|---|
| A | <e.g. "{first_name}, you're 2 steps from your first report"> | <…> | <rationale> |
| B | <e.g. "Your first report — quick walkthrough"> | <…> | <rationale> |
| C | <e.g. "Did we lose you?"> | <…> | <rationale — re-engage only> |
| D | <e.g. "Your trial ends in 3 days"> | <…> | <rationale — urgency only when real> |
| E | <e.g. "Three things to try this week"> | <…> | <rationale> |

> Match urgency to reality. Manufactured urgency = brand damage. Real deadlines (trial-end, renewal) = strong subject material.

## Preview text variants

| Variant | Preview | Char count |
|---|---|---|
| A | <e.g. "Connect your first data source — takes 8 minutes."> | <…> |
| B | <e.g. "Plus three things to try this week."> | <…> |

---

## Body — Variant A

### Greeting

> Hi {first_name},

### Opener (1–2 lines)

<Acknowledge context. e.g.:
- Welcome: "Welcome to {product}. Glad you're here."
- Activation: "You signed up last week. Have you tried {feature} yet?"
- Re-engagement: "It's been a while. Here's what's new since you've been gone."
- Win-back: "You cancelled in {month}. We changed three things since then."
- Renewal: "Your subscription renews on {date} for ${amount}."
- Transactional: "Your invoice for {month} is ready.">

### Body (≤ 150 words for marketing, ≤ 80 for transactional)

<One paragraph or short bulleted list. Outcome → action.

- For activation: focus on the next step that gets them to value.
- For re-engagement: lead with what's new + a reason to come back.
- For renewal: state the facts. Don't manipulate.
- For upgrade: name the threshold they crossed and the value of upgrading.>

### CTA (single)

> **[<Button text — verb-first>]**

CTA copy variants:
- <Welcome / activation: "Connect my first integration">
- <Re-engage: "See what's new">
- <Win-back: "Try {product} again, 30% off">
- <Renewal: "Update payment method">
- <Upgrade: "Upgrade to Pro">

### Sign-off

> — <Name or team>, <Company>

### PS (optional, 1 line)

<Use for: hint of next email, link to docs, low-pressure secondary action. e.g. "PS: If you'd rather see a 2-min walkthrough first, [watch here].">

---

## Footer (every commercial email)

- **Company name** + **physical mailing address** (CAN-SPAM required)
- **Unsubscribe link** ("Unsubscribe from all marketing emails")
- **Update preferences** (granular: marketing vs transactional)
- **View this email in your browser** (a11y)

---

## Lifecycle-specific guidance

### Welcome email
- Send within 1 minute of signup.
- Single CTA: get to first value, not "explore the app".
- Welcome email open rates ~50%+; use this attention wisely.

### Activation email (day 1–7)
- Trigger on behavior, not date if possible.
- Name the specific next step.
- Show the value, not the feature.

### Re-engagement (30–60 days inactive)
- Lead with what's changed.
- Lower the friction: "no signup, you're already in".
- Single soft CTA.

### Win-back (post-cancellation)
- Acknowledge the cancellation.
- Tell them what changed (be specific).
- Offer something — discount, new tier, white-glove migration.

### Renewal reminder (30 / 14 / 7 days out)
- State the date, amount, plan clearly.
- Make updating payment easy (1-click if possible).
- Offer the upgrade-to-annual discount if applicable.

### Upgrade prompt (threshold hit)
- Name the threshold: "You used 8 of 10 seats this month."
- Show the value of upgrading.
- Make it 1-click.

### Transactional (invoice, receipt, confirmation)
- Information first. Brand voice second.
- Single CTA if any ("View invoice" / "Download receipt").
- Brief enough to read on glance.

---

## Anti-patterns

- [ ] No multiple CTAs (max 2; prefer 1)
- [ ] No vague subject lines ("Newsletter Vol. X", "Important update")
- [ ] No "[Action Required]" unless action is actually required
- [ ] No exclamation marks in subject
- [ ] No emoji-stuffed subject lines for B2B
- [ ] No fake urgency
- [ ] No long company intro
- [ ] No multiple unrelated topics in one email
- [ ] No "click here" CTA
- [ ] No image-only emails
- [ ] No `bit.ly` short links
- [ ] No "View this in your browser" as the only CTA
- [ ] No `{first_name|there}` fallback that fires often (audit the data)

---

## Compliance check

- [ ] Physical mailing address in footer
- [ ] Unsubscribe link present
- [ ] Truthful subject line
- [ ] Granular unsubscribe (marketing vs transactional)
- [ ] If sending to EU: GDPR-compliant
- [ ] If sending to Canada: CASL-compliant
- [ ] Preference center updated when user changes settings

---

## Self-audit

- [ ] Body ≤ 150 words (marketing) or ≤ 80 words (transactional)
- [ ] Single CTA above the fold
- [ ] Subject + preview as a pair (don't repeat)
- [ ] Mobile-optimized (60%+ of opens are mobile)
- [ ] Plain-text version included (HTML email)
- [ ] No spam-trigger word clusters
- [ ] Humanizer pass complete

---

## Test plan

- **A/B test:** subject line first.
- **Volume needed:** depends on list size; aim for statistical power.
- **Metrics:** open rate, click rate, conversion rate to the goal action.
- **Hand off testing design to:** `market-research` skill or growth team.
