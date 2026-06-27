# Email copywriting

Email is the highest-ROI marketing channel by a wide margin. It's also the most regulated, the most spam-filtered, and the most likely to be skimmed in 2 seconds in a list view. Every word fights for that 2 seconds.

## The hierarchy of email decisions

A reader makes four decisions in order. Lose any one and the email is dead:

1. **Open?** Decided by subject line + preview text + sender.
2. **Keep reading past the first line?** Decided by the first sentence.
3. **Keep reading to the end?** Decided by the body length + the payoff.
4. **Take the action?** Decided by the CTA.

Optimize in that order. A perfect body with a bad subject line gets 0% conversion.

## Subject line craft

### Length

- **Mobile clients show ~30–40 chars** before truncating. Gmail desktop shows ~70.
- **Aim for 4–7 words** for most lifecycle. Cold can go longer if specific.
- Use `scripts/char-count.py email-subject` to check.

### Patterns that work

| Pattern | Example |
|---|---|
| **Specific number** | "3 changes coming to your bill" |
| **Question** | "Did you mean to leave this in cart?" |
| **Personal** | "{first_name}, quick question" |
| **Curiosity gap** | "The setting nobody changes" |
| **Direct benefit** | "Cut your AWS bill 40%" |
| **News** | "We just shipped {feature}" |
| **Re-engage** | "Did we do something wrong?" |
| **Calendar specificity** | "Friday 2pm work?" |
| **Single word** | "Quick" / "Reminder" — sparingly |

### Patterns that fail

- "{Brand Name} Newsletter Vol. 47" — nobody opens this.
- "Important Update" — vague + slightly threatening.
- "Don't miss out!" — exclamation marks = spam filter trigger.
- "FREE!!!" — instant spam.
- All caps — instant spam.
- Emoji-stuffed subject lines for B2B — read as low-effort.
- Subject lines that contradict the body — kills trust instantly.

### Spam trigger words / phrases to avoid

`free`, `act now`, `limited time`, `urgent`, `congratulations`, `winner`, `prize`, `cash`, `extra income`, `risk free`, `100% free`, `click here`, `apply now`, `important information`, `dear friend`. Not banned but heavily weighted by spam filters. Use sparingly, never in combination.

## Preview text (a.k.a. preheader)

The 50–100 chars after the subject line in the inbox preview. **Most teams waste this** by letting it default to "View this email in your browser" or the first body line.

- **Treat it as a sub-head** to the subject.
- **Don't repeat the subject.**
- Aim for **30–80 chars** — Gmail shows ~75, mobile shows ~40.
- Use `scripts/char-count.py email-preheader`.

Example:
- **Subject**: "3 changes coming to your bill"
- **Preview**: "Effective March 1. Read first, panic later."

## Body copy length

| Type | Length | Why |
|---|---|---|
| **Cold outreach** | 50–120 words | Read in 30 seconds or it's deleted |
| **Lifecycle (welcome / activation)** | 80–200 words | Single action, single goal |
| **Lifecycle (re-engage)** | 60–100 words | Already disengaged; brevity is respect |
| **Transactional** | 30–80 words | Confirmation + next step, nothing else |
| **Newsletter** | 200–600 words | Reader opted in for content |
| **Sales sequence** | 100–250 words per touch | Build over multiple emails |

**Default to shorter.** Email is not a landing page. Long emails should mostly link out.

## Cold email structure

The standard 5-line cold email:

1. **Personalization** (1 line) — something specific to them, not "I see you work at X."
2. **Reason for reaching out** (1–2 lines) — why them, why now.
3. **Value / proof** (1–2 lines) — what's in it for them, named proof.
4. **CTA** (1 line, ends in question mark) — smallest possible ask.
5. **Sign-off** (1 line).

Total: under 100 words. If it's longer, cut.

### Cold email anti-patterns

