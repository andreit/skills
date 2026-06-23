# NPS / CSAT / CES program — <brand>

**Business question:** How loyal / satisfied / low-effort is the customer experience, where are the drivers, what changes the trajectory?
**Decision to inform:** CX investment prioritization, churn-risk intervention, journey-stage redesign
**Brief:** <link to research-brief.md>

| Metric | Question | Scale | Cadence |
|---|---|---|---|
| **NPS** (Reichheld) | "How likely are you to recommend <brand> to a friend or colleague?" | 0–10 | Relationship (quarterly) + transactional (post-event) |
| **CSAT** | "How satisfied are you with <experience>?" | 1–5 (or 1–7) | Transactional |
| **CES** (Customer Effort Score) | "<Brand> made it easy for me to <handle my issue>." | 1–7 agreement | Transactional |

---

NPS measures **growth health** (loyalty / advocacy), CSAT measures **moment satisfaction**, CES measures **friction**. Don't conflate. See `references/brand.md`.

---

## Program design

### Relationship NPS

- **Audience:** customers ≥ <90 days> tenure.
- **Cadence:** quarterly wave.
- **Sample:** stratified by tenure / segment / region; respondent fatigue cap (no more than once per quarter).
- **Channel:** in-app · email · SMS (consistent across waves).
- **Length:** ≤ 3 questions (NPS + driver open-end + 1–2 diagnostics).

### Transactional NPS / CSAT / CES

- **Trigger:** after a defined journey event (signup, first value, support ticket close, renewal, churn).
- **Cadence:** continuous, with throttling (e.g. max 1 survey / customer / 30 days across all triggers).
- **Sample:** all triggers, optionally sampled if volume is too high.
- **Length:** 1–3 questions max.

## Question wording (canonical — do not paraphrase)

NPS — *"How likely are you to recommend <brand> to a friend or colleague?"* (0–10)

CSAT — *"Overall, how satisfied were you with <experience>?"* (1–5: Very dissatisfied → Very satisfied)

CES — *"<Brand> made it easy for me to <handle my issue / accomplish my goal>."* (1–7: Strongly disagree → Strongly agree)

**Driver open-end (always after the score):** *"What is the main reason for your score?"*

## Calculation

- **NPS** = % Promoters (9–10) − % Detractors (0–6). Range: −100 to +100. Passives (7–8) excluded.
- **CSAT** = % Top-2-box (4 + 5 on a 5-point scale) is the most common operational definition.
- **CES** = mean score; or % Top-2-box (6 + 7 on a 7-point scale).

## Driver analysis

- Code the open-end into a stable taxonomy (positive themes + negative themes).
- For each theme, compute its **NPS lift** (NPS of respondents who mention the theme − NPS of those who don't).
- Themes with the largest negative NPS lift = the biggest detractor drivers = priority fixes.

## Closing the loop

- **Detractor outreach:** within 48 hours of response, contact every detractor (if opted in) and resolve. Track resolution.
- **Promoter activation:** invite high-NPS customers into reviews / case studies / referral programs.
- **Operational dashboard:** route detractor feedback to the owning team in near-real-time.

## Read-out cadence

- **Weekly:** transactional dashboard (CSAT, CES, NPS by event), volume, response rate, top 3 negative themes.
- **Monthly:** relationship NPS rolling read with significance test vs prior month.
- **Quarterly:** full driver analysis, segment cuts, recommendations.

## Cuts to plan

- Segment (if a segmentation exists).
- Tenure cohort.
- Plan / tier.
- Channel / device.
- Region.
- Touchpoint (transactional only).

## Health vs growth interpretation

- NPS by itself is **directional, not predictive**. Pair with:
  - **Retention rate** (the real loyalty proof).
  - **Word-of-mouth / referral rate** (advocacy proof).
  - **Repeat purchase rate** (commercial proof).
- A rising NPS with flat retention = a measurement artifact or detractor self-selection.
- A falling NPS with rising retention = price-trapped customers (warning sign).

## Pre-registered intervention triggers

- **Alert** if NPS drops > 5 pts wave-over-wave with statistical significance.
- **Investigate** if a single driver theme accounts for > 30% of detractor verbatims for 2 consecutive waves.
- **Escalate** if CSAT for a specific journey event drops below <X%>.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | CX / product / support |

## Limitations

- NPS has a known **scale-use bias** by culture / region; don't compare absolute NPS across countries without adjustment.
- Respondent self-selection: angry and delighted customers are over-represented in transactional NPS unless throttled / sampled.
- "Detractor → would actually churn" is a probabilistic, not deterministic, link.
- Single-question metrics are easy to game (door-stop surveys, end-of-call coaching).

## Open questions

- [ ] <…>
