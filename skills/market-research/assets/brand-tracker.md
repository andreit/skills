# Brand tracker — <brand>

**Business question:** How is brand health changing over time, in which segments, vs which competitors?
**Decision to inform:** Marketing investment allocation · Campaign effect read · Brand-strategy adjustments
**Brief:** <link to research-brief.md>
**Cadence:** Continuous · Quarterly waves · Bi-annual waves *(declare and stick to it)*
**Sample per wave:** n = <300–500 per market, per wave; ≥ n per priority segment>
**Markets:** <…>
**Wave 1 start:** YYYY-MM-DD

---

A brand tracker measures the **brand funnel** (awareness → familiarity → consideration → preference → trial → repeat → advocacy), **brand equity** (Aaker / Keller dimensions), and **NPS** (Reichheld) at a stable cadence so that change can be attributed to marketing / product / market activity. See `references/brand.md`.

---

## Funnel metrics (every wave, same wording, same order)

| Metric | Question | Scale |
|---|---|---|
| **Unaided awareness** | "When you think of <category>, what brands come to mind?" | Open-end → coded |
| **Aided awareness** | "Which of the following have you heard of?" | Multi-select |
| **Familiarity** | "How familiar are you with each?" | 1–5 grid |
| **Consideration** | "Which would you consider for your next <purchase>?" | Multi-select |
| **Preference** | "If you had to choose one for your next purchase, which would it be?" | Single-select |
| **Trial / past usage** | "Which have you <used / bought> in the past <window>?" | Multi-select |
| **Repeat / current usage** | "Which do you currently <use / buy>?" | Multi-select |
| **Advocacy (NPS)** | "How likely are you to recommend <brand>?" | 0–10 |

> **Discipline:** never change wording or order between waves. Wording change resets the trend.

## Brand-equity dimensions (Aaker / Keller, adapted)

For each priority brand, ask agreement on a 5-point Likert scale:

- "<Brand> is a brand I trust."
- "<Brand> is for people like me."
- "<Brand> is high quality."
- "<Brand> is innovative / modern."
- "<Brand> is worth what I pay for it."
- "<Brand> stands for something I agree with." *(values / purpose)*
- "<Brand> would be missed if it disappeared tomorrow." *(consequentiality test)*

## Driver / image associations

Multi-select grid: which of these <attributes> do you associate with each brand? *(rotate brands; "None of these" anchored)*

## Marketing recall (optional)

- *(unaided)* "Which brands have you seen any advertising or marketing for in the past <30 / 60 / 90> days?"
- *(aided, per brand)* "Have you seen any advertising for <brand> recently?"
- *(if recalled)* "Where did you see it?" *(channels list)*
- *(if recalled)* "What do you remember about it?" *(open-end)*

## NPS verbatims (every wave)

- "What's the main reason for your score?" *(asked after NPS; coded into themes; tracked over time)*

## Sample plan per wave

- **Total n:** <…>
- **Quotas:** age × gender × region × category-usage (matched to category universe).
- **Boost cells:** <if priority segments require ≥ n>
- **Weighting:** to category universe; document weight efficiency each wave.
- **Recruitment:** consistent panel partner(s) across waves to limit panel-effect drift.

## Cuts to read

- Total category buyers.
- Brand-user vs non-user (per priority brand).
- Heavy vs medium vs light category users.
- Priority demographic / segment cells.

## Read-out cadence

- **Wave dashboard:** N+10 business days post field close. Funnel + equity + NPS, with statistically-significant deltas marked.
- **Quarterly deep-dive:** add driver analysis, marketing recall, verbatim themes, implications.
- **Annual brand-health review:** full year trends + competitive position + recommendations.

## Significance testing

- Use a two-proportion z-test for binary metrics (awareness, consideration, etc.) wave-over-wave.
- Mark significance at 95% CL.
- Do **not** declare a "trend" from a single wave-over-wave shift; require 2 consecutive waves directionally consistent + significant.

## Implications playbook

| Pattern | Likely implication | Owner |
|---|---|---|
| Awareness ↑, consideration flat | Top-of-funnel works, mid-funnel needs help (proof, social proof, distribution). | marketing |
| Consideration ↑, preference flat | Differentiation or category-positioning is weak. | brand / product |
| Preference ↑, trial flat | Distribution / availability / friction. | sales / channel |
| Trial ↑, repeat ↓ | Product or value-for-money issue. | product / pricing |
| NPS ↑, repeat flat | Advocacy without follow-through — measurement or moment-of-truth issue. | CX / product |

## Limitations

- Self-report at the population level; not a measure of in-moment behavior.
- Funnel metrics are correlational; attribution to specific campaigns requires lift studies / MMM / experimentation.
- Trend integrity depends on wording / order / sample-source stability.

## Open questions

- [ ] <…>
