# Concept test — <concept name>

**Business question:** <Should we proceed with <concept>? At what level of investment? With what changes?>
**Decision to inform:** Greenlight · Iterate · Kill · Choose-among-N
**Brief:** <link to research-brief.md>
**Design:** Monadic · Sequential-monadic · Paired comparison · Best-worst
**Sample size:** n = <200–400 per cell typical; ≥ 150 minimum for top-2-box reads>

---

A concept test measures **interest**, **uniqueness**, **believability**, **relevance**, and **purchase intent** for a stimulus. The classic "5 dimensions" approach plus targeted diagnostics. See `references/quantitative.md` for scale design.

---

## Design choice

| Design | When to pick | Trade-off |
|---|---|---|
| **Monadic** (one cell sees one concept) | Pure read on a single concept; multiple concepts in parallel cells | Most generalizable; needs larger total n |
| **Sequential-monadic** (each respondent sees all concepts in randomized order) | Direct concept-to-concept comparison; smaller total n | Order effects; rotation required |
| **Paired comparison** | Choose between two | Forces a choice; doesn't measure absolute appeal |
| **Best-worst (MaxDiff)** | Rank 5+ concepts on relative appeal | See `feature-maxdiff.md` |

**Choice:** <…> — **rationale:** <…>

## Stimulus

- **Format:** static image · short video · interactive prototype · written description.
- **Exposure rules:** forced-view timer; cannot return.
- **Languages / translations:** <…>
- **Versions tested:** <…> *(name each cell)*

## Core questions (per concept)

C1. **Overall appeal** — *(5-point)*
  - 1 — Not at all appealing
  - 2
  - 3
  - 4
  - 5 — Extremely appealing

C2. **Purchase / use intent** — *(5-point)*
  - 1 — Definitely would not <buy / try / use>
  - 2 — Probably would not
  - 3 — Might or might not
  - 4 — Probably would
  - 5 — Definitely would

C3. **Uniqueness / differentiation** — *(5-point)*
  - "How different is this from what you can <buy / get / use> today?"

C4. **Believability** — *(5-point)*
  - "How believable is this claim / promise?"

C5. **Relevance to me** — *(5-point)*
  - "How relevant is this for someone like you?"

C6. **Value at indicated price** *(if price is in the concept)* — *(5-point)*
  - "At <$X>, would you consider this <a bargain / fair / expensive>?"

## Diagnostics (per concept)

D1. *(open-end)* What's the main idea this <concept> is communicating, in your own words?

D2. *(open-end)* What did you like most? What did you like least?

D3. *(multi-select)* Which of the following words describe how this made you feel? *(rotate; 12–20 positive + negative emotion words; "None of these" anchored last)*

D4. *(multi-select)* What's missing or unclear? *(rotate; common diagnostics list)*

D5. *(if a target audience is implied)* Who is this *for*? Who is it *not* for?

## Read-out metrics

- **Top-2-box appeal** (% answering 4 or 5 on C1).
- **Top-2-box intent** (% answering 4 or 5 on C2).
- **Definitely-would** (% answering 5 on C2) — often the most predictive of trial.
- **Uniqueness top-2** (C3).
- **Believability top-2** (C4).
- **Relevance top-2** (C5).
- **Tier benchmarks:** compare to internal / category norms if available; refuse to invent a norm.

## Cuts to plan

- Target audience vs broader sample.
- Heavy category users vs light vs non.
- Brand-loyal vs switchers.
- Segment (if a segmentation exists).

## Greenlight / kill rule *(pre-registered)*

- **Greenlight** if: Top-2-box appeal ≥ <X%> AND top-2-box intent ≥ <Y%> AND uniqueness ≥ <Z%>.
- **Iterate** if: appeal high but uniqueness low (re-position) OR uniqueness high but believability low (re-claim).
- **Kill** if: intent < <Y%> AND no segment with intent ≥ <Y%>.

> Set thresholds **before** seeing results.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | product-strategy / marketing |

## Limitations

- Concept tests over-predict for novelty and under-predict for actual purchase friction.
- Stated intent ≠ behavior — expect "definitely would" ≈ 30–60% of actual trial.
- Verbatim diagnostics often more useful than scale scores for "what to change next".

## Open questions

- [ ] <…>
