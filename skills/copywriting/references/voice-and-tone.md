# Voice and tone

**Voice** is who the brand is (constant). **Tone** is how it speaks in a given moment (varies by context). Both should be explicit, documented, and applied consistently across every channel.

## Voice ≠ tone

| | Voice | Tone |
|---|---|---|
| **Changes?** | Almost never. | All the time. |
| **Set by** | Brand strategy. | Context — channel, state, audience emotion. |
| **Example** | "Direct, warm, smart" | Calm for confirmations, empathic for errors, celebratory for milestones. |

A brand has one voice. The same brand has many tones. A doctor is always a doctor (voice), but speaks differently to a child vs an adult vs in an emergency (tone).

## Extracting voice from a brand guideline

If the user has a brand guideline doc, look for:

- **Brand personality traits** (often 3–5 adjectives: "Direct, warm, mischievous").
- **Brand archetype** (Hero, Rebel, Sage, etc. — Jungian archetype frameworks).
- **Tone-of-voice principles** (lists of "we say / we don't say" pairs).
- **Sample copy** they've published.
- **Founder voice** if relevant (especially for early-stage / personality-led brands).

If no brand guideline exists, **build a voice spec from scratch.** Use `assets/voc-source-inventory.md` to source raw material from existing brand assets, then derive a spec.

## Voice spec (the one-pager)

The deliverable is a one-pager that any writer can use to write on-voice. Sections:

### 1. Who we are (3–5 adjectives)
Pick adjectives that are **contrastive** — they should exclude something. "Friendly" is useless; everyone is friendly. "Friendly *but not chummy*" is useful.

Example (Stripe-style):
- **Precise** — we use exact language, no marketing fluff.
- **Helpful** — we explain things, we don't show off.
- **Confident** — we don't hedge or apologize for taking up space.
- **Calm** — we don't manufacture urgency.

### 2. Voice attributes (we are X, not Y)

Format as a 5-column matrix:

| Attribute | We are | We're not | We say | We don't say |
|---|---|---|---|---|
| Tone | Direct | Pushy | "Set up in 8 minutes." | "Get started in just minutes!" |
| Register | Smart but plain | Jargon-heavy | "Connects your data." | "Synergizes data ecosystems." |
| Emotion | Calm | Hyper | "Here's what changed." | "🚨 BIG NEWS! 🚨" |
| Confidence | Confident | Arrogant | "We do X." | "We do X better than anyone." |
| Humor | Occasional, dry | Constant, punny | "Yeah, your invoice is real." | "Get ready to LOL at this invoice!" |

### 3. Person / pronouns

- **First person** ("we") or impersonal ("the product")?
- **Address the reader** as "you" or use neutral phrasing?
- **Contractions**: yes ("can't") or no ("cannot")?
- **Profanity**: never / occasional / often?

### 4. Vocabulary preferences

A short list of words we use vs words we avoid:

- "Help" vs "assist"
- "Use" vs "leverage"
- "Team" vs "organization"
- "Now" vs "at this point in time"
- "Show" vs "showcase"

### 5. Three things we never say

Brands need disciplined nos. Examples:

- We never say "world-class," "best-in-class," or "industry-leading."
- We never apologize for our pricing.
- We never use "synergy."

### 6. Sample paragraphs

Two or three paragraphs of "on-voice" copy with a one-line annotation per paragraph noting what's on-voice. New writers read this and calibrate.

## Tone shifting per state

Same voice, different tones. Map tones to product states:

| State | Tone | Example |
|---|---|---|
| Default UI | Calm, helpful | "Save changes" |
| Empty state | Welcoming, encouraging | "No projects yet — let's create your first one." |
| First success | Celebratory | "First invoice paid! Here's how to view your earnings." |
| Error (user fault) | Empathic, instructive | "That password has been seen in a breach. Try a different one." |
| Error (our fault) | Direct, accountable | "We couldn't save that. Check your connection and try again." |
| Destructive action | Serious, clear | "Delete forever? This removes 47 tasks and can't be undone." |
| Renewal / billing | Direct, no surprises | "Your subscription renews March 4." |
| Marketing email | Warm, specific | "We shipped four things this month worth your time." |
| Onboarding | Patient, one-step-at-a-time | "Two more steps. First, connect your data source." |

**Rule**: the warmer/funnier you are in default UI, the more disciplined you must be in errors and destructive actions. Brands that are quirky everywhere lose trust when something breaks.

## Tone shifting per channel

| Channel | Tone shift |
|---|---|
| **Landing page** | Confident, outcome-led |
| **Documentation** | Plain, complete, no marketing |
| **In-product** | Calm, minimal |
| **Email (marketing)** | Warm, personal |
| **Email (transactional)** | Direct, scannable |
| **Cold outbound** | Specific, low-volume of bs |
| **Social (X)** | Stance-led, plain |
| **Social (LinkedIn)** | More buttoned-up, professional |
| **Social (TikTok / Reels)** | Native, less brand-y |
| **Press release** | Newsy, third-person, AP style |
| **Sales deck** | Specific, claim-backed |
| **Brand storytelling** | Aspirational, character-led |

## Voice across audiences

Most brands have **one voice across all audiences**. Some have **two** (e.g., consumer-facing vs developer-facing). Three is almost always a sign of brand drift.

If you must have multiple voices, document the difference clearly:

- **Stripe's marketing voice** is precise, calm, confident.
- **Stripe's developer-doc voice** is precise, calm, technical, never marketing.

Same brand attributes, different vocabulary and register. Not different brands.

## Voice across writers

The only way to keep voice consistent across many writers is to:

1. **Document the voice spec** (above).
2. **Maintain a vocabulary list** — words to use, words to avoid.
3. **Maintain a swipe file** of on-voice copy.
4. **Edit ruthlessly** to the spec.
5. **Onboarding**: every new writer reads the voice spec + does a calibration exercise.

## How to test voice

The "remove the logo" test: cover the brand logo on a piece of copy. Can a stranger identify which brand it is? If yes, the voice is working. If it could be any of 5 competitors, the voice is weak.

The "write it in their voice" exercise: ask a writer to write a tweet, an error message, and a landing-page H1 in the brand voice. Compare across 3 writers. If they're consistent, the spec is working. If they diverge wildly, the spec is too vague.

## Anti-patterns

- **Voice spec full of buzzwords.** "Authentic, innovative, customer-centric, agile, bold." Says nothing.
- **Voice that's just "professional but friendly."** Every brand says this. It's a non-spec.
- **Tone confused for voice.** "We're casual on social and formal in product." That's tone shifting, not multiple voices. Same brand.
- **Voice that contradicts the product.** Quirky voice for funeral software. Calm voice for energy drinks.
- **Founder voice as brand voice without acknowledgment.** Works at 10 employees. Breaks at 100.
- **Voice that requires the writer to know the brand intimately.** A voice spec should let an outside contractor write on-voice within a day.
