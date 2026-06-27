# Voice of customer (VoC) mining

Copy that uses the reader's own language outperforms copy that uses the company's language, often by 2–3x. This is the single highest-leverage activity in copywriting. **Never write copy from scratch.** Mine first, then write.

## Why this matters

The brand team will tell you the product "streamlines workflow." Customers will say it "stops me from copy-pasting between tabs all day." The second one is the headline. The first one is jargon.

Joanna Wiebe (Copyhackers) calls this "stealing your copy from the people who already love your product." It's not stealing — it's using actual market research that someone already paid for.

## Source inventory (in order of signal strength)

| Source | Signal strength | What to extract |
|---|---|---|
| **Sales call recordings** | Highest | Objections, decision criteria, "why now" triggers, competitive comparisons |
| **Support tickets** | High | Confusion points, feature requests, friction in onboarding |
| **Customer interviews** (post-sale) | High | Jobs-to-be-done, before/after, switching triggers |
| **Win/loss interviews** | High | Why they bought, why others didn't |
| **Cancellation / churn surveys** | High | Failure modes, unmet promises |
| **Online reviews** (G2, Capterra, App Store) | Medium-high | Emotional language, comparison points, deal-breakers |
| **Reddit / Hacker News threads** | Medium | Unfiltered language, contrarian takes |
| **Competitor reviews** (G2, Trustpilot) | Medium | Their unmet needs = your positioning |
| **Live chat transcripts** | Medium | Pre-purchase questions = objections to address |
| **Survey open-ends** | Medium-low | Self-reported, but at scale |
| **Social media mentions / DMs** | Low-medium | Emotional, but noisy |

Sales calls and support tickets are gold. Reviews are silver. Surveys are bronze.

## Extraction workflow

1. **Gather raw text.** Ask the user to export reviews / transcripts / tickets into a single text file. If they have call recordings, ask if they have transcripts (or pipe through a transcription tool first).
2. **Run `scripts/voc-extract.py <file>`** to surface high-frequency phrases (n-grams), emotional language, and verbatim sentences.
3. **Tag every verbatim** with one of:
   - **Pain** — what hurts ("I waste two hours every Monday morning…")
   - **Outcome desired** — what they want ("I just want to know which leads are warm…")
   - **Objection** — why they hesitated ("I thought it would take a week to set up…")
   - **Switching trigger** — what made them act ("Our old tool started charging per seat…")
   - **Mechanism praise** — what specifically they like ("The Slack integration is the killer feature…")
4. **Build a swipe file.** One document per audience segment. Verbatims grouped by tag. Reference this throughout drafting.

## What to extract verbatim (don't paraphrase)

- **Power words the audience uses naturally.** "Onboarding hell." "Slack overload." "Spreadsheet hell." If they use it, you can use it.
- **Exact pain phrasing.** "I have to manually export, then re-format, then upload." This becomes the agitation paragraph.
- **Outcome phrasing.** "I just want my Mondays back." This becomes the headline.
- **Switching language.** "We switched because…" This becomes the comparison page.
- **Specific numbers.** "I was spending 6 hours a week on this." Goes in the proof section.

## How to use VoC in the draft

| VoC element | Goes in |
|---|---|
| Pain verbatim | Hero sub-head, problem section, ad body |
| Outcome verbatim | Headline, CTA copy |
| Objection | FAQ, objection-handling section, sales-page body |
| Switching trigger | Comparison page, competitive ad |
| Mechanism praise | Feature section, testimonial pull-quote |
| Numbers / specifics | Proof bar, results section |

## Anti-patterns

- **Paraphrasing VoC into "marketing voice."** Defeats the point. The friction in their sentence *is* the signal.
- **Using only positive verbatims.** Negative reviews of competitors are more useful than positive reviews of yours.
- **Cherry-picking the most articulate customer.** Use the most representative, not the most poetic.
- **Skipping VoC because "we already know our audience."** You know what the brand team thinks. You don't know what customers say.
- **Mining only your own customers.** Competitor reviews and category-adjacent forums are where the unmet needs live.

## What to ask the user

If they haven't provided VoC, ask:

1. "Do you have recordings or transcripts from sales calls or customer interviews?"
2. "Where do your customers leave reviews? (G2, Capterra, App Store, Trustpilot, etc.)"
3. "Do you have access to support tickets or live-chat logs?"
4. "Is there a Reddit, Discord, or forum where your audience hangs out?"
5. "Has anyone done win/loss interviews recently?"

If they have none of the above, flag it loudly. You can still write copy, but it will be a guess. Mark assumptions explicitly with `[ASSUMPTION — verify with: <source>]`.

## Format for the swipe file

Suggested structure (lives next to the draft, not in it):

```
# VoC swipe file — <audience segment>

## Pain verbatims
- "I waste two hours every Monday consolidating sales reports." — G2 review, Jan 2025
- "The Slack integration is the only reason I haven't churned." — support ticket, Mar 2025

## Outcome verbatims
- "I just want my Mondays back." — sales call, Feb 2025

## Objections
- "I thought we'd need to retrain the whole team." — win/loss interview, Q4 2024

## Switching triggers
- "Our old tool went up 40% on renewal." — sales call, Feb 2025

## Mechanism praise
- "The auto-summary saves me an hour a day." — App Store review, Mar 2025

## Frequent n-grams (from voc-extract.py)
- "waste hours" (47 occurrences)
- "manually copy" (32)
- "Slack integration" (28)
- "onboarding was easy" (19)
```

Source-tag every verbatim. No source = don't use it.
