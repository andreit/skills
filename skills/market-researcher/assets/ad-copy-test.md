# Ad copy test — <campaign>

**Business question:** Which ad / message / creative best <breaks through · communicates · drives intent · changes perception>?
**Decision to inform:** Greenlight, finalize, or iterate creative before media spend
**Brief:** <link to research-brief.md>
**Design:** Monadic · Sequential-monadic · Paired comparison · A/B in-market lift
**Sample size:** n = <150–300 per cell for stand-alone reads; ≥ 500 if reading by segment>
**Mode:** CAWI (with embedded video / image stimulus)

---

A pre-launch copy / creative test measures **attention**, **comprehension**, **emotional response**, **brand link**, **intent / persuasion**, and **diagnostic feedback** for an ad — before media dollars commit. See `references/methods.md`.

---

## Stimulus

- **Format:** static · video (≤ 30s or full version) · animated · audio.
- **Cells:** Current campaign · Option A · Option B · ...
- **Exposure rules:** forced view to natural completion; allow one re-play *only* if measuring memorability.

## Section A — First reaction (no brand cue yet)

A1. *(open-end, immediately after exposure)* What's the first thing that came to mind?

A2. *(emotion grid — multi-select; rotate)* Which of the following describe how you felt? *(positive + negative + neutral emotion words; "None of these" anchored)*

## Section B — Comprehension

B1. *(open-end)* What is the main message this ad is trying to communicate?

B2. *(prompted)* Which of the following messages, if any, does this ad communicate? *(multi-select; rotate; include 1–2 plausible decoys and 1 "none of these")*

## Section C — Brand link

C1. *(unaided, before any brand cue)* Which brand is this ad for?
  - Correctly identified → record
  - Incorrectly identified → record *(critical diagnostic — under-branded creative is a known failure mode)*
  - Don't know → record

C2. *(prompted)* On a 1–5 scale, how clearly does the ad communicate the brand?

## Section D — Persuasion

D1. After seeing this ad, my opinion of <brand> is: *(5-point)*
  - 1 — Much less favorable
  - 5 — Much more favorable

D2. After seeing this ad, my likelihood to <buy / consider / try> <brand> is: *(5-point)*
  - 1 — Much less likely
  - 5 — Much more likely

D3. *(stated lift)* "I would consider <brand> for my next <purchase>." *(asked pre- and post-exposure if a control / pre design is possible)*

## Section E — Diagnostics

E1. *(open-end)* What did you like most? What did you like least?

E2. *(grid; 5-point)* The ad is: *(rotate, balanced positive + negative descriptors)*
  - Clear · Confusing · Modern · Outdated · Believable · Exaggerated · For people like me · Not for people like me · Memorable · Forgettable · Different from other ads in the category · Same as other ads

E3. *(open-end)* If you could change one thing about this ad, what would it be?

## Section F — Recall (delayed)

> *(Optional but powerful)* Re-contact respondents 24–72 hours later:

F1. Thinking back to the ad you saw, what do you remember?
F2. What brand was it for?
F3. *(prompted recall of message)*

## Read-out metrics

- **Attention proxy:** % completing the forced view + open-end length on A1 (longer = engaged).
- **Comprehension rate** (B1 / B2): % correctly identifying the intended message.
- **Brand link** (C1): % correctly identifying the brand unaided. **The single most diagnostic number.**
- **Persuasion lift** (D1 + D2): top-2-box vs cell norm.
- **Emotional resonance** (A2): % selecting target emotion(s); % selecting any negative emotion (warning signal).
- **Diagnostic verbatims** (E1 + E3): always more actionable than scale scores for "what to change".

## Pre-registered decision rule

- **Greenlight** if: brand link ≥ <70%>, intended-message recall ≥ <50%>, persuasion T2B ≥ <X%>.
- **Iterate** if: brand link < <70%> (re-brand the creative; logo placement; brand-cue timing) OR intended-message recall < <50%> (rework copy / VO / on-screen text).
- **Kill** if: persuasion T2B is at or below cell norm AND no segment performs.

## Cuts to plan

- Target audience vs broader sample.
- Brand-aware vs unaware *(brand link skews on awareness)*.
- Heavy vs medium vs light category users.

## Implications

| Finding | Implication | Owner |
|---|---|---|
| <…> | <…> | marketing / brand / creative agency |

## Limitations

- Pre-launch tests over-predict for novel creative and under-predict for slow-burn / wear-in campaigns.
- Forced exposure ≠ real-world; in-feed conditions are much harsher (scroll-by, distraction, sound-off).
- Stated lift is a directional signal, not a media-mix forecast. For incremental sales impact, run an in-market lift test or MMM.

## Open questions

- [ ] <…>
