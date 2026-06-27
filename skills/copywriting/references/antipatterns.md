# Copywriting antipatterns

A catalog of things that mark copy as bad on contact. Reject these in drafts; flag them in reviews. Many overlap with `humanizer` (AI tells) and `compliance` (claim violations) — handoff where appropriate.

## Marketing slop vocabulary

Words that signal effortless, generic copy. Cut or replace with specifics.

| Banned word | Why | Replace with |
|---|---|---|
| World-class | Says nothing | The specific metric that's world-class |
| Best-in-class | Says nothing | Comparison with named metric |
| Industry-leading | Says nothing | Specific market position with source |
| Cutting-edge | Says nothing | Specific technology / approach |
| Revolutionary | Almost never true | The specific change vs status quo |
| Game-changer / game-changing | Cliché | Specific change with metric |
| Disruptive | Buzzword | Who you displaced, with proof |
| Innovative | Says nothing | The specific innovation |
| Synergy / synergize | Pure jargon | What actually happens between the two things |
| Leverage (as verb) | Jargon for "use" | "Use" |
| Solution | Vague | Specific product or capability |
| Ecosystem | Vague | List the actual things in it |
| Platform | Overused | The specific function |
| Unlock value / unlock potential | Cliché | The specific value |
| Empower | Cliché | The specific capability given |
| Transformative | Vague | The specific transformation |
| Robust | Engineering jargon misused | Specific reliability metric |
| Seamless | Cliché | The specific friction removed |
| Holistic | Buzzword | The specific scope |
| Streamline | Cliché | The specific steps removed |
| Optimize / optimal | Vague | The specific improvement |
| In today's fast-paced world | Cliché opener | (cut entirely) |
| Now more than ever | Cliché | (cut entirely) |
| At the end of the day | Filler | (cut entirely) |
| Going forward | Filler | (cut entirely) |
| Take it to the next level | Cliché | The specific next level |
| Best of breed | Jargon | Specific differentiation |
| Mission-critical | Buzzword | Why it's critical |
| Turnkey | Buzzword | "No setup required" |

`scripts/copy-check.sh` flags many of these.

## AI tells

Patterns that mark copy as AI-generated. Cut or rewrite. Full list in `humanizer` skill. Highlights for marketing copy:

- **Em dashes everywhere.** Replace with commas, periods, or restructure.
- **"Stands as a testament to…"** — generic significance inflation.
- **"It's not just X — it's Y."** — negative parallelism.
- **Rule of three on every sentence.** "Fast, scalable, reliable" all the time = lazy.
- **"In today's rapidly evolving landscape…"** — opener slop.
- **"Crucial / pivotal / vital role in…"** — significance puffery.
- **"Marks a pivotal moment…"** — significance puffery.
- **Title Case On Every Heading.** Read as forced.
- **"Showcase / highlight / underscore"** as verbs — AI-coded.
- **Excessive boldface** — every-third-word emphasis.
- **Bulleted lists with bolded heading + colon.** "**Speed:** Things are fast."
- **Inflated hyphenated compounds.** "Cross-functional, high-impact, data-driven, mission-critical" stacked.
- **Sycophantic openers.** "Great question!"
- **Closing "I hope this helps!"** — chatbot residue.

Run the `humanizer` skill (or its checklist) on every deliverable before shipping.

## Structural anti-patterns

### Two CTAs of equal weight
Decision paralysis. Pick one primary. Secondary (if any) must be visually quieter and serve a different reader.

### Hero illustration of nothing
Stock vector art of a cartoon person at a laptop. Use a real product screenshot showing the outcome.

### Carousel slider as hero
Conversion-killer. Nobody clicks the dots. The slides on rotation 2–5 get zero visibility. Pick one.

### Feature list with no benefits
Engineers do this. "API access, OAuth, SAML, webhooks, REST endpoints." So what? Apply the "so what?" pass: feature → outcome.

### Landing page with no social proof
Reader has no reason to trust you. Even a small logo bar or single quote beats nothing.

### Pricing page without prices
"Contact sales" for all tiers. Confidence-killer for self-serve buyers; sends them to a competitor.

### "Coming soon" with no value
Single email-field landing pages with no explanation of what's coming. Acceptable for a launch waitlist; not acceptable as a product page.

### Modal popup on page load
Conversion-killer. Fire on exit-intent or after substantial scroll (60%+). Never within 5 seconds of arrival.

### Live chat widget covering the CTA
Coordinate with design. Chat widgets default to bottom-right, which often covers the primary CTA on mobile.

### Cookie banner covering the hero
Coordinate with legal — minimum-viable banner. The hero is your conversion engine.

## Voice / tone anti-patterns

### Brand voice in destructive modals
Quirky tone in "Delete account?" reads tone-deaf. Match tone to the moment.

