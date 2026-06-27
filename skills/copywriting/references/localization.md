# Localization

The two modes — translate vs transcreate — are fundamentally different. Pick the right one or copy reads broken in the target market.

## Translate vs transcreate vs adapt

| | Translate | Adapt | Transcreate |
|---|---|---|---|
| **What** | Convert text word-for-word, preserving meaning. | Translate + adjust local references / units / formats. | Recreate the message in the target culture; new words allowed. |
| **Best for** | Legal, technical docs, transactional emails, product UI strings (mostly). | Marketing emails, blog posts, support docs. | Headlines, taglines, ads, brand campaigns. |
| **Done by** | Translator or MT + reviewer. | Localizer + cultural reviewer. | Senior copywriter in the target language. |
| **Output** | Same structure. | Slightly different. | May be entirely different from source. |

**Rule of thumb**: the more emotional the copy, the more you need transcreation. The more functional, the closer translation gets you.

## What needs transcreation, not translation

- **Headlines and taglines**. "Got milk?" doesn't translate. The Spanish "¿Tienes leche?" was famously bad — it implied "Are you lactating?"
- **Wordplay, puns, idioms**. Always break. Rewrite from scratch.
- **Cultural references**. Sports metaphors, holidays, pop culture.
- **Tone-of-voice copy**. A casual "Hey there!" reads differently across cultures.
- **Email subject lines**. Behavior triggers differ by culture.
- **Calls to action**. "Just do it" in English ≠ "Solo hazlo" in Spanish (which sounds more aggressive).

## What translates more directly

- **Product feature descriptions** (often).
- **Pricing copy**.
- **Transactional emails** ("Your invoice for March is ready").
- **Legal text** (translate exactly; have local counsel review).
- **Onboarding instructions**.

## Common pitfalls

### Pluralization

English has 2 plural forms (singular / plural). Many languages have more:

- **Polish**: 3 plural categories (1, 2-4, 5+).
- **Russian**: 3 (1, 2-4, 5+).
- **Arabic**: 6 plural forms.
- **Welsh**: 4–6 depending on counting context.

If your copy says "{count} item(s)" or hardcodes "1 item" / "X items," it breaks. Use **ICU MessageFormat** or equivalent for any string with a count.

### Gendered languages

Languages like French, Spanish, German, Italian, Arabic, Hebrew, Hindi have grammatical gender.

- "Welcome, Sarah!" → French masculine vs feminine ("Bienvenu" vs "Bienvenue").
- "You added a friend" → gender of the friend may change the noun form.
- **English-language UI strings often can't be cleanly translated** without restructuring.

Strategies:
- **Avoid gendered pronouns** where possible. "Your friend was added" beats "She was added."
- **Use plural forms** to avoid masculine/feminine ("They were added").
- **Accept that some languages will need restructured strings**, not direct translation.

### Honorifics & formality

- **German**: Sie (formal) vs du (informal). Most B2B uses Sie; consumer often du.
- **Japanese**: keigo (formal speech) vs casual. Multiple levels.
- **Korean**: 7 speech levels. Picking the wrong one offends.
- **French**: tu (informal) vs vous (formal). B2B = vous; consumer varies.
- **Spanish**: tú vs usted; Latin American Spanish vs European Spanish differs.

Pick a formality level per language, document it in the voice spec, apply consistently.

### Reading direction

- **RTL languages**: Arabic, Hebrew, Urdu, Farsi.
- **Implications**: layouts mirror, icons may flip (arrows, undo/redo), text-align flips, punctuation positions change.
- **Copy implication**: write knowing the visual layout will be different. Don't write "click the button on the right."

### Date / number / currency formats

- **Dates**: US (MM/DD/YYYY) vs EU (DD/MM/YYYY) vs ISO (YYYY-MM-DD). 03/04/2025 is March 4 in US, April 3 in EU.
- **Decimals**: 1,000.50 (US) vs 1.000,50 (EU) vs 1 000,50 (FR).
- **Currency**: $1,000 vs €1.000 vs ¥10,000 (no decimal in JPY).
- **Phone**: format and country code expectations.
- **Address**: country-specific fields (state vs region vs prefecture).

