# Naming — products, features, companies

Naming is the highest-stakes copywriting decision because it's the hardest to reverse. A bad headline gets A/B tested out. A bad name lives forever on the building.

## Types of names

| Type | Example | Strength | Weakness |
|---|---|---|---|
| **Descriptive** | General Motors, Salesforce, PayPal, Toys "R" Us | Self-explanatory. Low marketing burden. | Hard to trademark. Limits brand extension. Often generic. |
| **Suggestive** | Spotify (Spot + Identify), Pinterest (Pin + Interest), Netflix (Net + Flicks) | Hints at the product. Easier to TM. | Sometimes feels punny. |
| **Abstract / coined** | Kodak, Häagen-Dazs, Verizon, Hulu | Trademark-friendly. Distinctive. Long brand life. | Massive marketing burden — name means nothing on day 1. |
| **Founder / namesake** | Ford, Disney, Dyson, Bloomberg | Authentic, often premium-feeling. | Awkward if founder leaves under cloud. Hard to TM if common surname. |
| **Acronym** | IBM, BMW, KFC, AMD | Short, distinctive, scalable internationally. | Forgettable on day 1. Often started as a descriptive name that contracted. |
| **Metaphor** | Amazon, Apple, Oracle, Tesla, Stripe | Carries connotations. Strong brand vehicle. | Connotations can conflict with positioning. |
| **Compound / portmanteau** | Microsoft (Micro + Software), Instagram (Instant + Telegram), Snapchat | Hints at function. Often available domains. | Can feel dated quickly. |
| **Real word / commandeered** | Apple, Amazon, Stripe, Mint, Square | Strong brand vehicle. Memorable. | Brutal trademark fights. Domain may be unavailable. |

## What a name needs to do

1. **Be sayable.** If people can't say it confidently in a meeting, it's dead.
2. **Be spellable from hearing it.** "Could you spell that?" = friction in word-of-mouth.
3. **Be googlable / not collide.** Unique enough that you can rank #1 for it within a year.
4. **Not be embarrassing in another language.** Real example: Mitsubishi's Pajero meant something rude in Spanish.
5. **Have a usable domain.** Not necessarily `.com`, but something obvious and own-able.
6. **Have available social handles.** @brand on the major platforms ideally.
7. **Be trademarkable in your category.** Not a guarantee — needs a real TM attorney check.

## Tests to run on every candidate

| Test | How |
|---|---|
| **Say it out loud 3x** | Awkward? Hard? Drop it. |
| **Phone test** | Spell it for someone over the phone. If they ask twice, drop it. |
| **Domain check** | `whois <name>.com`, also `.io`, `.co`, `.ai`. |
| **Handle check** | Check Twitter/X, Instagram, LinkedIn, GitHub, TikTok. |
| **TM search** | USPTO TESS (US), EUIPO (EU). **Not a substitute for an IP lawyer.** |
| **Google search** | Top 10 results. If a porn site, defunct company, or politically loaded term ranks, reconsider. |
| **Translation check** | Google Translate top languages of your TAM. Also urban dictionary equivalents. |
| **Pronunciation in target languages** | If global launch, test in Mandarin, Spanish, Arabic, Hindi for unfortunate phonetics. |
| **Negative connotation check** | Run name + your category on Twitter / Reddit. What associations exist? |

**The naming brief workflow:**
1. Use `assets/naming-brief.md` to capture: category, audience, positioning, must-haves, must-avoids, tone (premium / playful / clinical), legal constraints, geo scope.
2. Generate 30+ candidates across all the types in the table above.
3. Apply the 7 must-do tests; cut to 10.
4. Apply the deep tests (TM, translation, handle); cut to 3–5.
5. Present finalists with: type, rationale, risk flags, similar names in market, recommended TM-attorney check.

## Generation techniques