### Same tone in errors as in marketing emails
Errors should be empathic and instructive, not celebratory or salesy.

### Profanity / edgy voice on B2B enterprise pages
Procurement won't buy. Even if the buyer-champion likes it.

### Casual tone for serious products
Funeral software shouldn't have a chummy voice. Mortgage software shouldn't sound like a meme.

### Tone-shifting voice that contradicts itself
Casual on one page, formal on the next, technical on the third. Reads as no brand at all.

## Claim anti-patterns

### Unsubstantiated superlatives
"#1," "best," "leader." Need a defined comparison set, methodology, and source. Otherwise: FTC risk + reader skepticism.

### Made-up statistics
"Studies show 73% of users…" — what study? Cite it or cut it.

### Fake testimonials
Stock photo + invented name + invented quote. Detectable, illegal under FTC.

### Misleading "Up to X%" claims
"Save up to 40%" where 40% is the best-case-ever scenario. FTC has cracked down — claims must reflect typical results.

### Manufactured urgency
"Only 3 spots left!" when there are unlimited. "Sale ends tonight!" running every night. Detectable; brand damage compounds.

### Vague comparison claims
"More secure than the competition." Which competitor? On what metric? With what methodology?

### Health / financial / earnings claims without backup
"Lose 10 pounds!" / "Make $10k/month!" — high regulatory risk, low credibility.

## Format anti-patterns

### Title Case For Headings
Sentence case reads more naturally and is faster to scan.

### ALL CAPS BUTTONS / HEADLINES
Reads as shouting and as advertising rather than informing. Use sparingly if at all.

### Emoji headings
"🚀 **Launch:** ..." — AI tell. Looks like a press release someone tried to make fun.

### Emoji bullet points
Bullets exist for a reason. Adding "✅" to each one is decoration noise.

### Bullets where prose would do better
Three bullets of "Speed," "Scale," "Security" tells me nothing. A sentence each tells me more.

### Five-level header hierarchies
H1 → H2 → H3 → H4 → H5 on a marketing page. Probably means the content lacks structure.

### Inline-bold every-third-word
"Our **fastest** platform with **end-to-end** **encryption** and **24/7** **support**." Reads frantic. Bold for meaningful emphasis only.

## Email-specific anti-patterns

### Subject line: "Newsletter Vol. 47"
Nobody opens it. Make every subject line about something specific that happened or matters.

### Subject line: "[Action Required]"
Crying wolf. Real action-required emails get ignored.

### Opening: "I hope this email finds you well."
Every cold email opens this way. Mark of automation.

### Multiple CTAs in a single email
Pick one. Multiple CTAs = no CTA.

### "Please don't hesitate to reach out."
Wrong direction. They will hesitate. Make the next step specific and easy.

### Email signature that's longer than the email
Disrespect for the reader's time.

### Emails sent on Monday morning
Highest competition. Tuesday–Thursday afternoons typically perform better.

## Cold outbound anti-patterns

### "I came across your company while researching the space."
Generic. Either show real research ("Saw you closed your Series B in Feb") or drop it.

### "Hope you're having a great week!"
Filler.

### Asking for a 30-minute call as the first ask
Too big. Start with "worth a 15-min loom?" or "worth a 5-min call?"

### Bumping with "just checking in"
Adds zero value. Bump with new angle, new data, new piece of value.

### CC'ing the boss to apply pressure
Burns the relationship; works once at most.

## Landing page anti-patterns

(Cross-reference `landing-pages.md`.)

- **Vague headlines** that need the sub-head to make sense.
- **Above-the-fold marketing-speak.** "Reimagine your workflow."
- **No CTA above the fold.**
- **Logo bars with no recognizable brands.**
- **Generic empty-state stock illustrations.**
- **Feature lists without outcomes.**
- **Pricing page where nothing has a price.**
- **About/team sections on product landing pages.**

## Naming anti-patterns

(Cross-reference `naming.md`.)

- **Names ending in -ly, -ify, -io, -hub, -box.** Saturated 2014-startup suffixes.
- **Misspellings of common words** (Kreative, Eazy). Reads cheap.
- **Silent letters or weird spellings.** Adoption tax.
- **Insider jokes as names.** Future-you will hate present-you.
- **Punctuation in names.** lowercase., caps, ! Forever-misspelled.

## What to do when you spot an anti-pattern

1. **Flag it in the draft.** Don't soften.
2. **Suggest a specific replacement.** Don't just say "this is vague" — propose the concrete version.
3. **Show your work.** "This is a Rule of 30: see `references/awareness-stages.md`. Rewrite to match the reader's stage."
4. **Reject the draft if blocking.** Some anti-patterns (made-up stats, fake testimonials, unsubstantiated superlatives in regulated categories) are blockers. Refuse to ship.
