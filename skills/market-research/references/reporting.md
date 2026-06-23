# Reporting — pyramid principle, "so what?", chart conventions

A research report exists to **drive a decision**. If the reader can't extract the recommended action from the first page, the report has failed. This file is the operating standard for reports, top-lines, and presentations.

---

## The pyramid principle (Barbara Minto)

Reports are read top-down and pressure-tested bottom-up. Structure the report as a pyramid:

```
                Recommendation
               /      |       \
       Finding 1  Finding 2  Finding 3
        / | \      / | \      / | \
     Evidence  Evidence  Evidence
```

- Lead with the **recommendation** (or the answer to the business question).
- Support with **3–5 findings** that prove it.
- Each finding rests on **evidence** (a chart, a stat, a quote).
- The reader who reads only the first page should walk away with the right action.
- The reader who drills down should find the evidence holds up.

## SCQA — the management-summary frame

The classic Minto opener:

- **Situation** — what is the context the reader is in?
- **Complication** — what changed; why are we doing this now?
- **Question** — the business question.
- **Answer** — the recommendation.

A 4-sentence management summary using SCQA is more useful than a 4-page introduction.

## The "so what?" test

Every chart, every finding, every section must survive the **so what?** test:

- "Brand X awareness rose from 32% to 38% wave-over-wave." → so what?
- "Brand X awareness rose from 32% to 38% wave-over-wave, driven by the spring campaign — we should renew that media for fall." → that's a finding.

If you can't say "so what" in one sentence, the finding is not yet a finding.

## Document order (full report)

1. Management summary (½–1 page).
2. Context & business question (½ page).
3. Findings (one section per major finding; chart → narrative → so-what).
4. Implications (organized by audience: product / brand / pricing / CX).
5. Recommendations (table: action, owner, effort, confidence, by when).
6. Limitations.
7. Open questions / next research.
8. Appendix: methodology, sample profile, banner book / detailed cuts, verbatims, glossary, sources.

See `assets/full-research-report.md` for the canonical template.

## Top-line vs full report

| Aspect | Top-line | Full report |
|---|---|---|
| Length | 1 page | 10–40 pages (or slides) |
| Delivery | 48 hours post field close | 1–3 weeks post field close |
| Audience | Sponsor + immediate team | Wider stakeholder group |
| Detail | 3–5 charts, headline only | All findings, all cuts, all caveats |
| Purpose | Fast read; greenlight / iterate signal | The defensible record |

A top-line is not "the first draft of the report" — it's a different artifact with a different purpose.

## Chart conventions

### Title states the finding, not the metric

- ❌ "Aided awareness, wave 1 vs wave 2"
- ✅ "Aided awareness rose 6 pts post-campaign, mainly in 25–34"

### Always show n on every chart

- Total n, and the n of any subgroup compared.
- If weighted, show effective sample size.
- Mark subgroups with n < 100 in red or with a caveat note.

### Mark significance consistently

- One symbol or colour for "↑ significant at 95% CL"; one for "↓ significant".
- Don't bury significance in a footnote alone.

### Footnote the question

- Quote the question verbatim under each chart. The reader cannot interpret a chart without knowing what was asked.

### Show the scale

- "Top-2-box" should be labeled. "Mean on 1–5 scale" should be labeled. Anchors should be shown for first-instance use.

### Don't over-decorate

- Strip chart-junk. Remove gridlines where not needed. Single-colour bars unless a comparison is the point. Data labels on bars > axes.

### Order matters

- For categorical bars, order by value (highest to lowest) unless there's a natural order (time, age, scale points).

## Verbatim discipline

- **Anonymize.** First name only (or fully anonymous). Note segment / role / market.
- **Quote in proportion to theme strength.** A theme with 7 supporting quotes deserves more weight than a theme with 1.
- **Note frequency.** "Multiple respondents said X" with a count.
- **Don't cherry-pick.** Pick the most representative quote, not the most quotable.

## Recommendations table

The closing recommendations should be a **table**, not a paragraph:

| # | Recommendation | Owner | Effort | Confidence | By when |
|---|---|---|---|---|---|
| 1 | <action> | <person> | S/M/L | H/M/L | YYYY-MM-DD |

- **Owner** = a name, not a function. A function ("marketing") = nobody is accountable.
- **Effort** = S / M / L (rough).
- **Confidence** = H / M / L (your, the researcher's, confidence in the recommendation given the evidence).
- **By when** = date, not "soon" or "next quarter".

## Limitations — always include

The fastest credibility win is naming what the research **can't** answer:

- Sample skew / non-response.
- Stated vs revealed behavior gap.
- Recall window.
- Stimulus fidelity vs real-world.
- Generalizability (scope, time, market).
- Statistical (subgroup minimums, multiple-comparison risk).

A report without limitations either pretends omniscience or omits known weaknesses. Both are red flags to a sophisticated reader.

## Presentation discipline

When presenting the report live (boardroom / town hall / agency review):

- **Open with the recommendation.** Don't make the room wait.
- **Walk 3 findings, not 30.** Detail belongs in the deck appendix; the live read covers the spine.
- **One chart per slide.** Build animations only if the chart genuinely needs sequencing.
- **Anticipate the kill question:** the most-likely pushback the room will offer; have the evidence prepared.
- **End on next steps.** Owner, action, by-when.

## Common reporting anti-patterns

- **Methodology before findings** — bury method in the appendix; lead with the answer.
- **Burying the recommendation on slide 47** — readers stop at slide 10.
- **Treating findings as a feature list** — every finding needs a so-what.
- **Quote dumps** — a slide full of unanchored verbatims with no synthesis.
- **No significance marking** — leaves the reader to infer what's real.
- **"Validation" framing** — pretending the research confirmed what we already believed.
- **No limitations** — invites legitimate skepticism.
- **Promotional tone** — research is not marketing copy. Neutral, factual, sourced.