### Cultural taboos and sensitivities

Per market, certain things are off-limits or sensitive:

- **Number 4** in China / Japan / Korea — associated with death. Avoid pricing tiers at $4, $44, etc.
- **Number 13** in Western markets — superstition (less applicable).
- **Hand gestures** in imagery — different meanings per culture.
- **Religious imagery** — never assume.
- **Color associations**: white = mourning in much of East Asia; red = good fortune in China, danger in West.
- **Comparative ads** — illegal in some markets (Germany has strict rules).
- **Humor**: sarcasm doesn't translate; British dry humor reads as rude in many cultures.

### Length expansion

When translating from English:

- **German**: +30–40% longer.
- **French / Spanish / Italian**: +20–30%.
- **Russian**: +20–30%.
- **Chinese (simplified)**: -30% shorter.
- **Japanese**: variable; can be shorter or much longer depending on script mix.
- **Arabic / Hebrew**: similar length but RTL.

UI implications: button copy, navigation, tooltips need extra space.

## When to transcreate vs translate

| Asset | Approach |
|---|---|
| Tagline | Always transcreate. |
| Brand headline | Transcreate. |
| Ad headline | Transcreate. |
| Ad body | Transcreate or heavy adapt. |
| Landing page hero | Transcreate. |
| Landing page body | Adapt. |
| Feature description | Translate + adapt. |
| Product UI string | Translate (with localization rules). |
| Email subject | Transcreate. |
| Email body (marketing) | Adapt or transcreate. |
| Email body (transactional) | Translate. |
| Push notification | Adapt or transcreate. |
| Legal terms | Translate + local legal review. |
| Pricing | Translate, with local currency. |
| Help / docs | Translate + adapt examples. |

## Process for shipping localized copy

1. **Lock the English (source) copy first.** Don't localize while iterating.
2. **Brief the localizer**: voice spec, glossary of terms, cultural notes, do-not-translate list (brand names, product names, technical terms).
3. **Translate or transcreate** per asset type above.
4. **In-market review** by a native speaker who understands the target audience (not just a translator).
5. **QA in context** — view copy in the actual UI / page / ad layout. Length expansion often breaks designs.
6. **Compliance review** — local regulations differ. See `compliance.md`.
7. **Don't ship machine-translated marketing copy.** Use MT for first drafts internally; never as a final deliverable for marketing.

## Common machine-translation failures

MT (Google Translate, DeepL, GPT) is fine for first drafts and for low-stakes internal use. It fails for:

- **Idioms, puns, wordplay** — translates literally, loses meaning.
- **Tone calibration** — formal vs informal often wrong.
- **Cultural references** — translates them but doesn't replace.
- **Brand voice** — generic, lacks personality.
- **Industry jargon** — picks wrong term in technical contexts.
- **Plurals, genders** — often picks wrong form for context.

Always have a human in the loop for shippable copy.

## Glossary management

Maintain a per-language glossary of:

- **Brand terms** (product names, feature names — usually don't translate).
- **Domain-specific terms** with chosen translation (e.g., "workspace" in 6 languages).
- **Do-not-translate** list (brand-specific words to keep in English).
- **Style preferences** (formality, contractions, punctuation).

Share with every translator. Update as new terms are coined.

## Quick checklist before shipping localized copy

- [ ] Reviewed by a native speaker in-market.
- [ ] Date / number / currency formats correct.
- [ ] Pluralization handled via ICU or equivalent.
- [ ] Gendered constructions reviewed.
- [ ] Formality level matches voice spec.
- [ ] Length expansion checked in context.
- [ ] RTL layout reviewed (if applicable).
- [ ] Cultural taboos screened.
- [ ] Local compliance / legal reviewed.
- [ ] Glossary terms applied consistently.
