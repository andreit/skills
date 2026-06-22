# Qualitative — guides, projection, coding, synthesis

Qualitative research answers *why* and *how*. It is **interpretive, small-n, and depth-first**. The defining error is reading qualitative findings as if they were quantitative ("3 of 8 said X, so 38% of the market thinks X" — wrong). This file is the operating playbook.

---

## Format choice

| Format | n | Best for | Worst for |
|---|---|---|---|
| **IDI** | 1 | Sensitive topics; B2B decision-makers; complex journeys | Social dynamics; consensus reactions |
| **Triad** | 3 | Family / partner dynamics; soft group effects | Pure individual depth |
| **FGD** | 6–8 | Language discovery; concept reactions; category exploration | Sensitive topics; socially-pressured topics |
| **Ethno / in-context** | 1 site at a time | Environmental friction; real behavior vs reported | Hypothetical / future-tense questions |
| **Diary** | 20–60 over 1–4 weeks | Ephemeral moments; occasion-based behavior; recall-prone categories | High-fidelity probing |
| **Online community / MROC** | 30–150 | Iterative co-creation; longitudinal signal | Quick one-shot reads |
| **Usability test** | 5–8 per design | Task completion; friction; comprehension | Strategic / attitudinal questions |

## Discussion-guide structure

Five sections, in this order (see `assets/discussion-guide.md` for the full template):

1. **Warm-up** (5–10 min) — put people at ease; light context.
2. **Context & current behavior** (15–20 min) — the world before the topic.
3. **Deep exploration** (20–30 min) — the core; tailored to the business question.
4. **Projection & forecasting** (10–15 min) — future-tense, hypothetical.
5. **Close** (5 min) — last word, missing topics, thanks.

## Projective techniques

When direct questioning fails (people don't know, can't articulate, or won't admit), use indirect / projective techniques:

| Technique | How it works | When to use |
|---|---|---|
| **Word association** | "When I say <brand X>, what comes to mind?" | Brand perceptions, category language |
| **Sentence completion** | "<Brand X> is the kind of brand that ___" | Latent attitudes; gentle probing |
| **Personification** | "If <brand X> were a person at a party, who would they be?" | Brand archetype; emotional signature |
| **Photo / collage sort** | Pick images that represent <category / brand / experience> | Aesthetic codes; emotional landscape |
| **Brand-as-animal** | "If <brand X> were an animal, what would it be?" | Brand archetype, fast |
| **Funeral / obituary** | "Imagine <brand X> shut down tomorrow. What would the world lose?" | Consequentiality / brand meaning |
| **Laddering** | "Why is that important? And why is *that* important?" | Move from features → benefits → values (Means-End theory) |
| **Day-in-the-life** | Walk through a recent <day / event> minute by minute | Real-world context; uncover friction |
| **Card sort** | Sort N items into piles however makes sense | Mental models; category structure |
| **Future newspaper** | "Write a headline about <topic> from 5 years from now" | Aspirations; fears |

## Coding & synthesis

### Coding frame

- **A-priori codes** come from the brief and hypotheses.
- **Emergent codes** come from the field; add as you go.
- Use a flat list or a 2-level hierarchy (theme → sub-theme). Deeper hierarchies fragment evidence.
- Keep the codebook to ≤ 30 codes; if you're using more, you're describing rather than synthesizing.

### Synthesis output

A finding has three parts:

1. **Claim** — what we believe is true.
2. **Evidence** — verbatim quotes (with respondent ID / segment), patterns across sessions.
3. **Implication** — so what; what to do.

> Never write a finding without all three parts. A claim with no evidence is opinion; evidence without a claim is a quote dump; both without an implication is wasted budget.

### Tools

Tool-agnostic. Whatever the team uses — spreadsheet, dedicated qual software, or paper. The **method** is what matters; the **tool** is a preference.

## Reporting qualitative findings

- **Don't quantify the unquantifiable.** Avoid "3 of 8 participants said …" — it reads as a stat and isn't one.
- **Use language of prevalence:** "all", "most", "several", "few", "one".
- **Quote in proportion to theme strength.** A theme with 7 supporting quotes deserves more weight than a theme with 1.
- **Note exceptions.** A quotable outlier voice can illuminate a tension; flag it as such, not as the rule.
- **Anonymize.** First name only (or fully anonymous). Note segment / role / market.
- **Show the moderator's question, then the response.** Otherwise the reader can't judge whether the response was led.

## Common qualitative anti-patterns

- **Moderator-led responses** ("Wouldn't you agree that …?") → recode as unreliable.
- **One dominant participant** in an FGD silences the rest → re-interview quieter members separately.
- **Concept reactions in the wrong room temperature** (right after lunch, after the focus group, when the participant is tired) → trust the early sessions more.
- **Backroom-driven probing** (sponsors typing prompts to the moderator mid-session) → control or eliminate.
- **Cherry-picking quotes** that confirm the hypothesis → enforce a peer review of the report by someone who wasn't in the field.

## Saturation

Stop interviewing when the **next session produces no new themes**. Track this:

- After every session, log new codes added.
- When 2–3 consecutive sessions add zero new codes, you've likely reached saturation.
- If saturation arrives at n = 6, you don't need to do the planned n = 12 (but disclose).
- If saturation has not arrived at n = 12 in a single segment, the segment is more heterogeneous than expected — re-examine the segmentation logic.

## Handoff to quantitative

A frequent and powerful pattern: qual identifies themes → quant sizes them.

- Translate emergent themes into Likert-grid statements (or driver-importance items).
- Translate emergent need-states into segmentation basis variables.
- Translate emergent claim language into concept-test stimulus.
- Translate emergent friction into CES diagnostic statements.

See `references/quantitative.md` for scale design once you're ready to field.
