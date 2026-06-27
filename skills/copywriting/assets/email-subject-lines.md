# Email subject lines — <campaign name>

**Brief link:** <link to filled copy-brief.md>
**Email type:** Cold | Lifecycle | Newsletter | Re-engage | Transactional | Promotional
**Audience:** <who receives this>
**Email body summary:** <one sentence — subject must match body intent>

---

## 10 subject line variants

> **Length target:** 4–7 words / 30–60 chars.
> **Use `scripts/char-count.py email-subject` to verify.**

| # | Subject | Chars | Pattern | Why it works | Score |
|---|---|---|---|---|---|
| 1 | <e.g. "{first_name}, quick question"> | <…> | Personal + question | Personalization + curiosity | <0-10> |
| 2 | <e.g. "3 changes coming to your bill"> | <…> | Specific number | News + concrete | <0-10> |
| 3 | <e.g. "Did you mean to leave this in cart?"> | <…> | Question | Reminds without nagging | <0-10> |
| 4 | <e.g. "Your trial ends Friday"> | <…> | Specific deadline | Real urgency | <0-10> |
| 5 | <e.g. "The Postgres setting nobody changes"> | <…> | Curiosity gap | Pattern interrupt | <0-10> |
| 6 | <e.g. "Cut your AWS bill 40%"> | <…> | Direct benefit | Outcome-led | <0-10> |
| 7 | <e.g. "We just shipped X"> | <…> | News | Update | <0-10> |
| 8 | <e.g. "{first_name}, this is the last one"> | <…> | Personal + finality | Re-engage / break-up | <0-10> |
| 9 | <e.g. "Friday 2pm work?"> | <…> | Calendar | Direct ask | <0-10> |
| 10 | <e.g. "{first_name}, did we do something wrong?"> | <…> | Re-engage | Soft, doesn't blame | <0-10> |

### Scoring rubric (out of 10)

Score each subject across these axes:

- **Specificity** (0–3): does it name a thing, a number, a person, a date?
- **Curiosity** (0–2): does it create a gap I want to close — without clickbait?
- **Relevance** (0–3): does it match what the reader cares about right now?
- **Brevity** (0–2): is it short and scannable on mobile?

Total: 0–10.

---

## Preview text variants (pair with the top 3 subject lines)

| Subject # | Preview text | Chars | Why |
|---|---|---|---|
| 1 | <…> | <…> | <…> |
| 2 | <…> | <…> | <…> |
| 3 | <…> | <…> | <…> |

> Preview text should add information the subject can't. Not repeat the subject.

---

## Anti-patterns — delete these

- [ ] "Newsletter Vol. X" / "Update from <Company>"
- [ ] "[Action Required]" when no action required
- [ ] "Important!" / "Urgent!" without real urgency
- [ ] ALL CAPS
- [ ] Multiple exclamation marks `!!!`
- [ ] Multiple question marks `???`
- [ ] Spam trigger clusters: "free", "act now", "guaranteed"
- [ ] Emoji-stuffed for B2B
- [ ] "Don't miss out!" (overused)
- [ ] "Last chance!" (when not actually)
- [ ] "Re: " or "Fwd: " fake-prefixes (low-trust trick, banned in many tools)
- [ ] Subject lines that contradict the body (bait-and-switch)

---

## Spam-filter sanity

Cluster of these words trips spam filters. Use ≤ 1 per subject, rarely:

`free` · `act now` · `limited time` · `urgent` · `congratulations` · `winner` · `prize` · `cash` · `extra income` · `risk free` · `100% free` · `click here` · `apply now` · `important information` · `dear friend`

---

## Self-audit

- [ ] Top 3 variants scored ≥ 7/10
- [ ] All subjects ≤ 60 chars
- [ ] All subjects match the body intent (no bait)
- [ ] Preview text written for top 3
- [ ] Personalization tokens have working fallbacks
- [ ] No anti-patterns from the list
- [ ] Tested in inbox preview tool (Litmus, Email on Acid, or send-to-self)
- [ ] Mobile preview checked (truncation visible by ~40 chars)

---

## Recommended ship

> **Recommended:** Variants <#1>, <#2>, <#3>.
>
> **Why:** <One-line rationale tying selection to audience + email body intent.>
>
> **Holdback test:** Send variant <#1> to 80%, variant <#2> to 20%. If <#2> wins by ≥ 10% on open rate within 2 hours, switch the remaining 80%.

---

## Test plan

- **Open rate** is the immediate metric, but **click + conversion** is what matters.
- A subject that bumps open rate 20% but tanks click rate 50% is a loss.
- Hand off testing design to `market-research` skill for proper holdout / power calculation.
