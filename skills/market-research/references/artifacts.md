# Artifact decision table

Use this to map a research request to the right artifact and template. Default to the smallest artifact that answers the question; you can always escalate to a larger one.

| The user asks for … | Artifact | Template | When to use |
|---|---|---|---|
| "Scope a study" / "Write the brief" | Research brief | `assets/research-brief.md` | Always first. A brief is the contract; no fielding without sign-off. |
| "Draft a screener" / "Recruit for the study" | Screener | `assets/screener.md` | Whenever you need to qualify respondents (quant or qual). |
| "Draft the survey" / "Write the questionnaire" | Survey questionnaire | `assets/survey-questionnaire.md` | Any quantitative instrument. Always lint with `scripts/survey-check.sh`. |
| "Plan focus groups / IDIs" / "Write the discussion guide" | Discussion guide | `assets/discussion-guide.md` | Any qualitative format (FGD / IDI / triad / ethno). |
| "Run a U&A" / "Map the category" | Usage & Attitudes | `assets/usage-and-attitudes.md` | Foundational quant for a category; n = 800–1500 typical. |
| "Build a segmentation" / "Cluster the market" / "Build a typing tool" | Segmentation plan | `assets/segmentation-plan.md` | n = 800–2000; needs basis + profiling variable split. |
| "Map the competitive landscape" / "Audit competitors" | Competitor landscape | `assets/competitor-landscape.md` | Public-sources-only; share / positioning / Porter. |
| "Test a concept" / "Greenlight this idea" | Concept test | `assets/concept-test.md` | Pre-launch read on appeal / intent / differentiation. |
| "Test pack design" / "Will the redesign survive on shelf?" | Pack test | `assets/pack-test.md` | Pre-launch read on shelf stand-out, brand-ID, claim communication. |
| "Stand up a brand tracker" / "Measure brand health over time" | Brand tracker | `assets/brand-tracker.md` | Wave-based; same wording, same order, same source, every wave. |
| "Price a new product" (no anchor) | Van Westendorp PSM | `assets/pricing-vw.md` | Four-question technique; new / unfamiliar products. |
| "Price a known product" / "Where on the ladder?" | Gabor-Granger | `assets/pricing-gabor-granger.md` | Known categories; produces demand + revenue curves. |
| "What's each feature worth?" / "Bundle / tier design" | Choice-based conjoint | `assets/pricing-conjoint.md` | Trade-offs across attributes + price; share simulator. |
| "Prioritize this feature list" | MaxDiff | `assets/feature-maxdiff.md` | 8–25 items; relative importance, free of scale-use bias. |
| "Test ad copy / creative" / "Greenlight the campaign" | Ad copy test | `assets/ad-copy-test.md` | Pre-launch creative read; brand link is the headline metric. |
| "Set up NPS / CSAT / CES" | NPS / CSAT / CES program | `assets/nps-csat-program.md` | Relationship + transactional cadence; driver analysis. |
| "Write the top-line" | Top-line | `assets/top-line-report.md` | 48 hours after field close; 1 page, 3–5 charts. |
| "Write the full report" | Full research report | `assets/full-research-report.md` | Final deliverable; management summary first, methodology in the appendix. |

## When the user asks for something that isn't here

| The user asks for … | Skill / response |
|---|---|
| "Write a product vision / strategy / OKRs." / "Should we even build this?" / "Run a discovery interview to inform product direction." | **`product-strategy`** — strategy, discovery, opportunity assessment, OKRs, GTM. Hand off. |
| "Write a PRD / user story / acceptance criteria." / "Split this epic." / "Prioritize this backlog." | **`product-backlog`** — backlog work. Hand off. |
| "Build a Tableau / Looker / Sigma dashboard." / "Wire up GA / GTM / Mixpanel." / "Model the data warehouse." | Out of scope — BI / web analytics / data engineering. Decline politely; recommend the right engineering or analytics function. |
| "Write a sell-side equity / M&A analyst report." | Out of scope — financial / equity research. Different discipline. |
| "Forecast the election." / "Voter intention by district." | Out of scope — political polling. Different discipline. |
| "Help me get IRB approval." / "Write up the academic methods section." | Out of scope — academic social science. Decline politely. |
| "Send out a survey." | We do not field. We design and analyze; the user (or a vendor) fields. |

## Escalation triggers (surface to user; do not invent)

Stop and ask the user to source the answer when:

- A claim requires real category data we don't have (TAM, share, NPS norms, willingness-to-pay benchmarks, segment sizes).
- A pricing recommendation is requested without finance and commercial in the room.
- A study spans markets or languages without a translation / localization plan.
- A "validation" study is requested for a foregone conclusion (the question would not change behavior no matter the answer).
- A claim relies on private competitor data we don't have license to use.
- A subgroup read is requested where n < 100.
- A "significant change" claim is requested for a single-wave delta with no significance test attached.

Write these as `## Open questions` or `## Evidence needed` in the artifact, name the human who must answer, and **do not proceed past them without an answer**.

## Default flow when in doubt

1. No business question framed? → write the brief (`research-brief.md`) and pressure-test with the user.
2. Have a question but no method picked? → consult `methods.md` and `sampling.md`.
3. Have a draft instrument? → run `scripts/survey-check.sh` and address every WARN.
4. Have data but no story? → consult `reporting.md` (management summary first; pyramid principle).
5. Have findings but no decision? → `## Implications` table → hand off to `product-strategy`.

When the artifact lands, hand off the **implications** to `product-strategy` (strategy) and / or `product-backlog` (backlog). Stop at the finding; do not write strategy or stories from inside this skill.
