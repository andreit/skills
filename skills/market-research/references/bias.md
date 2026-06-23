# Bias — question-writing pitfalls & cognitive biases

Question wording is the single biggest source of avoidable error. A leading question can swing a result by 20+ points. This file is the lint-list and the cognitive-bias primer.

Run `scripts/survey-check.sh` on every questionnaire draft. It catches the mechanical pitfalls; you still need to read for the rest.

---

## Question-wording pitfalls

### 1. Leading

Pushes the respondent toward an answer.

- ❌ "Don't you agree that <brand> is the most trusted in the category?"
- ❌ "How much did you enjoy <experience>?" *(assumes enjoyment)*
- ✅ "How would you describe your experience with <brand>?"
- ✅ "How much do you agree or disagree with the statement: '<brand> is trustworthy.'"

### 2. Double-barreled

Two questions in one. The respondent must pick one to answer.

- ❌ "Rate the quality and value of <product>."
- ❌ "How important is fast and reliable delivery?"
- ✅ Split into two questions, one per concept.

### 3. Loaded

Emotion-laden adjectives in the stem.

- ❌ "How would you rate the *amazing* new <feature>?"
- ❌ "Do you support the *disastrous* policy of …?"
- ✅ Use neutral descriptors.

### 4. Ambiguous quantifiers

"Often", "sometimes", "regularly", "occasionally", "rarely" mean different things to different people.

- ❌ "How often do you use <product>?" with answers like "rarely / occasionally / sometimes / often / very often".
- ✅ Convert to numeric anchors: "0 times per week / 1–2 times per week / 3–5 times per week / 6+ times per week".

### 5. Hypothetical / future-tense

Stated intent over-predicts behavior. Helpful for **relative** comparisons, dangerous for absolute forecasts.

- Always pair with a calibration / fudge factor where available.
- Prefer past-tense behavior over future-tense intent when possible.

### 6. Memory / recall errors

Long recall windows are noisy. Salience bias: vivid events over-recalled.

- ❌ "How many times in the past 12 months did you …?"
- ✅ "In the past 4 weeks, how many times did you …?"

### 7. Order effects

- **Primacy** (item-list, paper / web): respondents favor earlier items.
- **Recency** (audio / verbal): respondents favor later items.
- **Halo / horns** (sequential ratings of related items): the first rating influences the next.
- **Mitigation:** randomize / rotate item order; balance the design.

### 8. Acquiescence ("yes-saying")

Some respondents agree with anything stated. Inflates Likert-grid scores.

- **Mitigation:** mix positively- and negatively-worded statements; use bipolar scales with clear opposing anchors; compute and report inter-item consistency.

### 9. Social desirability

Respondents over-report virtuous behaviors (voting, exercise, charitable giving) and under-report stigmatized ones (drinking, gambling, certain media consumption).

- **Mitigation:** indirect questioning ("most people would say …"); third-person framing; assurance of anonymity; sensitive items in self-administered mode (not face-to-face).

### 10. Forced choice on demographics

Especially gender, race / ethnicity, household composition.

- ✅ Include "Prefer to self-describe (please specify)" and "Prefer not to say".
- ✅ Allow multi-select where appropriate (race / ethnicity).

### 11. Missing "Don't know" / "Not applicable"

Forcing an opinion where none exists creates noise.

- ✅ Offer "Don't know" / "No opinion" on attitudinal questions.
- ✅ Offer "Prefer not to say" on sensitive items.
- ⚠️ But do not over-offer them — some respondents satisfice by picking DK to skip work.

### 12. Scale-anchor inconsistency

Mixing 5-pt, 7-pt, and 10-pt scales across one survey creates analysis chaos.

- ✅ Pick one scale length and stick to it. NPS (0–10) is the conventional exception.

### 13. "What is" vs "What should be"

Ambiguous framings conflate description with prescription.

- ❌ "How important is sustainability?" *(important to whom?)*
- ✅ "How important is sustainability **when you choose <category>**?"

### 14. Double negatives

- ❌ "I do not disagree that <brand> is good."
- ✅ "I agree that <brand> is good."

---

## Cognitive biases relevant to research

From Kahneman / Tversky and the broader behavioral-science literature. These affect respondents *and* analysts.

| Bias | Effect | Mitigation |
|---|---|---|
| **Anchoring** | The first number / fact biases all subsequent judgments | Don't show a price before pricing questions; don't mention a brand before unaided awareness |
| **Availability heuristic** | Recent / vivid examples over-weighted | Avoid asking about events shortly after big media coverage |
| **Framing effects** | "90% survival" reads differently than "10% mortality" | Test both framings if framing matters; choose neutrally for the primary read |
| **Confirmation bias** (analyst) | Reading the data to confirm the hypothesis | Pre-register hypotheses; pre-commit decision thresholds |
| **Affect heuristic** | Emotional reactions drive "rational" judgments | Use both rational and emotional measures; don't treat one as the truth |
| **Endowment effect** | We over-value what we already own | Distinguish "existing customer" vs "non-customer" reads |
| **Loss aversion** | Losses loom larger than equivalent gains | Frame matters; test both gain and loss framings of an offer |
| **Status-quo bias** | Stick with the default | Always include a "stay with current" option in choice tasks |
| **Bandwagon / social proof** | "Many people are doing X" influences agreement | Don't reveal aggregate results to live respondents |
| **Hawthorne effect** | Being observed changes behavior | Limit observer salience in qual; mind in-app survey context |

---

## Analyst-side biases

The most damaging biases are not in the questionnaire — they're in the **interpretation**.

- **Storytelling**: a single anecdote dressed up as a finding. Discipline: triangulate.
- **P-hacking**: running 30 crosstabs, reporting the 2 that are significant. Discipline: pre-register cuts and significance tests.
- **Selective verbatim quoting**: one juicy quote stands in for "the customer". Discipline: quote in proportion to theme prevalence; show frequency counts.
- **"Validation" framing**: research designed to confirm a foregone conclusion. Discipline: pre-commit a kill criterion in the brief.
- **Survivorship bias**: studying only customers (or only winners) and inferring why others lost. Discipline: include lapsed users / non-customers in the frame.
- **Aggregation fallacy**: the average obscures the segment. Discipline: always read cuts before declaring an aggregate finding.

---

## Bias-testing pre-flight checklist

Run through this before fielding:

- [ ] Run `scripts/survey-check.sh` on the questionnaire.
- [ ] Two colleagues independently cognitively pre-test (think-aloud) the survey.
- [ ] Pilot with n ≥ 20–30 respondents from the target frame; review open-ends for misinterpretation.
- [ ] Confirm question order does not prime later items (especially: unaided awareness *before* aided; brand-blind reactions *before* brand reveal).
- [ ] Confirm scale anchors are consistent across all grids.
- [ ] Confirm sensitive items have opt-outs.
- [ ] Confirm informed consent preamble + anonymity assurance.
- [ ] Confirm randomization / rotation rules are programmed correctly.
