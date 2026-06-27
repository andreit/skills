# Headlines

The headline does 80% of the work. Ogilvy: "On the average, five times as many people read the headline as read the body copy. When you have written your headline, you have spent eighty cents out of your dollar." If the headline fails, the rest doesn't get read.

## What a headline must do

1. **Promise a specific benefit** to a specific reader.
2. **Use the reader's own words** (see `voice-of-customer.md`).
3. **Be ultra-specific** — numbers, named things, dated events.
4. **Stop the scroll** without being clickbait. Clickbait wins clicks but kills conversion downstream.

## The 4U test — score every headline

- **Useful**: does it promise something the reader wants?
- **Urgent**: is there a reason to read now, not later?
- **Unique**: does it say something the competitor can't say?
- **Ultra-specific**: numbers, names, dates, exact outcomes?

Aim for 3/4. Run `scripts/tagline-score.py` for a heuristic pass.

Example:
- "Improve your marketing" → 0/4. Useless.
- "Get 40% more leads in 30 days" → 4/4. Useful (more leads), urgent (30 days), unique-ish (40%), ultra-specific (numbers).

## Ogilvy's 10 rules (from *Ogilvy on Advertising*)

1. Headlines that promise a benefit get read.
2. Use **news** in your headline — new product, new use, new mechanism.
3. Use **specific facts**, not generalities. Numbers beat adjectives.
4. Long headlines outperform short ones — when they say something useful.
5. Avoid **"blind" headlines** that don't tell the reader what the product does.
6. Always include the **brand name** in the headline (debated for digital; still true for above-the-fold web).
7. Quotes from real users beat copywriter prose.
8. Local appeals beat generic ones when the audience is local.
9. Don't be clever at the expense of clear. Cleverness loses readers.
10. Always test multiple headlines.

## Caples headline patterns (still work in 2026)

| Pattern | Example |
|---|---|
| **How to** | "How to back up your database without downtime" |
| **They laughed when…** | "They laughed when I deployed on Friday — until they saw the rollback time" |
| **Question** | "Are you making these mistakes in your AWS bill?" |
| **Numbered list** | "7 mistakes engineers make when scaling Postgres" |
| **Warning** | "Warning: don't migrate to Redis until you read this" |
| **Reason-why** | "Why 94% of our customers renew" |
| **Direct benefit** | "Cut your AWS bill 40% in one week" |
| **Specific number** | "From 2.4s to 180ms: our page-load story" |
| **Curiosity gap** | "The one Postgres setting nobody changes" |
| **Testimonial** | "'It paid for itself in the first week.' — VP Eng, Stripe" |

## Headline + sub-head as a system

A headline rarely works alone. Pair it with a sub-head that does the work the headline can't:

- **Headline**: hook + promise. Stops the scroll.
- **Sub-head**: specificity + mechanism. Earns the click.

Example:
- **H1**: "Stop losing leads to slow follow-up"
- **Sub-head**: "Reply to every inbound lead in under 2 minutes — automatically, from Slack."

The H1 is the emotional hook. The sub-head says how. Together they do AIDA's Attention + Interest.

## Specificity transforms

Every weak headline can be made stronger by replacing one vague word with a specific one.

| Weak | Strong |
|---|---|
| "Faster builds" | "Builds in 12s instead of 4 minutes" |
| "Better security" | "SOC 2 Type II + zero customer-data leaks since 2019" |
| "More leads" | "+40% inbound leads in 30 days for HubSpot users" |
| "Save time" | "Get your Mondays back" |
| "Easy to use" | "Set up in 8 minutes, no Postgres knowledge needed" |
| "Industry-leading" | (Cut. Replace with the specific metric that's industry-leading.) |

## Numbers that beat adjectives

- "Used by 12,000 teams" beats "Trusted by thousands."
- "Cuts onboarding to 8 minutes" beats "Drastically reduces onboarding time."
- "94% renewal rate" beats "Customers love us."
- "$2.4M raised in 6 days" beats "Successful fundraise."

Round numbers feel made up. **Odd numbers feel real.** "47% faster" reads more credibly than "50% faster."

## Anti-patterns

- **"Industry-leading"** — banned. Replace with the actual metric.
- **"Best-in-class"** — banned. Same.
- **"Revolutionary / cutting-edge / world-class"** — banned. Slop.
- **"The future of X"** — banned. So is everyone else's product.
- **Two-clause headlines connected by "and"** — usually two headlines hiding as one. Split.
- **Verbless headlines** — "A new way to ship code." Weak. Add the verb: "Ship code faster."
- **Headlines that need the sub-head to make sense** — H1 should stand alone.
- **Headlines that match the brand voice but not the reader** — kill the brand voice if it conflicts with conversion.
- **Em dashes in headlines** — kill them. Use colons or split into two sentences. (See `humanizer` skill.)
- **Title Case** — use sentence case unless the brand demands otherwise. Title Case Feels Slightly Robotic And Reads Slower.

## How to generate N headline variants

For each asset, generate 3+ headlines mapping to **different mechanisms**:

1. **Outcome-led**: leads with the result. ("Cut your AWS bill 40%.")
2. **Mechanism-led**: leads with the how. ("Auto-rightsize EC2 with one click.")
3. **Pain-led**: leads with the problem. ("Stop overpaying for idle EC2 instances.")
4. **Curiosity-led**: leads with intrigue. ("The EC2 setting AWS doesn't surface by default.")
5. **Authority-led**: leads with social proof. ("Used by Netflix and Stripe to cut AWS spend.")

Tag each variant with which mechanism it uses + the 4U score. Reader picks based on awareness stage and brand fit.

## Headlines for specific contexts

| Context | Approach |
|---|---|
| **Cold ad** | Pain-led or curiosity-led. Reader doesn't know you. |
| **Landing page hero** | Outcome-led. Reader clicked because of pain; tell them the outcome. |
| **Pricing page** | Skip headlines. Use the tier name + a one-line value clause. |
| **Email subject** | 4–7 words. Specific. No headline-style padding. See `email.md`. |
| **Product page** | Mechanism-led. Reader is product-aware. |
| **Case study** | Result + customer name. "How Stripe cut payment errors 80%." |
| **Tagline** | Permanent. Aspirational. Tested against 4U for years. See `naming.md`. |

## The "swipe and twist" method

Find a headline that works in an adjacent category. Adapt the structure to yours. Examples:

- "How to win friends and influence people" → "How to ship code and keep customers."
- "Got milk?" → "Got logs?" (Datadog-style.)
- "Think different" → don't. That's iconic, not transferable.

Swipe the *structure*, not the words. And only swipe from things that demonstrably worked.
