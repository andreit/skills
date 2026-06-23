# Methods — qualitative, quantitative, mixed

The single most common mistake is **picking a method before clarifying the business question**. The right method is the one that answers the question with the least cost, the least time, and the most defensible evidence. This file is the decision tree.

---

## The question dictates the method

| Question shape | Best-fit method |
|---|---|
| *Why* / *how* / *what's the meaning* / *what's the story* | **Qualitative** (IDIs, FGDs, ethnography, diary, observation) |
| *How many* / *how much* / *what share* / *what's the change* | **Quantitative** (CAWI / CATI / CAPI / in-app survey, behavioral analytics, secondary data) |
| Both, with one informing the other | **Mixed-methods** (qual → quant or quant → qual) |
| *Does change X cause outcome Y* | **Experimental** (A/B, randomized lift, geo-experiment) — usually with the user's own engineering team, not a research vendor |

## Qualitative methods at a glance

| Method | n | When to pick |
|---|---|---|
| **In-depth interview (IDI)** | 8–20 individuals | Sensitive topics, complex journeys, B2B decision-makers, hard-to-reach segments. |
| **Focus group (FGD)** | 6–8 per group × 4–8 groups | Group dynamics, language discovery, concept reactions; not for sensitive or socially-pressured topics. |
| **Triad / dyad** | 2–3 per session | Family decisions, partner / spouse pairs, peer pairs. |
| **Ethnography / in-context observation** | 6–15 households / sites | Real-world friction, environmental context, what people *do* vs what they *say*. |
| **Diary / mobile journal** | 20–60 participants over 1–4 weeks | Recall-prone categories, ephemeral moments, occasion-based behavior. |
| **Online community / MROC** | 30–150, 1–8 weeks | Iterative co-creation; ongoing source of qual signal. |
| **Usability test** | 5–8 per design × variants | Task completion, friction, comprehension on a real product. |

Default qual instrument: `assets/discussion-guide.md`.

## Quantitative modes at a glance

| Mode | Pros | Cons | When to pick |
|---|---|---|---|
| **CAWI** (online) | Cheap, fast, scalable, complex logic, multimedia stimuli | Internet-skew; survey-fatigue; bot risk on open panels | Default for most consumer studies |
| **CATI** (phone) | Reaches older / lower-internet segments; back-and-forth probing | Expensive; declining response rates; constrained stimulus | Phone-rich populations; politically sensitive timing |
| **CAPI / in-person** | High-quality probing; stimulus fidelity; hard-to-reach populations | Most expensive; slow; interviewer bias risk | Low-internet markets; complex in-context tasks |
| **In-app / SDK** | Triggered at moment of use; behavioral context | Audience = users only; consent / fatigue management critical | Transactional CX; product-feature reactions |
| **IVR** | Cheap; fast; low cognitive load | 1–2 questions max; high abandonment | Short, transactional CSAT or NPS |
| **Behavioral / passive** | What people did, not what they said | Hard to attribute *why*; PII / consent overhead | Combine with stated-preference for triangulation |

## Mixed-methods flow patterns

- **Qual → Quant** (explore then size): use FGDs / IDIs to identify themes / needs / language, then field a survey to size them. Standard for new-category entry, segmentation basis-variable development, NPS driver discovery.
- **Quant → Qual** (size then explain): use a survey to identify an outlier segment / pattern, then run IDIs to understand the *why*. Standard for unexpected results, churn diagnostics, brand-tracker anomalies.
- **Parallel** (triangulate): qual and quant fielded concurrently against the same business question; findings converge or surface tension. Higher-cost; reserve for high-stakes decisions.

## "Secondary" research (don't skip)

Before any primary study, check:

- Industry / category reports (Mintel, Nielsen, Kantar, Euromonitor, IBISWorld, Statista, Forrester, Gartner, IDC, etc. — paid or licensed).
- Government data (Census, BLS, BEA, Eurostat, ONS — free).
- Trade press / association reports.
- The user's own internal data: sales, churn, CRM, product analytics, support tickets, prior research, NPS verbatims.
- Academic literature (Google Scholar; relevant journals — see `references/ethics.md` for journal pointers).

The most common waste in market research is fielding a primary study for a question the user's own internal data already answers.

## Method-to-question map (quick reference)

| Business question | Method |
|---|---|
| What does the category look like? | U&A (`usage-and-attitudes.md`) |
| Who are the segments? | Segmentation (`segmentation-plan.md`) |
| How do we stack up vs competitors? | Competitor landscape (`competitor-landscape.md`) + Brand tracker (`brand-tracker.md`) |
| Will this new product win? | Concept test (`concept-test.md`) → Pack test (`pack-test.md`) → Pricing study |
| What should we charge? | Van Westendorp (new) or Gabor-Granger (known) or Conjoint (trade-offs) |
| Which features matter most? | MaxDiff (`feature-maxdiff.md`) |
| Is the campaign working? | Ad copy test (pre) + Brand tracker (during) + Lift study (post) |
| How loyal are our customers? | NPS / CSAT / CES (`nps-csat-program.md`) |
| Why are customers leaving? | Churn IDIs + CSAT / CES driver analysis |

## When *not* to do primary research

- The decision is reversible and cheap to test in-market (run an A/B test or a small pilot instead).
- Internal data already answers the question (do the analysis first).
- The decision-maker won't act on results either way (no point spending budget).
- The budget / timeline doesn't support a defensible sample (better to wait or scope down).
- The question is not researchable (e.g. "will this be a billion-dollar business in 5 years" — no method gives a defensible answer).

## When to escalate / hand off

- Strategy / OKRs / vision / GTM → `product-strategy`.
- Backlog / PRDs / stories / AC → `product-backlog`.
- BI / dashboards / event-tracking → BI / analytics engineering.
- In-market experimentation / lift / MMM → growth / data-science.
