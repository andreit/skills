# Metrics

A good PM measures **a few things deeply**, not many things shallowly. The two core artifacts: a **North Star Metric** (the one number that captures product value) and a **KPI tree** (how that number decomposes into things teams can act on).

## The North Star Metric (Sean Ellis / Amplitude)

The North Star Metric (NSM) is **the single metric that best captures the core value your product delivers to customers**. When this number grows, the business grows over time.

### Properties of a good NSM

- **Captures customer value** — when it goes up, customers benefit.
- **Predicts long-term business outcomes** — leads revenue / retention.
- **Actionable** — the team can influence it.
- **Understandable** — a non-PM should grasp it in one sentence.
- **Measurable** — clear definition, repeatable measurement.

### Examples

| Company | Likely NSM | Why |
|---|---|---|
| Spotify | Time spent listening | Direct measure of value delivered. |
| Airbnb | Nights booked | Captures both demand (guests) and supply (hosts). |
| Slack | Messages sent in active workspaces | Distinguishes vanity signup from real use. |
| Netflix | Hours streamed | Direct value proxy. |
| Stripe | Payment volume processed | Direct value to merchants. |

### Anti-NSMs (vanity metrics)

| Don't use | Why |
|---|---|
| Total signups | Trivially grows; doesn't capture value. |
| Total users | Same — "user" without engagement is noise. |
| Page views | Doesn't distinguish good UX from frustrated re-loads. |
| App downloads | Distribution metric, not value metric. |
| Likes / followers | Engagement theater. |

### The L-shaped framing (Amplitude)

Engagement metrics shape:

- **L1 (Latest)** — used in the last 30 days. Loose definition of "active".
- **L7** — used in 7 of the last 28 days. Healthier signal.
- **L28** — used in 28 of the last 28 days. Daily-habit product.

For most products, **L7** is the sweet spot: tighter than DAU/MAU, looser than daily use.

### Output format

```markdown
# North Star Metric

## NSM
<metric name + definition in one sentence>

## Current value
<number, observed date, source>

## Target (12 months out)
<number + rationale>

## Why this metric
<2-3 sentences. What customer value does this capture? Why not alternatives?>

## How it's measured
<Event name(s), aggregation, edge cases.>

## Input metrics (drive the NSM)
1. <metric> — <relationship to NSM>
2. <metric> — <relationship>
3. <metric> — <relationship>

## Guardrail / counter-metrics
- <metric> — must NOT regress beyond <threshold>
- <metric> — must NOT regress beyond <threshold>

## Review cadence
<weekly / monthly>

## Open questions
- [ ] <question>
```

Template: `assets/north-star.md`.

## KPI trees (Petra Wille)

Once you have an NSM, decompose it into a **tree** of inputs that teams can directly influence.

```
Company outcome:       Revenue growth
  ↓
Product outcome (NSM): Active users × Revenue per user
  ↓                       ↓
Inputs:           Acquisition × Activation × Retention   |  Plan price × Plan mix × Expansion
  ↓
Team levers:      [Marketing-team levers] [Onboarding-team] [Lifecycle-team] | [Pricing-team] [Sales-team]
```

### KPI tree rules

1. Each child explains its parent (algebra holds: parent = f(children)).
2. Each leaf is **owned by exactly one team**.
3. The tree is **flat enough** to fit on a page (typically 3–4 levels).
4. **Vanity metrics never appear**. If a node doesn't explain the parent, cut it.

Template: `assets/kpi-tree.md`.

## Lead vs lag

| | **Lead** | **Lag** |
|---|---|---|
| **What** | Predictor of future outcome | Measure of past outcome |
| **Frequency** | Continuous, fast | Periodic, slow |
| **Influence** | Team can directly move | Outcome of many factors |
| **Examples** | First-week activation, trial-to-paid conversion, weekly retention | Quarterly revenue, annual churn |

OKRs should use a mix. Pure-lag OKRs leave teams unable to course-correct mid-quarter; pure-lead OKRs lose strategic relevance.

