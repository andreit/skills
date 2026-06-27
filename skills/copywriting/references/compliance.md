# Compliance

Copy that violates law or platform policy doesn't ship, doesn't run, or gets the account banned. This is a working summary — **not legal advice**. For anything novel or high-risk, involve a lawyer.

## FTC (US Federal Trade Commission)

### Truth-in-advertising basics

- **No deceptive claims.** Claims must be truthful, not misleading, and substantiated by evidence at the time they're made.
- **Substantiation standard**: "competent and reliable scientific evidence" for health / safety / efficacy claims; "reasonable basis" for others.
- **No fake testimonials.** Endorsements must reflect honest opinions and actual experience.
- **Material connections must be disclosed.** If a reviewer was paid, given free product, or has any other material connection, that must be clearly disclosed.

### Endorsement & influencer disclosure rules (2023 update)

- **`#ad` or `#sponsored`** in the first line of social posts (not buried in 30 hashtags).
- **"Paid partnership with [brand]"** on Instagram (platform tool).
- **Disclosure must be clear and conspicuous** — same language as the post, hard to miss.
- **Hashtags alone aren't enough on YouTube/TikTok.** Verbal disclosure in the first 30 seconds.
- **"Sponsored," "ad," "promotion"** are acceptable. "Spon" / "thanks to my friends at" are not.

### Banned superlatives without proof

Avoid unsubstantiated claims:

- "Best" / "#1" / "leader" — need to define the metric, the comparison set, and have data.
- "Most popular" — need to cite the survey, the sample, the date.
- "Doctors recommend" — need actual doctor surveys with methodology.
- "Scientifically proven" — needs peer-reviewed studies, properly cited.
- "Clinically tested" — needs actual clinical testing.
- "Up to X%" — common dodge; FTC has cracked down — must reflect typical results, not best case.
- "Results may vary" — doesn't excuse the claim; underlying claim must be substantiated.

### "Made in USA" rules

Specific FTC standard: "all or virtually all" of the product must be made in the US to use "Made in USA" without qualification.

### High-risk categories (extra scrutiny)

- **Health & wellness** — supplements, weight loss, anti-aging, mental health.
- **Financial services** — investment returns, credit repair, debt relief.
- **Children's products** — COPPA, advertising to children rules.
- **Automotive** — fuel economy, safety ratings.
- **Earnings claims** — "make $10k/month" needs typicality data.

## GDPR (EU General Data Protection Regulation)

### Consent for marketing communications

- **Opt-in must be explicit.** Pre-checked boxes = invalid consent.
- **Consent must be informed.** Tell users what data, what for, how long.
- **Consent must be specific.** "Marketing emails" is too vague; specify type.
- **Consent must be granular.** Separate boxes for different processing purposes.
- **Withdraw must be as easy as opt-in.** One-click unsubscribe minimum.

### Copy implications

- **Email signup forms**: explicit consent language, separate opt-in for marketing.
- **Cookie banners**: "Accept" and "Reject" must be equally prominent — no dark patterns.
- **Privacy policy links** visible at every consent point.
- **Data subject rights** mentioned where relevant (access, deletion, portability).

### Penalties

Up to **€20M or 4% of global annual revenue**, whichever is higher. Take this seriously.

## CAN-SPAM (US)

### Required in every commercial email

- **Truthful "From" line.** No spoofing.
- **Truthful subject line.** No deceptive subjects.
- **Identify as ad** if commercial in nature (can be subtle).
- **Physical mailing address** in the footer (PO box ok).
- **Clear unsubscribe** in every commercial email.
- **Honor unsubscribes within 10 business days.**
- **Don't sell or transfer** addresses of people who unsubscribed.

### Penalties

Up to **$50,120 per email** in violation (yes, per email).

## CASL (Canada)

Stricter than CAN-SPAM:

- **Express consent required** before sending commercial messages (with some implied-consent exceptions).
- **Identify the sender** in every message.
- **Working unsubscribe mechanism** that processes within 10 days.
- **Records of consent** must be kept and produced on request.

Penalties up to **CAD $10M per violation** for organizations.

## ASA (UK Advertising Standards Authority)

Self-regulatory body but very active. Key rules:

- **Truthful and substantiated claims.**
- **No misleading comparisons.**
- **Special rules for**: alcohol, gambling, health, children, financial products, environmental claims ("greenwashing").
- **Environmental claims** must be specific and substantiated — generic "eco-friendly" / "sustainable" is increasingly challenged.
- **Influencer disclosures** required, similar to FTC.

## Platform policies (often stricter than law)

### Google Ads
- No misleading content, no unsubstantiated superlatives.
- Restricted categories: alcohol, gambling, healthcare, financial services (need certifications).
- No competitor TM in ad copy (in most regions).
- No personal hardship targeting copy.

### Meta (Facebook + Instagram)
- No "before/after" weight-loss imagery.
- No personal-attribute implications ("are you struggling with debt?", "as a {age} year old…").
- No cryptocurrencies (heavily restricted).
- No misleading medical claims.

### LinkedIn
- No get-rich-quick / MLM.
- Stricter on financial / medical / legal claims.
- No promoting illegal activities (drugs, even where regionally legal).

### TikTok
- No weight-loss claims for under-18 targeting.
- No gambling / financial services (heavily restricted by region).
- No political advertising.

### Apple App Store / Google Play
- No misleading screenshots / videos.
- No fake reviews / review manipulation.
- ASO copy must accurately describe the app.

## Industry-specific

### Healthcare / pharma

- **HIPAA** for protected health information (US).
- **FDA** rules on drug / device marketing.
- **No off-label claims** for drugs / devices.
- **Side effects disclosure** required in drug ads.
- **"Treats," "cures," "prevents"** language for supplements is restricted (FDA structure/function rules).

### Financial services

- **Truth in Lending Act** for credit copy.
- **Investment claims** need substantiation + risk disclosures.
- **No guaranteed returns** language.
- **APR, terms, fees** must be disclosed clearly.

### Children (under 13 in US)

- **COPPA** — no data collection from kids without parental consent.
- **Advertising to children** has special FTC scrutiny.
- **No deceptive marketing** to kids (low bar for "deceptive").

## Quick compliance checklist for every asset

Before shipping, scan for:

- [ ] Unsubstantiated superlatives ("best," "#1," "leader," "world-class")?
- [ ] Specific claims with no source?
- [ ] Testimonials — real people? Permission to use?
- [ ] Endorsements / influencer — disclosure visible?
- [ ] Email — unsubscribe link, physical address, truthful subject?
- [ ] Health / financial / kids claims — extra review?
- [ ] Comparison to competitors — accurate? attributable?
- [ ] Environmental claims — specific and substantiated?
- [ ] Country-specific rules — GDPR, CASL, ASA, etc.?
- [ ] Platform policy — banned terms for Google / Meta / LinkedIn / TikTok?

`scripts/copy-check.sh` flags some of these heuristically. Final review is human.

## Accessibility (legally required in many jurisdictions)

- **ADA (US)** — applies to websites of public-accommodation businesses.
- **EAA (EU)** — European Accessibility Act, effective 2025.
- **AODA (Ontario, Canada)** — accessibility for Ontarians with disabilities.

Copy implications:
- Link text understandable out of context.
- Alt text on meaningful images.
- Form labels present (not placeholder-only).
- Error messages associated with fields.
- No color-only conveyance of meaning.

See `microcopy.md` for a11y rules in detail.

## When in doubt

- **Cut the claim.** A weaker truthful claim beats a strong false one.
- **Cite the source.** If you can't cite, you can't claim.
- **Talk to legal.** Especially for new product launches, regulated categories, international markets.
