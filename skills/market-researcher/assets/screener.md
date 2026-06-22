# Screener — <study name>

**Study:** <study name + brief link>
**Mode:** CAWI · CATI · CAPI · Intercept · Recruiter-led
**Total target n:** <…>
**Incidence assumption:** <% of frame that qualifies>
**Estimated screener length:** <2–4 minutes>
**Sample source(s):** <…>
**Quotas / cells:** <…>

---

A screener qualifies *in* the right people, qualifies *out* the wrong people, and **fills quotas without over-shooting**. Keep it short, neutral, and unsalty. See `references/sampling.md`.

---

## Consent preamble (always first)

> Thanks for your interest in this study. Participation is voluntary and you can withdraw at any time. Your responses are anonymous; we will only use them for research purposes and will not share your individual answers with any third party. The study takes approximately <X> minutes and offers a <honorarium description> for those who complete. By continuing, you confirm you are <18 / 21 / age threshold> or older.

[ ] I consent and wish to continue → continue
[ ] I do not consent → close politely

## Security / quality questions (early — terminate fast)

S1. Have you, or has anyone in your household, worked in any of the following industries in the past <12 / 24> months? *(select all that apply)*
  - Market research → **terminate**
  - Advertising / marketing → **terminate**
  - <Direct competitor industry — list> → **terminate**
  - <Sponsor's own industry, if conflict-sensitive> → **terminate**
  - None of the above → continue

S2. Have you participated in a research study in the past <30 / 60 / 90> days?
  - Yes → **terminate** (avoid professional respondents)
  - No → continue

S3. *(attention check)* To show you are reading carefully, please select "Strongly agree" for this question.
  - Strongly agree → continue
  - Any other answer → **terminate**

## Demographic qualifiers

D1. What is your age? *(open numeric, range-validated)*
  - Under <min> → **terminate**
  - Over <max> → **terminate**
  - <In range> → continue → record into age band

D2. What gender do you identify as?
  - Woman
  - Man
  - Non-binary / third gender
  - Prefer to self-describe: ___
  - Prefer not to say
  → **quota: <fill>**

D3. In which region / state / market do you currently live?
  - <List relevant regions / states>
  - None of the above → **terminate**
  → **quota: <fill>**

D4. Which of the following best describes your household income (pre-tax, last year)?
  - <Bracket 1>
  - <Bracket 2>
  - …
  - Prefer not to say
  → **quota: <fill> / soft-quota**

## Category / behavior qualifiers

C1. Which of the following <categories / brands / activities> have you <purchased / used / done> in the past <3 / 6 / 12> months? *(select all that apply, rotate order)*
  - <Item 1>
  - <Item 2>
  - <Item 3>
  - <Item 4>
  - None of the above → **terminate**
  → require ≥ 1 of <qualifying items>

C2. How often do you <do behavior>?
  - <N> times per week or more
  - <N> times per month
  - Less than once per month → **terminate** (too light)
  - Never → **terminate**

C3. Are you the primary decision-maker for <category purchases> in your household?
  - Yes, alone
  - Yes, jointly
  - No → **terminate** (route to PDM only)

## Closing / scheduling (qual studies only)

Q1. Are you available on any of the following dates? *(select all that apply, rotate)*
  - <Date / time 1>
  - <Date / time 2>
  - <Date / time 3>
  - None of the above → put on standby list

Q2. Do you have access to a <device / camera / quiet space / specific stimuli>?
  - Yes
  - No → **terminate** (if required)

Q3. Best phone / email to reach you at: ___

---

## Quota grid

| Cell | Definition | Target n | Achieved |
|---|---|---|---|
| <Cell A> | <criteria> | <n> | <n> |
| <Cell B> | <criteria> | <n> | <n> |
| <Cell C> | <criteria> | <n> | <n> |
| **Total** | | <n> | <n> |

## Over-recruit plan

- Recruit <X%> over target to absorb no-shows (qual) or drop-outs (quant).
- Honorarium: <amount + delivery method + within-N-days commitment>.

## Confirmation & comms (qual only)

- **24-hour confirmation** call / SMS / email.
- **1-hour reminder** the day of.
- **Cancellation policy:** notify <X hours ahead> for full honorarium.

## Open questions

- [ ] <Question> — owner: <name>