- **"I hope this email finds you well."** Banned. Every cold email starts this way; you're indistinguishable.
- **"Quick question."** As subject only when followed by an actual quick question. As an opener, lazy.
- **"I came across your company while researching the space."** Generic. Either show real research or drop it.
- **Long company intro paragraph.** Nobody cares who you are until they care what you do for them.
- **"Synergy / leverage / disrupt / unlock value"** — banned. Jargon = delete.
- **Multiple CTAs.** One question per email. Always.
- **"Following up" as the entire email.** Bump emails should have a new angle or a new piece of value.

## Lifecycle email types

| Type | Trigger | Goal | CTA |
|---|---|---|---|
| **Welcome** | Signup | First win / activation step | "Connect your first integration" |
| **Activation / onboarding** | Day 1–7 post-signup | Hit aha moment | "Finish setup" / specific feature |
| **Re-engagement** | 30+ days inactive | Get them back | "Come back — here's what's new" |
| **Win-back** | Cancelled / churned | Recover the relationship | "Come back — we changed X" |
| **Renewal reminder** | 30 / 14 / 7 days before | Prevent involuntary churn | "Update payment" |
| **Upgrade** | Hit usage threshold | Move to paid / higher tier | "Upgrade your plan" |
| **Transactional** | Action confirmation | Confirm + next step | "View your invoice" |

## Sequence structure for cold outbound

4–6 touches over 2–3 weeks. Each touch should have a different angle, not just "bumping this":

1. **Initial** — value + ask
2. **Bump** (3 days later) — new angle, new data point
3. **Case study** (4–5 days later) — proof, named customer
4. **Direct ask** (5–7 days later) — "Is this not a priority right now?"
5. **Break-up** (7 days later) — "I'll stop reaching out — should I?"
6. **Long-tail follow-up** (30+ days) — different angle entirely

The break-up email often outperforms touches 1–4. Reverse psychology works.

## Deliverability copy hygiene

The copywriter affects deliverability more than they think:

- **Spam trigger words** (see above) — cumulative, not binary.
- **Excessive punctuation** — `!!!`, `???`, `$$$` all flagged.
- **All caps** — flagged.
- **Image-only emails** — flagged as suspicious.
- **Link-heavy emails** — text/link ratio matters; too many links = spam.
- **URL shorteners (`bit.ly`, `t.co`)** — flagged. Use full URLs or branded short domains.
- **Mismatched From / Reply-To** — flagged.
- **Hidden text / white-on-white** — flagged hard, can blacklist.

## Plain-text vs HTML

- **Plain-text wins for cold outbound** and 1:1 sales. Looks human. Deliverability bonus.
- **HTML for transactional, lifecycle, marketing.** Brand consistency matters.
- **Mobile-first.** 60%+ of opens are mobile. Single column. Big tap targets.

## Personalization tokens

- **First name** is table stakes. Verify it doesn't have weird fallbacks ("Hi there {{first_name|there}},"). Test the fallback.
- **Company name** in cold outbound is expected.
- **Recent action** ("I saw you starred our repo last week") is high-leverage when real.
- **Fake personalization** ("I see you're a {{job_title}} at {{company}} — interesting!") is worse than no personalization. Reads as automated.

## CTAs in email

See `references/ctas.md`. Email-specific notes:

- **Single CTA per email** for transactional/cold; max 2 for marketing.
- **CTA in the first half of the email** — many readers don't scroll.
- **Button + plain-text link** — some clients block buttons; redundancy helps.
- **"View this in your browser"** above the email is for accessibility, not a CTA.

## Compliance — non-negotiable

- **CAN-SPAM (US)**: physical mailing address in footer, unsubscribe link in every commercial email, honor unsubscribes within 10 days.
- **GDPR (EU)**: explicit opt-in (no pre-checked boxes), data processing disclosed, easy unsubscribe.
- **CASL (Canada)**: explicit consent, identification of sender, unsubscribe mechanism.
- **Don't use deceptive subject lines** — illegal under CAN-SPAM.

See `references/compliance.md` for the full table.