## HEART framework (Google UX)

Five categories for UX metrics:

| Category | What it measures | Example |
|---|---|---|
| **Happiness** | Satisfaction, perceived ease | NPS, CSAT, satisfaction survey |
| **Engagement** | Depth of usage | Sessions / user, time on task |
| **Adoption** | New users / new feature usage | % of WAU using feature X |
| **Retention** | Returning users | N-day retention, churn rate |
| **Task success** | Efficiency + completion | Task completion rate, error rate |

Pair with **Goals / Signals / Metrics** for each:
- **Goal** — what the user accomplishes.
- **Signal** — observable behavior that indicates success / failure.
- **Metric** — quantified version of the signal.

HEART is great for **feature-level** measurement. Don't try to make all 5 dimensions matter equally — pick 1–2 per feature.

## AARRR / Pirate Metrics (Dave McClure)

Funnel for growth-stage products:

| Stage | Question | Example metric |
|---|---|---|
| **Acquisition** | How do users find us? | Signups / week from each channel |
| **Activation** | First "aha" experience? | % of signups reaching key moment in session 1 |
| **Retention** | Do they come back? | Day-7, Day-28 retention curves |
| **Referral** | Do they invite others? | Viral coefficient, referral-driven signups |
| **Revenue** | Do they pay? | ARPU, LTV, conversion |

AARRR works well as a **diagnostic framing** when you don't know where the funnel leaks. Less useful as a steady-state framework for a mature product (use NSM + KPI tree).

## Vanity-metric anti-patterns

A vanity metric is a number that:
- Goes up over time without effort.
- Doesn't translate to actionable decisions.
- Can't fall (so success looks identical to failure).

| Vanity | Better |
|---|---|
| Total signups | New activated users this period |
| Total users | L7 / L28 active users |
| Page views | Time-to-value or task-completion rate |
| Likes / shares | Replies / saves / actions taken |
| MQLs | SQLs or paying customers |
| Lines of code | Outcome shipped |
| Hours worked | Outcome shipped |

### The vanity test

Ask: *"If this number doubled, would my decisions change?"* If no → vanity.

## When metrics mislead

Even good metrics can mislead. Watch for:

- **Survivorship bias** — measuring only the users who stayed; missing the ones who churned.
- **Goodhart's Law** — "when a measure becomes a target, it ceases to be a good measure." Teams optimize the metric, not the outcome it represented.
- **Watermelon dashboards** — green on top, red inside. Aggregate metric looks healthy; segments are bleeding.
- **Selection bias in cohorts** — comparing groups that weren't randomly assigned.
- **Vanity proxies** — measuring something correlated with value, not value itself.

## Instrumentation tips

- **Name events consistently.** `<noun>_<verb_past_tense>` (e.g. `subscription_canceled`, `report_generated`).
- **Schema first.** Document properties per event before shipping. Otherwise data warehouse becomes unusable in 6 months.
- **Server-side > client-side** for revenue / billing / security-relevant events. Client-side can be blocked.
- **PII discipline.** Never log raw email, payment data, or any user-identifying string in event properties unless the data-classification policy explicitly allows.
- **Validate before trust.** New dashboards should be cross-checked against a known-good source for the first month.

## Output formats

- `assets/north-star.md` — North Star Metric definition.
- `assets/kpi-tree.md` — KPI tree.

## Anti-patterns

- ❌ **Multiple "North Stars."** There can only be one.
- ❌ **NSM = revenue.** Revenue is a lag indicator; the NSM should *drive* revenue.
- ❌ **No counter-metrics.** Without guardrails, teams over-optimize one number at the cost of others.
- ❌ **KPI tree that doesn't balance algebraically.** Children that don't compose to the parent → the tree lies.
- ❌ **Same metrics on every dashboard.** Different stakeholders need different cuts; one universal dashboard fits no one.
- ❌ **Measuring before instrumenting properly.** Bad event data poisons all downstream analysis.
- ❌ **Acting on a single data point.** Wait for trend; check segment cuts; replicate.
