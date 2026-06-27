# Cold email — <campaign name>

**Brief link:** <link to filled copy-brief.md>
**Audience segment:** <named persona — role + company stage + industry>
**Trigger / personalization data available:** <e.g. "recent Series B", "starred our repo", "named in TechCrunch piece">
**Sequence:** <if part of one, link to `cold-outbound-sequence.md`>

---

## Email 1 — initial outreach

### Subject line variants (3–5)

| Variant | Subject | Char count | Why |
|---|---|---|---|
| A | <e.g. "{first_name}, quick question about {trigger}"> | <…> | <rationale> |
| B | <e.g. "Saw your {trigger}"> | <…> | <rationale> |
| C | <e.g. "{topic} at {company}?"> | <…> | <rationale> |
| D | <e.g. "Friday 2pm work?"> | <…> | <rationale — for break-up only> |

> Aim 4–7 words. Specific. No "[Action required]", no exclamation marks, no all caps.

### Preview text variants

| Variant | Preview | Char count |
|---|---|---|
| A | <e.g. "Worth a 15-min call?"> | <…> |
| B | <e.g. "Two questions about how you handle {workflow}."> | <…> |

> 30–80 chars. Adds info the subject can't. Don't repeat the subject.

---

### Body — Variant A

> **Hi {first_name},**
>
> <**Line 1 — Personalization.** Something specific to them. Not "I see you work at {company}." Cite a real signal: recent funding, hire, product launch, post, congrats on X.>
>
> <**Line 2 — Reason for reaching out.** Why them. Why now. One sentence.>
>
> <**Line 3 — Value / proof.** What's in it for them. Named proof: "We helped {similar-co} cut X by Y%". One sentence.>
>
> <**Line 4 — Ask.** Single question. Specific. Ends in question mark. Smallest possible commitment.>
>
> <**Sign-off.** "Best," / "Thanks," — your call. Avoid "Cheers" if it doesn't match your voice.>
>
> <Your name>
> <Title>, <Company>
> <Optional 1-line value prop or link>

**Total word count:** <should be 50–100 words>

---

### Body — Variant B (different angle)

> **Hi {first_name},**
>
> <Different opener — e.g. a question instead of a personalization.>
>
> <Different value framing — e.g. a tease of insight instead of named proof.>
>
> <Different ask — e.g. "Would a 2-min loom be useful?" instead of "15-min call?">
>
> <Your name>

---

## Anti-patterns to delete from any variant

- [ ] No "I hope this email finds you well."
- [ ] No "I came across your company while researching the space."
- [ ] No long company intro before getting to the value.
- [ ] No "Quick question:" as the opener (it's not).
- [ ] No "synergy", "leverage", "disrupt", "unlock value".
- [ ] No "Let me know your thoughts."
- [ ] No multiple CTAs.
- [ ] No "Following up" with no new angle.
- [ ] No exclamation marks (subject or body).
- [ ] No emoji (B2B cold).
- [ ] No "circling back" / "touching base".
- [ ] No long email signatures (4 lines max).
- [ ] No `bit.ly` / `t.co` links.
- [ ] No tracking pixel that's obvious (avoid `?utm_source=...` in user-visible URL if possible).

---

## CTA mechanics

> The biggest determinant of reply rate.

- **Single question per email.** Always.
- **Smallest possible ask.** "Worth a 15-min call?" beats "Book a 30-min demo."
- **Specific time bracket.** "Tuesday or Thursday next week?" beats "next week."
- **Soft alternative.** "Or should I send a 2-min loom instead?"
- **Never** "schedule on my calendar." Ask for their time; they'll propose.

### CTA variants for this email

- <Variant 1: "Worth a 15-min call Tuesday or Thursday next week?">
- <Variant 2: "Open to a 2-min loom on this?">
- <Variant 3: "Should I send a one-pager?">

---

## Personalization data needed

Before this email is sent, ensure these tokens have values for every recipient:

- [ ] `{first_name}` — and a sensible fallback (test the fallback).
- [ ] `{company}` — verified, current.
- [ ] `{trigger}` — the specific recent thing being referenced.
- [ ] Any custom field used in the body.

> Fake personalization is worse than no personalization. If you can't personalize meaningfully for someone in the segment, exclude them.

---

## Deliverability check

- [ ] No spam-trigger words clustered ("free", "act now", "guaranteed", etc.)
- [ ] No excessive punctuation (`!!!`, `???`, `$$$`)
- [ ] No all caps
- [ ] Text-to-link ratio reasonable (≤ 2 links per email)
- [ ] No image-only emails
- [ ] Plain-text format (recommended for cold)
- [ ] Sending domain has proper SPF / DKIM / DMARC (coord. with eng)
- [ ] Sender has warmed-up reputation (coord. with sales ops)

---

## Compliance check (CAN-SPAM, GDPR, CASL)

- [ ] Truthful "From" line (real person, real address)
- [ ] Truthful subject line (matches body intent)
- [ ] Physical mailing address in footer
- [ ] Unsubscribe link present and working
- [ ] If sending to EU: GDPR-compliant basis for processing
- [ ] If sending to Canada: CASL-compliant consent
- [ ] If purchased list: extra scrutiny — most are not compliant

---

## Self-audit

- [ ] Total body length 50–100 words
- [ ] One CTA, one question mark
- [ ] Personalization is real, not template-y
- [ ] Subject line ≤ 7 words
- [ ] Preview text adds info
- [ ] No banned anti-patterns above
- [ ] Compliance checklist passes
- [ ] Humanizer pass complete (no em dashes, no AI tells)
- [ ] Test send to yourself + 2 colleagues. Read it. Does it sound human?

---

## Test plan

- **A/B test:** subject lines first (highest impact)
- **Variant volume needed:** <100+ sends per variant minimum for any signal>
- **Metrics:** open rate, reply rate, meeting-booked rate
- **Hand off testing design to:** `market-research` skill or growth team

---

## Sequence integration

If this is touch 1 of a sequence, link to `cold-outbound-sequence.md` for the full 4–6 touch plan.

If standalone, plan at least one follow-up touch 3 days later with a different angle.