- **Etymology / Latin / Greek roots.** Spotify, Oracle, Volvo. Use a dictionary or a roots resource. Risk: feels Pharma.
- **Real-word commandeer.** Amazon, Apple. Risk: TM fights, low googleability initially.
- **Verb the noun / noun the verb.** Slack (verb-as-name), Buffer, Stripe. Risk: SEO collision.
- **Compound / portmanteau.** Microsoft, Instagram, Asana (Sanskrit). Risk: feels dated, hard to say.
- **Founder name.** Ford, Bloomberg, Dyson. Risk: hard to TM if surname is common.
- **Abstract coined word.** Kodak, Verizon, Hulu. Risk: requires huge marketing spend to imbue meaning.
- **Mythology / literature.** Oracle, Athena, Nike. Risk: clichéd unless distinctive use.
- **Other languages.** Asana (Sanskrit), Häagen-Dazs (faux Danish — invented). Risk: cultural misappropriation, mispronunciation.

## Product / feature naming (different rules)

Within a brand, features should be:

- **Descriptive over clever.** "Inbox" beats "Whisper." "Dashboard" beats "Mission Control."
- **Consistent in pattern.** Slack: Channels, DMs, Huddles, Canvas, Lists. Each is a noun. Each is one word.
- **Searchable in the docs.** If the feature name is googlable for users trying to learn it, that's a win.
- **Self-explanatory in onboarding.** A new user shouldn't need a glossary.

**Anti-pattern:** internal codenames that leak to users. "Project Phoenix" doesn't belong in production UI.

## Tagline craft

Tagline ≠ name. Tagline ≠ headline. The tagline lives next to the logo for years.

- **5–7 words ideal.** Shorter if the brand is iconic.
- **Says what the brand stands for**, not what it does.
- **Aspirational outcome**, not feature list.
- **Tested with the 4U** (see `headlines.md` and `scripts/tagline-score.py`).
- **Survives translation.** "Just do it." works globally. "We're more than the sum of our parts." doesn't.

Examples that work:
- **Nike**: Just Do It.
- **Apple**: Think Different.
- **De Beers**: A Diamond Is Forever.
- **L'Oréal**: Because You're Worth It.
- **Stripe**: Payments infrastructure for the internet. (Descriptive but unique because "infrastructure" was claimed.)

Examples that don't:
- **Most enterprise SaaS taglines** — "The leader in cloud-based AI-powered workflow automation." Says nothing, sounds like everyone.
- **Verb-noun mashups without meaning** — "Empower. Transform. Deliver." Nothing.

## Legal — this is the lawyer's job

The copywriter's job is to **flag risk**, not to clear trademarks.

- USPTO TESS is a starting search, not a legal clearance.
- Identical names in different classes can co-exist (Apple Computer vs Apple Records — until they fought).
- International trademark is per-country (Madrid Protocol simplifies).
- Domain ≠ trademark. Trademark ≠ domain availability.

Always recommend the user run finalists through an IP attorney before committing. Flag any high-risk candidates loudly:

- "Candidate X is identical to a registered TM in class 9 (software). Strongly recommend dropping or getting attorney clearance."
- "Candidate Y's `.com` is owned by a squatter; budget $5k+ for acquisition or pick a different TLD."
- "Candidate Z translates to a slur in {language}. Drop."

## Anti-patterns

- **Names that punctuate weirdly.** lowercase., caps, exclamation!, periods in the middle. People will misspell every time they reference it.
- **Names that need a sub-tagline to explain.** If your name is "Hapixyl" and you always have to say "Hapixyl — the analytics platform," you have a name problem.
- **Names with silent letters or unintuitive spelling.** Tumblr (dropped vowel), Lyft (Y instead of I). Adoption tax.
- **Names ending in -ly, -ify, -io, -hub, -box.** Saturated SaaS suffixes. Reads "startup 2014."
- **Names that intentionally misspell common words.** Kreative, Eazy, Quik. Reads cheap.
- **Names with non-ASCII characters.** Häagen-Dazs gets away with it. You probably won't. Domain is awful.
- **Names that are jokes.** Will the joke land in a board meeting in 5 years?
- **Insider-reference names.** Means nothing to your audience.
