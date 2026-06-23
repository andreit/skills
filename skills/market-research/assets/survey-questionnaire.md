# Survey questionnaire — <study name>

**Study:** <study name + brief link>
**Mode:** CAWI · CATI · CAPI · In-app · IVR
**Estimated length:** <12–15 minutes is the comfort zone for CAWI; 8–10 for mobile>
**Sample size (n):** <…> *(see `scripts/sample-size.py`)*
**Quotas:** <…>
**Fielding window:** YYYY-MM-DD → YYYY-MM-DD
**Pilot before full launch:** Yes (n ≥ 20–30 soft launch)

---

**Before fielding:** run `scripts/survey-check.sh <this file>` and address every WARN / FAIL. See `references/quantitative.md` for scale design and `references/bias.md` for question-writing pitfalls.

---

## Consent preamble

> Thanks for participating. Your responses are anonymous and will be used for research purposes only. Participation is voluntary and you can withdraw at any time. The survey takes approximately <X> minutes. By continuing, you confirm you are <age threshold>+ and consent to take part.

[ ] I consent → continue
[ ] I do not consent → close

## Section S — Screening (if any qualifiers beyond the screener)

S1. <Question stem.>
  - Option 1
  - Option 2
  - Option 3
  - Prefer not to say

## Section A — Awareness & familiarity

A1. Which of the following <brands / products / services> have you **heard of** before today? *(select all that apply; rotate; "None of these" anchored last; force a response)*
  - Brand 1
  - Brand 2
  - Brand 3
  - Brand 4
  - Brand 5
  - None of these → skip A2–A4

A2. *(unaided recall, asked before A1 if order matters — see note below)* When you think of <category>, which <brands> come to mind? *(open-ended, up to 5 mentions)*

A3. How familiar are you with each of these brands? *(grid; for each brand selected in A1)*
  - 1 — Not at all familiar
  - 2
  - 3
  - 4
  - 5 — Extremely familiar

> **Order note:** if unaided awareness matters, ask A2 **before** A1 to avoid priming.

## Section B — Usage & attitudes

B1. In the past <12 weeks>, how many times have you <used / purchased / done> <category>?
  - 0 times *(if disqualifying, terminate)*
  - 1–2 times
  - 3–5 times
  - 6–10 times
  - 11 or more times

B2. Please rate your agreement with each statement: *(grid; randomize statement order; 5-point scale, balanced anchors)*
  - 1 — Strongly disagree
  - 2 — Somewhat disagree
  - 3 — Neither agree nor disagree
  - 4 — Somewhat agree
  - 5 — Strongly agree
  - **(Don't know option offered)**

Statements:
  - "<Statement 1.>"
  - "<Statement 2.>"
  - "<Statement 3.>"

## Section C — Stimulus exposure & reaction *(if applicable)*

C0. *(Forced exposure)* Please look at the following <concept / ad / pack> carefully. You may not be able to return to this screen.

<stimulus shown — record timer>

C1. Overall, how appealing is this <concept / ad / pack> to you? *(5-point)*
  - 1 — Not at all appealing
  - 2
  - 3
  - 4
  - 5 — Extremely appealing

C2. How likely would you be to <buy / try / use / share>? *(5-point intent)*
  - 1 — Definitely would not
  - 2 — Probably would not
  - 3 — Might or might not
  - 4 — Probably would
  - 5 — Definitely would

C3. *(open-end)* In your own words, what is the main thing this <stimulus> is trying to say?

C4. *(open-end)* What did you like most? What did you like least?

## Section D — Pricing *(see pricing-vw.md / pricing-gabor-granger.md / pricing-conjoint.md if pricing is the focus)*

D1. Considering everything you've seen, at what price would you say this <product> is <a bargain / expensive / too expensive / too cheap>? *(four-question Van Westendorp series — use full template)*

## Section E — Recommendation (NPS) — *anchor at 11 points: 0–10*

E1. How likely are you to recommend <brand / product> to a friend or colleague? *(0–10, where 0 = not at all likely, 10 = extremely likely)*

E2. *(branching open-end)* What is the main reason for your score?

## Section F — Classification / demographics *(end of survey)*

F1. What is your age? *(open numeric; age bands derived in analysis)*

F2. What gender do you identify as?
  - Woman
  - Man
  - Non-binary / third gender
  - Prefer to self-describe: ___
  - Prefer not to say

F3. Which best describes your race / ethnicity? *(allow multi-select; "Prefer to self-describe" + "Prefer not to say")*

F4. Household income (pre-tax, last year): *(brackets) + "Prefer not to say"*

F5. <Other classification fields as needed: region, education, employment, household composition, …>

## End screen

> Thanks for your time. Your responses have been recorded. Your honorarium will arrive within <X days>.

---

## Programming / logic notes

- Force a response on every question except open-ends *(allow "Prefer not to say" on sensitive items)*.
- Randomize: statement grids, brand lists, concept presentation order.
- Rotate: brand options in awareness questions; alternative claims in concept tests.
- Quota cells: <list>.
- Skip patterns: <list>.

## Bias-check pass (run before fielding)

`scripts/survey-check.sh <this file>` — address every WARN / FAIL.

## Open questions

- [ ] <Open question — owner, needed by>

## Appendix — stimulus

- <Stimulus 1: image / video / description>
- <Stimulus 2: …>
