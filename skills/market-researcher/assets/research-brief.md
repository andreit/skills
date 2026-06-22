# Research brief — <study name>

**Author / Researcher:** <name>
**Sponsor / Decision-maker:** <name + role>
**Stakeholders:** <names + roles — marketing, product, brand, sales, finance, legal as relevant>
**Date drafted:** YYYY-MM-DD
**Status:** Draft | Reviewed | Approved | In field | Reported | Archived

---

A research brief is a **contract**. No fielding without sign-off on every section below. Run `scripts/brief-check.sh` to validate before sign-off.

---

## Business question

<The single, sharp question the business needs answered. Not "learn about users" — something like "Which of three pricing tiers maximizes revenue at 70% of current churn?" or "Why is consideration for Brand X flat YoY in segment Y?">

## Decision to inform

<The decision this research will inform. If you can't name a decision, the study has no purpose. Include who owns the decision and when they must decide.>

- **Decision owner:** <name>
- **Decision date:** YYYY-MM-DD
- **Without this research, the decision would be made by:** <intuition / sales hunch / competitor copy / TBD>

## Success criteria

<What does a useful answer look like? Pre-commit to thresholds so the room can't move them after the data lands.>

- We will consider the research **successful** if it answers: <…>
- We will consider the recommendation **actionable** if it identifies: <…>

### Kill criteria

- We will **abandon** this line of inquiry if <metric / signal> reaches <threshold> by <date>.
- We will **pivot the method** if <feasibility / cost / panel quality> fails.

## Audience / target population

- **Population definition:** <who, exclusively; e.g. "U.S. adults 25–54 who purchased category X in the past 6 months">
- **Segments to read:** <subgroups required for the analysis; each ≥ n minimum>
- **Exclusions:** <competitors, employees, anyone in the trade, recent participants, etc.>

## Sample plan

- **Sample frame:** <where we'll source — own panel, third-party panel(s), river, intercept, customer database>
- **Total target n:** <…>  → required by `scripts/sample-size.py --moe <…> --ci <…>`
- **Subgroup minimums:** <e.g. "n ≥ 100 per segment for ±10% MoE">
- **Quotas:** <age / gender / region / behavior / brand-usage>
- **Weighting plan:** <to which targets — Census / category-share / customer-base mix>
- **Incidence assumption:** <% of frame that qualifies>
- **Over-recruit:** <% buffer for screen-outs and quality drops>

## Method

- **Approach:** Qualitative · Quantitative · Mixed-methods
- **Mode:** CAWI · CATI · CAPI · In-app · IDI · Focus group · Ethno · Diary · Secondary
- **Instrument length:** <~15 minutes target>
- **Stimulus required:** <concepts / packs / videos / ads / prototypes — who delivers, by when>
- **Pilot:** <n ≥ 20–30 soft launch before full field>
- **Why this method:** <one sentence tying method to the business question>

## Fieldwork / timeline

| Milestone | Owner | Date |
|---|---|---|
| Brief sign-off | <sponsor> | YYYY-MM-DD |
| Instrument draft | <researcher> | YYYY-MM-DD |
| Instrument QA (`survey-check.sh`) | <researcher> | YYYY-MM-DD |
| Pilot launch | <field partner> | YYYY-MM-DD |
| Full field launch | <field partner> | YYYY-MM-DD |
| Field close | <field partner> | YYYY-MM-DD |
| Top-line | <researcher> | YYYY-MM-DD |
| Full report | <researcher> | YYYY-MM-DD |
| Stakeholder readout | <sponsor> | YYYY-MM-DD |

## Budget

- **Range:** <$ low – $ high>
- **Cost drivers:** sample, incentives / honoraria, programming, translation, analyst time, transcription, agency markup.
- **Contingency:** <% reserve for re-fielding, additional cells, translation issues>

## Deliverables

- **Top-line:** 1-page summary + 3–5 charts, 48 hours post field close.
- **Full report:** management summary + findings + methodology + appendix.
- **Stakeholder readout:** 30–45 minute presentation + Q&A.
- **Data tables / banner book:** for re-analysis by stakeholders.
- **Verbatim file:** anonymized open-ends.
- **(Optional) Typing tool:** for segmentation studies; ~10-question short form to classify new respondents.

## Ethics & compliance

- **Consent:** informed-consent preamble, voluntary participation, withdraw at any time.
- **PII handling:** <what is collected, how long retained, where stored, who has access>.
- **Sensitive topics:** <any — and how moderated>.
- **Regulatory frame:** ESOMAR / Insights Association Code of Standards · GDPR · CCPA / CPRA · as applicable.
- **Vendor compliance:** sample provider attestation, panel quality controls.

## Open questions

- [ ] <Question> — owner: <name> — needed by: <date>

## Links

- Prior research: <links>
- Stimulus materials: <links>
- Stakeholder context: <links>
